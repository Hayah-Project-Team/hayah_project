import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/donor_model.dart';

/// Reads and writes the `donors` collection. Document id = the user's uid.
class DonorService {
  DonorService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _donors =>
      _db.collection('donors');

  Future<DonorModel?> getDonor(String uid) async {
    final doc = await _donors.doc(uid).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return DonorModel.fromMap(doc.id, data);
  }

  Stream<DonorModel?> watchDonor(String uid) =>
      _donors.doc(uid).snapshots().map((doc) {
        final data = doc.data();
        if (!doc.exists || data == null) return null;
        return DonorModel.fromMap(doc.id, data);
      });

  /// Create or update the donor record.
  Future<void> saveDonor(DonorModel donor) =>
      _donors.doc(donor.uid).set(donor.toMap(), SetOptions(merge: true));

  Future<void> setAvailability(String uid, bool isAvailable) =>
      _donors.doc(uid).set({
        'isAvailable': isAvailable,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<void> updateLastDonation(String uid, DateTime date) =>
      _donors.doc(uid).set({
        'lastDonation': Timestamp.fromDate(date),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  /// Number of available donors (for the home stats card).
  Future<int> countAvailableDonors() async {
    final snap =
        await _donors.where('isAvailable', isEqualTo: true).count().get();
    return snap.count ?? 0;
  }
}
