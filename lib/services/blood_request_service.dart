import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hayah_project/models/blood_request_model.dart';

class BloodRequestService {
  final FirebaseFirestore _firestore;
  final String _collectionName = 'blood_requests';

  BloodRequestService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _requestsCollection =>
      _firestore.collection(_collectionName);

  /// إنشاء طلب دم جديد وإرجاع المعرف المُنشأ
  Future<String> createBloodRequest(BloodRequestModel request) async {
    final docRef = _requestsCollection.doc();
    final requestWithId = request.copyWith(
      id: docRef.id,
      status: request.status.isEmpty ? 'pending' : request.status,
      createdAt: request.createdAt,
    );

    final privateData = requestWithId.toMap();
    final publicData = _publicProjection(requestWithId);

    final batch = _firestore.batch();
    batch.set(docRef, privateData);
    batch.set(
      _firestore.collection('emergency_feed').doc(docRef.id),
      publicData,
    );
    await batch.commit();
    return docRef.id;
  }

  Map<String, dynamic> _publicProjection(
    BloodRequestModel request, {
    bool forUpdate = false,
  }) => {
    'bloodType': request.bloodType,
    'units': request.unitsNeeded,
    'hospitalName': request.hospitalName,
    'location': request.city,
    'priority': request.urgencyLevel == 'critical'
        ? 'urgent'
        : request.urgencyLevel,
    'status': request.status,
    'createdAt': Timestamp.fromDate(request.createdAt),
    if (request.notes?.trim().isNotEmpty == true) 'notes': request.notes!.trim(),
    if (forUpdate && request.notes?.trim().isNotEmpty != true)
      'notes': FieldValue.delete(),
    if (request.shareContact) ...{
      'contactName': request.patientName,
      'contactPhone': request.contactPhone,
    } else if (forUpdate) ...{
      'contactName': FieldValue.delete(),
      'contactPhone': FieldValue.delete(),
    },
  };

  Future<void> updateBloodRequest(BloodRequestModel request) async {
    if (request.id.isEmpty || request.requesterId == null) {
      throw ArgumentError('طلب الدم غير صالح للتعديل');
    }
    final privateData = request.toMap();
    privateData['notes'] = request.notes?.trim().isNotEmpty == true
        ? request.notes!.trim()
        : FieldValue.delete();
    final batch = _firestore.batch();
    batch.update(_requestsCollection.doc(request.id), privateData);
    batch.update(
      _firestore.collection('emergency_feed').doc(request.id),
      _publicProjection(request, forUpdate: true),
    );
    await batch.commit();
  }

  Future<void> closeBloodRequest(String requestId) async {
    final ref = _requestsCollection.doc(requestId);
    final snapshot = await ref.get();
    final data = snapshot.data();
    if (data == null) throw StateError('طلب الدم غير موجود');
    final request = BloodRequestModel.fromMap(data, documentId: snapshot.id)
        .copyWith(status: 'cancelled');
    await updateBloodRequest(request);
  }

  /// متابعة جميع طلبات الدم لحظياً مرتبة من الأحدث للأقدم
  Stream<List<BloodRequestModel>> watchAllBloodRequests() {
    return _requestsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) =>
                    BloodRequestModel.fromMap(doc.data(), documentId: doc.id),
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
                (doc) =>
                    BloodRequestModel.fromMap(doc.data(), documentId: doc.id),
              )
              .where((request) => !onlyPending || request.status == 'pending')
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
        .map((doc) => BloodRequestModel.fromMap(doc.data(), documentId: doc.id))
        .where((request) => !onlyPending || request.status == 'pending')
        .toList();
  }

  /// متابعة طلبات الدم الخاصة بمستخدم معين لحظياً
  Stream<List<BloodRequestModel>> watchRequestsByRequester(String requesterId) {
    return _requestsCollection
        .where('requesterId', isEqualTo: requesterId)
        .snapshots()
        .map(
          (snapshot) {
            final requests = snapshot.docs
                .map(
                  (doc) => BloodRequestModel.fromMap(
                    doc.data(),
                    documentId: doc.id,
                  ),
                )
                .toList();
            requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
            return requests;
          },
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
    final batch = _firestore.batch();
    batch.delete(_requestsCollection.doc(requestId));
    batch.delete(_firestore.collection('emergency_feed').doc(requestId));
    await batch.commit();
  }
}
