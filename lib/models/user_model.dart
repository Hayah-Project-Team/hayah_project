
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final String? role;
  final DateTime? createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    this.role,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory UserModel.fromMap(
      String uid,
      Map<String, dynamic> map,
      ) {
    final timestamp = map['createdAt'];

    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      role: map['role'],
      createdAt: timestamp is Timestamp
          ? timestamp.toDate()
          : null,
    );
  }
}
