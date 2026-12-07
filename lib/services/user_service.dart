import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  Future<void> saveUser(UserModel user) async {
    await _users.doc(user.uid).set(user.toMap(), SetOptions(merge: true));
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
