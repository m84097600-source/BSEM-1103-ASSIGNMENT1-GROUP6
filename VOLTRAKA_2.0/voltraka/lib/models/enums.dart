enum UserRole { citizen, fieldOfficer, administrator }

enum IssueType {
  powerOutage,
  fallenPowerLine,
  damagedTransformer,
  lowVoltage,
  electricalFire,
  exposedWires,
  damagedPole,
  other,
}

enum Priority { low, medium, high, emergency }

enum ReportStatus {
  submitted,
  assigned,
  underInvestigation,
  confirmed,
  repairInProgress,
  resolved,
  rejected,
}

extension IssueTypeLabel on IssueType {
  String get label => switch (this) {
        IssueType.powerOutage => 'Power outage',
        IssueType.fallenPowerLine => 'Fallen power line',
        IssueType.damagedTransformer => 'Damaged transformer',
        IssueType.lowVoltage => 'Low voltage',
        IssueType.electricalFire => 'Electrical fire',
        IssueType.exposedWires => 'Exposed wires',
        IssueType.damagedPole => 'Damaged or leaning pole',
        IssueType.other => 'Other',
      };
}

extension PriorityLabel on Priority {
  String get label => switch (this) {
        Priority.low => 'Low',
        Priority.medium => 'Medium',
        Priority.high => 'High',
        Priority.emergency => 'Emergency',
      };
}

extension ReportStatusLabel on ReportStatus {
  String get label => switch (this) {
        ReportStatus.submitted => 'Submitted',
        ReportStatus.assigned => 'Assigned',
        ReportStatus.underInvestigation => 'Under investigation',
        ReportStatus.confirmed => 'Fault confirmed',
        ReportStatus.repairInProgress => 'Repair in progress',
        ReportStatus.resolved => 'Resolved',
        ReportStatus.rejected => 'Rejected',
      };
}
