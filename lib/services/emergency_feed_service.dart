import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/emergency_request_model.dart';

/// جلب ومتابعة النسخة العامة الآمنة من طلبات الطوارئ.
class EmergencyFeedService {
  EmergencyFeedService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('emergency_feed');

  /// بث مباشر للطلبات الأحدث، مع الفلترة محليًا لتجنب فهرس مركب.
  Stream<List<EmergencyRequestModel>> watchActiveRequests({String? bloodType}) {
    return _col
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(EmergencyRequestModel.fromDoc)
              .where((request) => request.isActive)
              .where(
                (request) =>
                    bloodType == null || request.bloodType == bloodType,
              )
              .toList(),
        );
  }

  /// جلب مرة واحدة (للتحديث اليدوي).
  Future<List<EmergencyRequestModel>> fetchActiveRequests() async {
    final s = await _col.orderBy('createdAt', descending: true).limit(50).get();
    return s.docs
        .map(EmergencyRequestModel.fromDoc)
        .where((request) => request.isActive)
        .toList();
  }
}
