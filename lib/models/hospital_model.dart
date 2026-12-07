class HospitalModel {
  final String id;
  final String name;
  final String city;
  final String address;
  final String phone;
  final String distanceText;
  final String workingHours;
  final String statusLabel;
  final bool isEmergency24h;
  final bool hasBloodBank;
  final List<String> neededBloodTypes;

  const HospitalModel({
    required this.id,
    required this.name,
    required this.city,
    required this.address,
    required this.phone,
    required this.distanceText,
    required this.workingHours,
    required this.statusLabel,
    this.isEmergency24h = false,
    this.hasBloodBank = true,
    this.neededBloodTypes = const [],
  });
}
