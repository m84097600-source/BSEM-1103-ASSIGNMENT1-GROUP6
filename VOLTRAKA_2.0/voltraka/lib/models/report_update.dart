class ReportUpdate {
  final DateTime date;
  final String updatedBy;
  final String message;
  ReportUpdate({required this.date, required this.updatedBy, required this.message});
  Map<String, dynamic> toJson() => {'date': date.toIso8601String(), 'updatedBy': updatedBy, 'message': message};
  factory ReportUpdate.fromJson(Map<String, dynamic> j) => ReportUpdate(date: DateTime.parse(j['date']), updatedBy: j['updatedBy'] ?? 'VOLTRAKA', message: j['message'] ?? '');
}
