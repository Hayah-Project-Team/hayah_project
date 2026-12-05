import 'package:cloud_firestore/cloud_firestore.dart';

class DonorModel {
  final String uid;
  final String name;
  final String bloodType;
  final String city;
  final String phone;
  final bool isAvailable;
  final DateTime? lastDonation;
  final DateTime? updatedAt;

  const DonorModel({
    required this.uid,
    required this.name,
    required this.bloodType,
    required this.city,
    required this.phone,
    this.isAvailable = true,
    this.lastDonation,
    this.updatedAt,
  });

  factory DonorModel.fromMap(String uid, Map<String, dynamic> map) {
    DateTime? ts(dynamic v) => v is Timestamp ? v.toDate() : null;
    return DonorModel(
      uid: uid,
      name: (map['name'] ?? '') as String,
      bloodType: (map['bloodType'] ?? '') as String,
      city: (map['city'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      isAvailable: (map['isAvailable'] ?? true) as bool,
      lastDonation: ts(map['lastDonation']),
      updatedAt: ts(map['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'bloodType': bloodType,
        'city': city,
        'phone': phone,
        'isAvailable': isAvailable,
        'lastDonation':
            lastDonation == null ? null : Timestamp.fromDate(lastDonation!),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  DonorModel copyWith({
    String? name,
    String? bloodType,
    String? city,
    String? phone,
    bool? isAvailable,
    DateTime? lastDonation,
  }) =>
      DonorModel(
        uid: uid,
        name: name ?? this.name,
        bloodType: bloodType ?? this.bloodType,
        city: city ?? this.city,
        phone: phone ?? this.phone,
        isAvailable: isAvailable ?? this.isAvailable,
        lastDonation: lastDonation ?? this.lastDonation,
        updatedAt: updatedAt,
      );
}
