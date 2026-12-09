class LocationDetails {
  final String district;
  final String chiefdom;
  final String community;
  final String? street;

  const LocationDetails({
    required this.district,
    required this.chiefdom,
    required this.community,
    this.street,
  });

  String get fullAddress {
    final parts = <String>[community, chiefdom, district];
    if (street != null && street!.trim().isNotEmpty) {
      parts.insert(0, street!.trim());
    }
    return parts.join(', ');
  }

  String get districtKey => district.trim().toLowerCase();
}
