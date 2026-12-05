import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/emergency_request_model.dart';

/// جلب ومتابعة نداءات الطوارئ من Firestore (blood_requests).
class EmergencyFeedService {
  EmergencyFeedService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('blood_requests');

  /// بث مباشر للطلبات النشطة (مفتوحة / جاري التنفيذ)، الأحدث أولًا.
  /// الفلترة حسب الفصيلة اختيارية.
  /// ملاحظة: where + orderBy على حقلين مختلفين بيطلب composite index في Firestore.
  Stream<List<EmergencyRequestModel>> watchActiveRequests({
    String? bloodType,
  }) {
    Query<Map<String, dynamic>> q = _col.where(
      'status',
      whereIn: const ['open', 'in_progress'],
    );
    if (bloodType != null && bloodType.isNotEmpty) {
      q = q.where('bloodType', isEqualTo: bloodType);
    }
    q = q.orderBy('createdAt', descending: true).limit(50);
    return q.snapshots().map(
      (s) => s.docs.map(EmergencyRequestModel.fromDoc).toList(),
    );
  }

  /// جلب مرة واحدة (للتحديث اليدوي).
  Future<List<EmergencyRequestModel>> fetchActiveRequests() async {
    final s = await _col
        .where('status', whereIn: const ['open', 'in_progress'])
        .orderBy('createdAt', descending: true)
        .limit(50)
        .get();
    return s.docs.map(EmergencyRequestModel.fromDoc).toList();
  }
}
