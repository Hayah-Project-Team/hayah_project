import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  Future<void> saveUser(UserModel user) async {
    final userRef = _users.doc(user.uid);
    final countRef = _db.collection('public_stats').doc('user_count');

    await _db.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userRef);
      final countSnapshot = await transaction.get(countRef);
      final wasCounted = userSnapshot.data()?['countedForStats'] == true;

      if (!wasCounted) {
        final rawCount = countSnapshot.data()?['count'];
        final currentCount = rawCount is num ? rawCount.toInt() : 0;
        transaction.set(countRef, {'count': currentCount + 1});
      }

      transaction.set(userRef, {
        ...user.toMap(),
        'countedForStats': true,
      }, SetOptions(merge: true));
    });
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();

    if (!doc.exists || doc.data() == null) {
      return null;
    }

    return UserModel.fromMap(doc.id, doc.data()!);
  }

  Stream<UserModel?> watchUser(String uid) =>
      _users.doc(uid).snapshots().map((doc) {
        final data = doc.data();
        if (!doc.exists || data == null) return null;
        return UserModel.fromMap(doc.id, data);
      });

  Future<void> updateUserRole(String uid, String role) async {
    await _users.doc(uid).update({'role': role});
  }
}
