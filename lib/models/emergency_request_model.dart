import 'package:cloud_firestore/cloud_firestore.dart';

/// حالة طلب الدم. القيم المخزنة في Firestore (حقل status) بالإنجليزي.
enum EmergencyStatus { open, inProgress, fulfilled, cancelled }

EmergencyStatus _statusFrom(String? v) {
  switch (v) {
    case 'in_progress':
      return EmergencyStatus.inProgress;
    case 'fulfilled':
      return EmergencyStatus.fulfilled;
    case 'cancelled':
      return EmergencyStatus.cancelled;
    default:
      return EmergencyStatus.open;
  }
}

/// نموذج نداء الطوارئ (مستند من مجموعة blood_requests).
/// أسماء الحقول افتراضية لحد ما Member 5 يثبّت شكل المستند، عدّليها هنا بس.
class EmergencyRequestModel {
  final String id;
  final String bloodType;
  final int units;
  final String hospitalName;
  final String location;
  final String priority; // urgent / high / normal
  final EmergencyStatus status;
  final String? contactPhone; // يظهر فقط لو الطلب سمح بالتواصل
  final String? notes;
  final DateTime? createdAt;

  const EmergencyRequestModel({
    required this.id,
    required this.bloodType,
    required this.units,
    required this.hospitalName,
    required this.location,
    required this.priority,
    required this.status,
    this.contactPhone,
    this.notes,
    this.createdAt,
  });

  bool get isActive =>
      status == EmergencyStatus.open || status == EmergencyStatus.inProgress;

  factory EmergencyRequestModel.fromMap(String id, Map<String, dynamic> d) {
    final ts = d['createdAt'];
    return EmergencyRequestModel(
      id: id,
      bloodType: (d['bloodType'] ?? '').toString(),
      units: (d['units'] as num?)?.toInt() ?? 1,
      hospitalName: (d['hospitalName'] ?? '').toString(),
      location: (d['location'] ?? '').toString(),
      priority: (d['priority'] ?? 'normal').toString(),
      status: _statusFrom(d['status'] as String?),
      contactPhone: d['allowContact'] == false
          ? null
          : (d['contactPhone'] as String?),
      notes: d['notes'] as String?,
      createdAt: ts is Timestamp ? ts.toDate() : null,
    );
  }

  factory EmergencyRequestModel.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => EmergencyRequestModel.fromMap(doc.id, doc.data() ?? {});
}
