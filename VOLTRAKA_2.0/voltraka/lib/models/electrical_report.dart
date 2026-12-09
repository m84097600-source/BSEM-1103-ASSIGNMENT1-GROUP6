import 'enums.dart';
import 'location_details.dart';
import 'report_update.dart';

class ElectricalReport {
  final String referenceCode, citizenId, citizenName, description;
  final IssueType issueType;
  final LocationDetails location;
  Priority priority;
  final DateTime submittedAt;
  ReportStatus status;
  String? assignedOfficerId, assignedOfficerName, inspectionRemarks, completionRemarks;
  String? severityAssessment;
  bool accepted = false;
  bool reinspectionRequested = false;
  final List<String> inspectionChecklist = [];
  final List<String> repairMaterials = [];
  final List<String> officerActivity = [];
  final List<String> reassignmentHistory = [];
  final List<ReportUpdate> updates = [];

  ElectricalReport({required this.referenceCode, required this.citizenId, required this.citizenName, required this.issueType, required this.location, required this.description, required this.priority, required this.submittedAt}) : status = ReportStatus.submitted;
  void addUpdate(String by, String message) => updates.add(ReportUpdate(date: DateTime.now(), updatedBy: by, message: message));
  int get ageDays => DateTime.now().difference(submittedAt).inDays;
  bool get isClosed => status == ReportStatus.resolved || status == ReportStatus.rejected;

  Map<String, dynamic> toJson() => {
    'referenceCode': referenceCode, 'citizenId': citizenId, 'citizenName': citizenName,
    'issueType': issueType.name, 'location': {'district': location.district, 'chiefdom': location.chiefdom, 'community': location.community, 'street': location.street},
    'description': description, 'priority': priority.name, 'submittedAt': submittedAt.toIso8601String(), 'status': status.name,
    'assignedOfficerId': assignedOfficerId, 'assignedOfficerName': assignedOfficerName,
    'inspectionRemarks': inspectionRemarks, 'completionRemarks': completionRemarks,
    'severityAssessment': severityAssessment, 'accepted': accepted, 'reinspectionRequested': reinspectionRequested,
    'inspectionChecklist': inspectionChecklist, 'repairMaterials': repairMaterials, 'officerActivity': officerActivity,
    'reassignmentHistory': reassignmentHistory, 'updates': updates.map((e) => e.toJson()).toList(),
  };
  factory ElectricalReport.fromJson(Map<String, dynamic> j) {
    final l = j['location'] as Map<String, dynamic>;
    final r = ElectricalReport(referenceCode: j['referenceCode'], citizenId: j['citizenId'], citizenName: j['citizenName'], issueType: IssueType.values.byName(j['issueType']), location: LocationDetails(district: l['district'], chiefdom: l['chiefdom'], community: l['community'], street: l['street']), description: j['description'], priority: Priority.values.byName(j['priority']), submittedAt: DateTime.parse(j['submittedAt']));
    r.status = ReportStatus.values.byName(j['status']); r.assignedOfficerId = j['assignedOfficerId']; r.assignedOfficerName = j['assignedOfficerName'];
    r.inspectionRemarks = j['inspectionRemarks']; r.completionRemarks = j['completionRemarks']; r.severityAssessment = j['severityAssessment'];
    r.accepted = j['accepted'] ?? false; r.reinspectionRequested = j['reinspectionRequested'] ?? false;
    r.inspectionChecklist.addAll(List<String>.from(j['inspectionChecklist'] ?? [])); r.repairMaterials.addAll(List<String>.from(j['repairMaterials'] ?? []));
    r.officerActivity.addAll(List<String>.from(j['officerActivity'] ?? [])); r.reassignmentHistory.addAll(List<String>.from(j['reassignmentHistory'] ?? []));
    r.updates.addAll((j['updates'] as List? ?? []).map((e) => ReportUpdate.fromJson(Map<String, dynamic>.from(e)))); return r;
  }
}
