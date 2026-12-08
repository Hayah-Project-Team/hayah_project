import 'package:cloud_firestore/cloud_firestore.dart';

class BloodInventoryModel {
  final String id;
  final String bloodType;
  final String facilityName; // الجهة / بنك الدم / المستشفى
  final String city;
  final int unitsAvailable;
  final DateTime expiryDate;
  final DateTime updatedAt;
  final String? notes;

  const BloodInventoryModel({
    required this.id,
    required this.bloodType,
    required this.facilityName,
    required this.city,
    required this.unitsAvailable,
    required this.expiryDate,
    required this.updatedAt,
    this.notes,
  });

  bool get isExpired => expiryDate.isBefore(DateTime.now());

  factory BloodInventoryModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    DateTime parseDate(dynamic raw) {
      if (raw is Timestamp) return raw.toDate();
      if (raw is DateTime) return raw;
      if (raw is String) return DateTime.tryParse(raw) ?? DateTime.now();
      return DateTime.now();
    }

    final rawUnits = map['unitsAvailable'];
    final int units = rawUnits is int
        ? rawUnits
        : int.tryParse(rawUnits?.toString() ?? '0') ?? 0;

    return BloodInventoryModel(
      id: documentId ?? (map['id']?.toString() ?? ''),
      bloodType: map['bloodType']?.toString() ?? '',
      facilityName: map['facilityName']?.toString() ?? '',
      city: map['city']?.toString() ?? '',
      unitsAvailable: units < 0 ? 0 : units,
      expiryDate: parseDate(map['expiryDate']),
      updatedAt: parseDate(map['updatedAt']),
      notes: map['notes']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bloodType': bloodType,
      'facilityName': facilityName,
      'city': city,
      'unitsAvailable': unitsAvailable,
      'expiryDate': Timestamp.fromDate(expiryDate),
      'updatedAt': Timestamp.fromDate(updatedAt),
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
    };
  }

  BloodInventoryModel copyWith({
    String? id,
    String? bloodType,
    String? facilityName,
    String? city,
    int? unitsAvailable,
    DateTime? expiryDate,
    DateTime? updatedAt,
    String? notes,
  }) {
    return BloodInventoryModel(
      id: id ?? this.id,
      bloodType: bloodType ?? this.bloodType,
      facilityName: facilityName ?? this.facilityName,
      city: city ?? this.city,
      unitsAvailable: unitsAvailable ?? this.unitsAvailable,
      expiryDate: expiryDate ?? this.expiryDate,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
    );
  }
}