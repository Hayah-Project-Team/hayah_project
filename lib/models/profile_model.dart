import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileModel {
  final String uid;
  final String fullName;
  final String email;
  final String phone;
  final String role; // donor | patient | admin
  final String bloodType;
  final String city;
  final DateTime? lastDonationDate;

  const ProfileModel({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    this.bloodType = '',
    this.city = '',
    this.lastDonationDate,
  });

  factory ProfileModel.fromMap(String uid, Map<String, dynamic> m) =>
      ProfileModel(
        uid: uid,
        fullName: (m['fullName'] ?? m['name'] ?? '') as String,
        email: (m['email'] ?? '') as String,
        phone: (m['phone'] ?? '') as String,
        role: (m['role'] as String?) ?? 'donor',
        bloodType: (m['bloodType'] ?? '') as String,
        city: (m['city'] ?? '') as String,
        lastDonationDate: (m['lastDonationDate'] as Timestamp?)?.toDate(),
      );

  /// الحقول القابلة للتعديل فقط (الإيميل والدور لا يتغيروا من هنا).
  Map<String, dynamic> toUpdateMap() => {
    'name': fullName,
    'phone': phone,
    'bloodType': bloodType,
    'city': city,
    if (lastDonationDate != null)
      'lastDonationDate': Timestamp.fromDate(lastDonationDate!),
  };

  ProfileModel copyWith({
    String? fullName,
    String? phone,
    String? bloodType,
    String? city,
    DateTime? lastDonationDate,
  }) => ProfileModel(
    uid: uid,
    email: email,
    role: role,
    fullName: fullName ?? this.fullName,
    phone: phone ?? this.phone,
    bloodType: bloodType ?? this.bloodType,
    city: city ?? this.city,
    lastDonationDate: lastDonationDate ?? this.lastDonationDate,
  );

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '؟';
    return parts.length == 1
        ? parts.first[0]
        : '${parts.first[0]} ${parts[1][0]}';
  }

  String get roleLabel => switch (role) {
    'patient' => 'مريض / مرافق',
    'admin' => 'مسؤول',
    _ => 'متبرع',
  };

  /// المتبرع يقدر يتبرع بعد 90 يوم من آخر تبرع.
  int get daysUntilEligible {
    if (lastDonationDate == null) return 0;
    final left = 90 - DateTime.now().difference(lastDonationDate!).inDays;
    return left > 0 ? left : 0;
  }

  bool get isEligible => daysUntilEligible == 0;
}
