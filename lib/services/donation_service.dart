import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hayah_project/models/donation_model.dart';

class DonationService {
  final FirebaseFirestore _firestore;
  final String _collectionName = 'donations';

  DonationService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  get _donationsCollection => _firestore.collection(_collectionName);
      

  /// تسجيل سجل تبرع جديد وإرجاع المعرف المُنشأ
  Future<String> createDonation(DonationModel donation) async {
    final docRef = _donationsCollection.doc();
    final donationWithId = donation.copyWith(
      id: docRef.id,
      status: donation.status.isEmpty ? 'completed' : donation.status,
      donationDate: donation.donationDate,
    );

    await docRef.set(donationWithId.toMap());
    return docRef.id;
  }

  /// متابعة جميع سجلات التبرعات لحظياً مرتبة من الأحدث للأقدم
  Stream<List<DonationModel>> watchAllDonations() {
    return _donationsCollection
        .orderBy('donationDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => DonationModel.fromMap(
                  doc.data(),
                  documentId: doc.id,
                ),
              )
              .toList(),
        );
  }

  /// متابعة سجلات التبرعات الخاصة بمتبرع معين لحظياً
  Stream<List<DonationModel>> watchDonationsByDonor(String donorId) {
    return _donationsCollection
        .where('donorId', isEqualTo: donorId)
        .orderBy('donationDate', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => DonationModel.fromMap(
                  doc.data(),
                  documentId: doc.id,
                ),
              )
              .toList(),
        );
  }

  /// تحديث حالة سجل التبرع (مثل: scheduled -> completed أو cancelled)
  Future<void> updateDonationStatus({
    required String donationId,
    required String status,
  }) async {
    await _donationsCollection.doc(donationId).update({'status': status});
  }

  /// حذف سجل تبرع حسب المعرف
  Future<void> deleteDonation(String donationId) async {
    await _donationsCollection.doc(donationId).delete();
  }
}