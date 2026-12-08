import 'package:cloud_firestore/cloud_firestore.dart';

class DonationModel {
  final String id;
  final String donorId;
  final String donorName;
  final String bloodType;
  final int unitsDonated;
  final String centerOrHospitalName;
  final String city;
  final String? requestId;
  final String status; // مثال: completed, scheduled, cancelled
  final DateTime donationDate;
  final String? notes;

  const DonationModel({
    required this.id,
    required this.donorId,
    required this.donorName,
    required this.bloodType,
    required this.unitsDonated,
    required this.centerOrHospitalName,
    required this.city,
    this.requestId,
    required this.status,
    required this.donationDate,
    this.notes,
  });

  factory DonationModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final rawDate = map['donationDate'];
    DateTime parsedDate;
    if (rawDate is Timestamp) {
      parsedDate = rawDate.toDate();
    } else if (rawDate is DateTime) {
      parsedDate = rawDate;
    } else if (rawDate is String) {
      parsedDate = DateTime.tryParse(rawDate) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    final rawUnits = map['unitsDonated'];
    final int units = rawUnits is int
        ? rawUnits
        : int.tryParse(rawUnits?.toString() ?? '1') ?? 1;

    return DonationModel(
      id: documentId ?? (map['id']?.toString() ?? ''),
      donorId: map['donorId']?.toString() ?? '',
      donorName: map['donorName']?.toString() ?? '',
      bloodType: map['bloodType']?.toString() ?? '',
      unitsDonated: units,
      centerOrHospitalName: map['centerOrHospitalName']?.toString() ?? '',
      city: map['city']?.toString() ?? '',
      requestId: map['requestId']?.toString(),
      status: map['status']?.toString() ?? 'completed',
      donationDate: parsedDate,
      notes: map['notes']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'donorId': donorId,
      'donorName': donorName,
      'bloodType': bloodType,
      'unitsDonated': unitsDonated,
      'centerOrHospitalName': centerOrHospitalName,
      'city': city,
      if (requestId != null && requestId!.trim().isNotEmpty)
        'requestId': requestId!.trim(),
      'status': status,
      'donationDate': Timestamp.fromDate(donationDate),
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
    };
  }

  DonationModel copyWith({
    String? id,
    String? donorId,
    String? donorName,
    String? bloodType,
    int? unitsDonated,
    String? centerOrHospitalName,
    String? city,
    String? requestId,
    String? status,
    DateTime? donationDate,
    String? notes,
  }) {
    return DonationModel(
      id: id ?? this.id,
      donorId: donorId ?? this.donorId,
      donorName: donorName ?? this.donorName,
      bloodType: bloodType ?? this.bloodType,
      unitsDonated: unitsDonated ?? this.unitsDonated,
      centerOrHospitalName: centerOrHospitalName ?? this.centerOrHospitalName,
      city: city ?? this.city,
      requestId: requestId ?? this.requestId,
      status: status ?? this.status,
      donationDate: donationDate ?? this.donationDate,
      notes: notes ?? this.notes,
    );
  }
}