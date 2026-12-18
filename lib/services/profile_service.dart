import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/profile_model.dart';

/// قراءة وتحديث بيانات الملف الشخصي من Firestore (collection: users).
/// uid بييجي من FirebaseAuth (نفس الجلسة اللي بيديرها AuthService - Member 3)
/// بدون تكرار منطق تسجيل الدخول.
class ProfileService {
  ProfileService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');

  String get _uid {
    final u = _auth.currentUser;
    if (u == null) throw StateError('لا يوجد مستخدم مسجّل الدخول');
    return u.uid;
  }

  Stream<ProfileModel?> watchProfile() => _users
      .doc(_uid)
      .snapshots()
      .map((s) => s.exists ? ProfileModel.fromMap(s.id, s.data()!) : null);

  Future<ProfileModel?> getProfile() async {
    final s = await _users.doc(_uid).get();
    return s.exists ? ProfileModel.fromMap(s.id, s.data()!) : null;
  }

  Future<void> updateProfile(ProfileModel p) async {
    try {
      await _users.doc(_uid).set(p.toUpdateMap(), SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw Exception(_msg(e));
    }
  }

  String _msg(FirebaseException e) => switch (e.code) {
    'permission-denied' => 'ليس لديك صلاحية لتعديل هذه البيانات',
    'unavailable' => 'تعذّر الاتصال، تحقق من الإنترنت',
    _ => 'حدث خطأ أثناء الحفظ، حاول مرة أخرى',
  };
}
