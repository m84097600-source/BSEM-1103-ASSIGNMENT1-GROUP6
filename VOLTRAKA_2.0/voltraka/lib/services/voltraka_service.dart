import 'dart:convert';
import 'dart:io';
import '../models/electrical_report.dart';
import '../models/enums.dart';
import '../models/location_details.dart';
import '../models/user.dart';
import '../utils/reference_generator.dart';
import '../utils/voltraka_exceptions.dart';

class VoltrakaService {
  static const dataPath = 'data/voltraka_data.json';
  final ReferenceGenerator _referenceGenerator = ReferenceGenerator();
  final List<Citizen> citizens = [];
  final List<FieldOfficer> officers = [FieldOfficer(id: 'OFF-001', name: 'EDSA Field Officer 1'), FieldOfficer(id: 'OFF-002', name: 'EDSA Field Officer 2'), FieldOfficer(id: 'OFF-003', name: 'EDSA Field Officer 3')];
  final Administrator administrator = Administrator(id: 'ADM-001', name: 'System Administrator');
  final List<ElectricalReport> reports = [];
  final List<String> activityLog = [];
  int _nextCitizenId = 1;

  Future<void> load() async {
    final file = File(dataPath); if (!await file.exists()) return;
    try {
      final data = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      reports.addAll((data['reports'] as List? ?? []).map((e) => ElectricalReport.fromJson(Map<String, dynamic>.from(e))));
      activityLog.addAll(List<String>.from(data['activityLog'] ?? []));
      _nextCitizenId = data['nextCitizenId'] ?? 1;
      final maxRef = reports.map((r) => int.tryParse(r.referenceCode.split('-').last) ?? 0).fold<int>(0, (a,b) => a > b ? a : b);
      _referenceGenerator.restore(maxRef + 1);
      for (final r in reports) {
        if (!citizens.any((c) => c.id == r.citizenId)) citizens.add(Citizen(id: r.citizenId, name: r.citizenName));
        if (r.assignedOfficerId != null) { final o = _officerById(r.assignedOfficerId!); if (o != null && !o.assignedReportReferences.contains(r.referenceCode)) o.assignedReportReferences.add(r.referenceCode); }
      }
      _log('System data loaded from JSON file.');
    } catch (e) { throw StorageException('Could not load saved data: $e'); }
  }
  Future<void> save() async {
    try { final file = File(dataPath); await file.parent.create(recursive: true); await file.writeAsString(const JsonEncoder.withIndent('  ').convert({'nextCitizenId': _nextCitizenId, 'reports': reports.map((r) => r.toJson()).toList(), 'activityLog': activityLog})); }
    catch (e) { throw StorageException('Could not save data: $e'); }
  }
  Future<String> createBackup() async {
    await save(); final dir = Directory('backups'); await dir.create(recursive: true);
    final path = 'backups/voltraka_backup_${DateTime.now().toIso8601String().replaceAll(':','-')}.json';
    await File(dataPath).copy(path); _log('Backup created: $path'); await save(); return path;
  }
  Future<void> restoreBackup(String path) async { final f = File(path); if (!await f.exists()) throw StorageException('Backup file not found.'); await f.copy(dataPath); reports.clear(); citizens.clear(); activityLog.clear(); for (final o in officers) { o.assignedReportReferences.clear(); } await load(); _log('Data restored from $path'); await save(); }
  FieldOfficer? _officerById(String id) { for (final officer in officers) { if (officer.id == id) return officer; } return null; }
  void _log(String message) { activityLog.add('[${DateTime.now().toIso8601String()}] $message'); }
  void recordActivity(String who, String action) => _log('$who: $action');

