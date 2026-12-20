import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/hospital_booking_model.dart';
import '../models/hospital_model.dart';

class HospitalBookingService {
  HospitalBookingService({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _bookings(String uid) =>
      _db.collection('users').doc(uid).collection('hospital_bookings');

  Stream<List<HospitalBookingModel>> watchMyBookings() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(const []);

    return _bookings(uid)
        .orderBy('confirmedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(HospitalBookingModel.fromDoc).toList(),
        );
  }

  /// Returns the current expiry if this hospital is still booked.
  Future<DateTime?> bookHospital(HospitalModel hospital) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('سجّل الدخول لتأكيد التوجه للمستشفى');

    final bookingRef = _bookings(uid).doc(hospital.id);
    final existing = await bookingRef.get();
    final expiry = (existing.data()?['expiresAt'] as Timestamp?)?.toDate();
    final now = DateTime.now();
    if (existing.exists && expiry != null && expiry.isAfter(now)) return expiry;

    final expiresAt = now.add(const Duration(days: 2));
    await bookingRef.set({
      'hospitalId': hospital.id,
      'hospitalName': hospital.name,
      'city': hospital.city,
      'address': hospital.address,
      'confirmedAt': Timestamp.fromDate(now),
      'expiresAt': Timestamp.fromDate(expiresAt),
    });
    return null;
  }

  Future<void> cancelBooking(String hospitalId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw StateError('سجّل الدخول لإلغاء الحجز');
    await _bookings(uid).doc(hospitalId).delete();
  }
}
