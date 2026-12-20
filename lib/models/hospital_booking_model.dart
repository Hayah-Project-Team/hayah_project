import 'package:cloud_firestore/cloud_firestore.dart';

class HospitalBookingModel {
  final String hospitalId;
  final String hospitalName;
  final String city;
  final String address;
  final DateTime confirmedAt;
  final DateTime expiresAt;

  const HospitalBookingModel({
    required this.hospitalId,
    required this.hospitalName,
    required this.city,
    required this.address,
    required this.confirmedAt,
    required this.expiresAt,
  });

  bool get isActive => expiresAt.isAfter(DateTime.now());

  factory HospitalBookingModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return HospitalBookingModel(
      hospitalId: (data['hospitalId'] ?? doc.id).toString(),
      hospitalName: (data['hospitalName'] ?? '').toString(),
      city: (data['city'] ?? '').toString(),
      address: (data['address'] ?? '').toString(),
      confirmedAt:
          (data['confirmedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      expiresAt: (data['expiresAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
