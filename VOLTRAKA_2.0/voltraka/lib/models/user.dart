import 'enums.dart';

abstract class AppUser {
  final String id;
  final String name;
  final UserRole role;

  AppUser({
    required this.id,
    required this.name,
    required this.role,
  });
}

class Citizen extends AppUser {
  Citizen({required String id, required String name})
      : super(id: id, name: name, role: UserRole.citizen);
}

class FieldOfficer extends AppUser {
  final List<String> assignedReportReferences = [];

  FieldOfficer({required String id, required String name})
      : super(id: id, name: name, role: UserRole.fieldOfficer);
}

class Administrator extends AppUser {
  Administrator({required String id, required String name})
      : super(id: id, name: name, role: UserRole.administrator);
}
