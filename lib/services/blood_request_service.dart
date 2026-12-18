import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hayah_project/models/blood_request_model.dart';

class BloodRequestService {
  final FirebaseFirestore _firestore;
  final String _collectionName = 'blood_requests';

  BloodRequestService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  get _requestsCollection => _firestore.collection(_collectionName);
      

  /// إنشاء طلب دم جديد وإرجاع المعرف المُنشأ
  Future<String> createBloodRequest(BloodRequestModel request) async {
    final docRef = _requestsCollection.doc();
    final requestWithId = request.copyWith(
      id: docRef.id,
      status: request.status.isEmpty ? 'pending' : request.status,
      createdAt: request.createdAt,
    );

    await docRef.set(requestWithId.toMap());
    return docRef.id;
  }

  /// متابعة جميع طلبات الدم لحظياً مرتبة من الأحدث للأقدم
  Stream<List<BloodRequestModel>> watchAllBloodRequests() {
    return _requestsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => BloodRequestModel.fromMap(
                  doc.data(),
                  documentId: doc.id,
                ),
              )
              .toList(),
        );
  }

  /// متابعة الطلبات العاجلة والحرجة لحظياً للـ Emergency Feed
  Stream<List<BloodRequestModel>> watchUrgentBloodRequests({
    bool onlyPending = true,
  }) {
    return _requestsCollection
        .where('urgencyLevel', whereIn: const ['critical', 'urgent'])
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => BloodRequestModel.fromMap(
                  doc.data(),
                  documentId: doc.id,
                ),
              )
              .where(
                (request) => !onlyPending || request.status == 'pending',
              )
              .toList(),
        );
  }

  /// استرجاع الطلبات العاجلة والحرجة لمرة واحدة
  Future<List<BloodRequestModel>> fetchUrgentBloodRequests({
    bool onlyPending = true,
  }) async {
    final snapshot = await _requestsCollection
        .where('urgencyLevel', whereIn: const ['critical', 'urgent'])
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map(
          (doc) => BloodRequestModel.fromMap(
            doc.data(),
            documentId: doc.id,
          ),
        )
        .where(
          (request) => !onlyPending || request.status == 'pending',
        )
        .toList();
  }

  /// متابعة طلبات الدم الخاصة بمستخدم معين لحظياً
  Stream<List<BloodRequestModel>> watchRequestsByRequester(String requesterId) {
    return _requestsCollection
        .where('requesterId', isEqualTo: requesterId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => BloodRequestModel.fromMap(
                  doc.data(),
                  documentId: doc.id,
                ),
              )
              .toList(),
        );
  }

  /// تحديث حالة طلب الدم (مثل: pending -> fulfilled أو cancelled)
  Future<void> updateRequestStatus({
    required String requestId,
    required String status,
  }) async {
    await _requestsCollection.doc(requestId).update({'status': status});
  }

  /// حذف طلب دم حسب المعرف
  Future<void> deleteBloodRequest(String requestId) async {
    await _requestsCollection.doc(requestId).delete();
  }
}