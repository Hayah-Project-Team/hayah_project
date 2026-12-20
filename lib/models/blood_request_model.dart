import 'package:cloud_firestore/cloud_firestore.dart';

class BloodRequestModel {
  final String id;
  final String patientName;
  final String bloodType;
  final int unitsNeeded;
  final String hospitalName;
  final String city;
  final String urgencyLevel; // مثال: critical, urgent, normal
  final String status; // مثال: pending, fulfilled, cancelled
  final String contactPhone;
  final bool shareContact;
  final String? requesterId;
  final String? notes;
  final DateTime createdAt;

  const BloodRequestModel({
    required this.id,
    required this.patientName,
    required this.bloodType,
    required this.unitsNeeded,
    required this.hospitalName,
    required this.city,
    required this.urgencyLevel,
    required this.status,
    required this.contactPhone,
    this.shareContact = false,
    this.requesterId,
    this.notes,
    required this.createdAt,
  });

  factory BloodRequestModel.fromMap(
    Map<String, dynamic> map, {
    String? documentId,
  }) {
    final rawCreatedAt = map['createdAt'];
    DateTime parsedDate;
    if (rawCreatedAt is Timestamp) {
      parsedDate = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      parsedDate = rawCreatedAt;
    } else if (rawCreatedAt is String) {
      parsedDate = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    final rawUnits = map['unitsNeeded'];
    final int units = rawUnits is int
        ? rawUnits
        : int.tryParse(rawUnits?.toString() ?? '1') ?? 1;

    return BloodRequestModel(
      id: documentId ?? (map['id']?.toString() ?? ''),
      patientName: map['patientName']?.toString() ?? '',
      bloodType: map['bloodType']?.toString() ?? '',
      unitsNeeded: units,
      hospitalName: map['hospitalName']?.toString() ?? '',
      city: map['city']?.toString() ?? '',
      urgencyLevel: map['urgencyLevel']?.toString() ?? 'urgent',
      status: map['status']?.toString() ?? 'pending',
      contactPhone: map['contactPhone']?.toString() ?? '',
      shareContact: map['shareContact'] == true,
      requesterId: map['requesterId']?.toString(),
      notes: map['notes']?.toString(),
      createdAt: parsedDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'patientName': patientName,
      'bloodType': bloodType,
      'unitsNeeded': unitsNeeded,
      'hospitalName': hospitalName,
      'city': city,
      'urgencyLevel': urgencyLevel,
      'status': status,
      'contactPhone': contactPhone,
      'shareContact': shareContact,
      if (requesterId != null) 'requesterId': requesterId,
      if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  BloodRequestModel copyWith({
    String? id,
    String? patientName,
    String? bloodType,
    int? unitsNeeded,
    String? hospitalName,
    String? city,
    String? urgencyLevel,
    String? status,
    String? contactPhone,
    bool? shareContact,
    String? requesterId,
    String? notes,
    DateTime? createdAt,
  }) {
    return BloodRequestModel(
      id: id ?? this.id,
      patientName: patientName ?? this.patientName,
      bloodType: bloodType ?? this.bloodType,
      unitsNeeded: unitsNeeded ?? this.unitsNeeded,
      hospitalName: hospitalName ?? this.hospitalName,
      city: city ?? this.city,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
      status: status ?? this.status,
      contactPhone: contactPhone ?? this.contactPhone,
      shareContact: shareContact ?? this.shareContact,
      requesterId: requesterId ?? this.requesterId,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