  Citizen getOrCreateCitizen(String name) {
    final clean = name.trim(); if (clean.isEmpty) throw ValidationException('Citizen name is required.');
    for (final c in citizens) { if (c.name.toLowerCase() == clean.toLowerCase()) return c; }
    final c = Citizen(id: 'CIT-${(_nextCitizenId++).toString().padLeft(4,'0')}', name: clean); citizens.add(c); return c;
  }
  List<ElectricalReport> findPossibleDuplicates({required IssueType issueType, required LocationDetails location}) => reports.where((r) => !r.isClosed && r.issueType == issueType && r.location.districtKey == location.districtKey && r.location.chiefdom.toLowerCase().trim() == location.chiefdom.toLowerCase().trim() && r.location.community.toLowerCase().trim() == location.community.toLowerCase().trim()).toList();
  ElectricalReport submitReport({required Citizen citizen, required IssueType issueType, required LocationDetails location, required String description, required Priority priority}) {
    final r = ElectricalReport(referenceCode: _referenceGenerator.generate(), citizenId: citizen.id, citizenName: citizen.name, issueType: issueType, location: location, description: description, priority: priority, submittedAt: DateTime.now());
    r.addUpdate('VOLTRAKA', 'Report submitted by ${citizen.name}.'); reports.add(r); _log('Report ${r.referenceCode} submitted by ${citizen.name}.'); return r;
  }
  List<ElectricalReport> reportsForCitizen(Citizen c) => sortByPriority(reports.where((r) => r.citizenId == c.id).toList());
  List<ElectricalReport> reportsForOfficer(FieldOfficer o) => sortByPriority(reports.where((r) => r.assignedOfficerId == o.id).toList());
  List<ElectricalReport> sortByPriority(List<ElectricalReport> source) { final x = List<ElectricalReport>.from(source); x.sort((a,b) { final p = b.priority.index.compareTo(a.priority.index); return p != 0 ? p : a.submittedAt.compareTo(b.submittedAt); }); return x; }
  ElectricalReport? findReport(String ref) { for (final r in reports) { if (r.referenceCode.toLowerCase() == ref.trim().toLowerCase()) return r; } return null; }
  ElectricalReport requireReport(String ref) => findReport(ref) ?? (throw ReportNotFoundException('Report $ref was not found.'));
  List<ElectricalReport> searchReports({String? reference, String? district, ReportStatus? status, Priority? priority, IssueType? issueType}) { final q = reference?.trim().toLowerCase() ?? ''; return sortByPriority(reports.where((r) => (q.isEmpty || r.referenceCode.toLowerCase().contains(q) || r.citizenName.toLowerCase().contains(q)) && (district == null || r.location.districtKey == district.trim().toLowerCase()) && (status == null || r.status == status) && (priority == null || r.priority == priority) && (issueType == null || r.issueType == issueType)).toList()); }
  bool assignReport(ElectricalReport r, FieldOfficer o, String admin) {
    if (r.isClosed) throw InvalidReportActionException('Closed reports cannot be assigned.');
    final old = r.assignedOfficerName;
    if (r.assignedOfficerId != null) { _officerById(r.assignedOfficerId!)?.assignedReportReferences.remove(r.referenceCode); r.reassignmentHistory.add('${DateTime.now().toIso8601String()}: ${old ?? r.assignedOfficerId} → ${o.name}'); } else { r.reassignmentHistory.add('${DateTime.now().toIso8601String()}: Initially assigned to ${o.name}'); }
    r.assignedOfficerId = o.id; r.assignedOfficerName = o.name; if (!o.assignedReportReferences.contains(r.referenceCode)) o.assignedReportReferences.add(r.referenceCode);
    r.status = ReportStatus.assigned; r.accepted = false; r.addUpdate(admin, 'Report assigned to ${o.name}.'); _log('$admin assigned ${r.referenceCode} to ${o.name}.'); return true;
  }
  bool canTransition(ReportStatus c, ReportStatus n) { if (c == n) return false; if (n == ReportStatus.rejected) return c != ReportStatus.resolved && c != ReportStatus.rejected; return switch(c) { ReportStatus.submitted => n == ReportStatus.assigned, ReportStatus.assigned => n == ReportStatus.underInvestigation || n == ReportStatus.confirmed, ReportStatus.underInvestigation => n == ReportStatus.confirmed, ReportStatus.confirmed => n == ReportStatus.repairInProgress, ReportStatus.repairInProgress => n == ReportStatus.underInvestigation || n == ReportStatus.resolved, ReportStatus.resolved || ReportStatus.rejected => false }; }
  bool updateReportStatus({required ElectricalReport report, required ReportStatus status, required String updatedBy, required String note, String? inspectionRemarks, String? completionRemarks}) {
    if (!canTransition(report.status, status)) throw InvalidReportActionException('Cannot move ${report.status.label} to ${status.label}.');
    final old = report.status.label; report.status = status; if (status == ReportStatus.confirmed) report.inspectionRemarks = inspectionRemarks ?? note; if (status == ReportStatus.resolved) report.completionRemarks = completionRemarks ?? note;
    report.addUpdate(updatedBy, '$old → ${status.label}. $note'); _log('$updatedBy updated ${report.referenceCode}: ${status.label}.'); return true;
  }
  void acceptAssignment(ElectricalReport r, FieldOfficer o) { if (r.assignedOfficerId != o.id) throw InvalidReportActionException('This report is not assigned to you.'); if (r.accepted) throw InvalidReportActionException('Assignment already accepted.'); r.accepted = true; final s = '${DateTime.now().toIso8601String()}: Assignment accepted by ${o.name}'; r.officerActivity.add(s); r.addUpdate(o.name, 'Officer accepted the assignment.'); _log(s); }
  void addChecklist(ElectricalReport r, FieldOfficer o, String item, bool passed) { _checkOwner(r,o); final s = '${passed ? 'PASS' : 'ISSUE'}: $item'; r.inspectionChecklist.add(s); r.officerActivity.add('${DateTime.now().toIso8601String()}: Checklist $s'); r.addUpdate(o.name, 'Inspection checklist: $s'); _log('${o.name} recorded checklist for ${r.referenceCode}: $s'); }
  void assessSeverity(ElectricalReport r, FieldOfficer o, String severity, String notes) { _checkOwner(r,o); r.severityAssessment = '$severity — $notes'; if (severity.toLowerCase() == 'emergency') r.priority = Priority.emergency; r.addUpdate(o.name, 'Fault severity assessed: ${r.severityAssessment}'); r.officerActivity.add('${DateTime.now().toIso8601String()}: Severity $severity'); _log('${o.name} assessed ${r.referenceCode} as $severity.'); }
  void addMaterials(ElectricalReport r, FieldOfficer o, String material) { _checkOwner(r,o); r.repairMaterials.add(material); r.addUpdate(o.name, 'Repair material recorded: $material'); r.officerActivity.add('${DateTime.now().toIso8601String()}: Material used: $material'); _log('${o.name} recorded material for ${r.referenceCode}: $material'); }
  void requestReinspection(ElectricalReport r, FieldOfficer o, String reason) { _checkOwner(r,o); if (r.status != ReportStatus.repairInProgress) throw InvalidReportActionException('Reinspection can be requested only during repair in progress.'); r.reinspectionRequested = true; r.addUpdate(o.name, 'Reinspection requested: $reason'); r.officerActivity.add('${DateTime.now().toIso8601String()}: Reinspection requested.'); _log('${o.name} requested reinspection for ${r.referenceCode}.'); }
  void _checkOwner(ElectricalReport r, FieldOfficer o) { if (r.assignedOfficerId != o.id) throw InvalidReportActionException('This report is not assigned to you.'); }
  Map<String,int> get statistics => {'Total reports': reports.length, for (final s in ReportStatus.values) s.label: reports.where((r)=>r.status==s).length};
  Map<String,int> get districtStatistics { final m=<String,int>{}; for(final r in reports){m[r.location.district]=(m[r.location.district]??0)+1;} return Map.fromEntries(m.entries.toList()..sort((a,b)=>b.value.compareTo(a.value))); }
  int activeWorkload(FieldOfficer o) => reports.where((r)=>r.assignedOfficerId==o.id && !r.isClosed).length;
  List<ElectricalReport> get emergencyReports => sortByPriority(reports.where((r)=>r.priority==Priority.emergency && !r.isClosed).toList());
  List<ElectricalReport> get ageingReports => sortByPriority(reports.where((r)=>!r.isClosed && r.ageDays>=3).toList());
  Map<String,Map<String,int>> get officerPerformance => {for(final o in officers) o.name: {'Assigned': reports.where((r)=>r.assignedOfficerId==o.id).length, 'Resolved': reports.where((r)=>r.assignedOfficerId==o.id && r.status==ReportStatus.resolved).length, 'Active': activeWorkload(o)}};
  int communityActiveCount(ElectricalReport r) => reports.where((x)=>!x.isClosed && x.location.districtKey==r.location.districtKey && x.location.chiefdom.toLowerCase()==r.location.chiefdom.toLowerCase() && x.location.community.toLowerCase()==r.location.community.toLowerCase()).length;
}
