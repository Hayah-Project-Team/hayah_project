import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Counts users from a public aggregate without exposing profile documents.
class UserCountService {
  UserCountService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  static const _statsId = 'user_count';

  Stream<int> watchCount() {
    return _db.collection('public_stats').doc(_statsId).snapshots().map((
      snapshot,
    ) {
      final value = snapshot.data()?['count'];
      if (value is num) return value.toInt();
      return _auth.currentUser == null ? 0 : 1;
    });
  }

  Future<int> countUsers() async {
    final uid = _auth.currentUser?.uid;
    if (uid != null) {
      try {
        await _countLegacyProfileIfNeeded(uid);
      } catch (_) {
        // Still read the shared aggregate if the legacy backfill is denied.
      }
    }

    final snapshot = await _db.collection('public_stats').doc(_statsId).get();
    final value = snapshot.data()?['count'];
    if (value is num) return value.toInt();
    return uid == null ? 0 : 1;
  }

  Future<void> _countLegacyProfileIfNeeded(String uid) async {
    final profileRef = _db.collection('users').doc(uid);
    final countRef = _db.collection('public_stats').doc(_statsId);

    await _db.runTransaction((transaction) async {
      final profile = await transaction.get(profileRef);
      if (!profile.exists) return;

      final countDoc = await transaction.get(countRef);
      final countValue = countDoc.data()?['count'];
      final currentCount = countValue is num ? countValue.toInt() : 0;
      final wasCounted = profile.data()?['countedForStats'] == true;

      if (!countDoc.exists) {
        // Recover a missing aggregate when an existing account opens the app.
        transaction.set(countRef, {'count': 1});
      } else if (!wasCounted) {
        transaction.update(countRef, {'count': currentCount + 1});
      }

      if (!wasCounted) {
        transaction.update(profileRef, {'countedForStats': true});
      }
    });
  }
}
