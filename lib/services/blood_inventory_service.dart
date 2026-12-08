import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hayah_project/models/blood_inventory_model.dart';

class BloodInventoryService {
  final FirebaseFirestore _firestore;
  final String _collectionName = 'blood_inventory';

  BloodInventoryService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

get _inventoryCollection => _firestore.collection(_collectionName);
      

  /// إضافة سجل مخزون دم جديد وإرجاع المعرف المُنشأ
  Future<String> addInventoryItem(BloodInventoryModel item) async {
    final docRef = _inventoryCollection.doc();
    final itemWithId = item.copyWith(
      id: docRef.id,
      updatedAt: DateTime.now(),
    );

    await docRef.set(itemWithId.toMap());
    return docRef.id;
  }
  

  /// متابعة جميع سجلات مخزون الدم لحظياً مرتبة حسب تاريخ الصلاحية
  Stream<List<BloodInventoryModel>> watchAllInventory() {
    return _inventoryCollection
        .orderBy('expiryDate', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => BloodInventoryModel.fromMap(
                  doc.data(),
                  documentId: doc.id,
                ),
              )
              .toList(),
        );
  }

  /// متابعة مخزون الدم حسب فصيلة دم معينة لحظياً
  Stream<List<BloodInventoryModel>> watchInventoryByBloodType(String bloodType) {
    return _inventoryCollection
        .where('bloodType', isEqualTo: bloodType)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => BloodInventoryModel.fromMap(
                  doc.data(),
                  documentId: doc.id,
                ),
              )
              .toList(),
        );
  }

  /// متابعة مخزون الدم حسب المدينة لحظياً
  Stream<List<BloodInventoryModel>> watchInventoryByCity(String city) {
    return _inventoryCollection
        .where('city', isEqualTo: city)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => BloodInventoryModel.fromMap(
                  doc.data(),
                  documentId: doc.id,
                ),
              )
              .toList(),
        );
  }

  /// تحديث عدد الوحدات المتاحة وتاريخ التحديث
  Future<void> updateAvailableUnits({
    required String itemId,
    required int unitsAvailable,
  }) async {
    await _inventoryCollection.doc(itemId).update({
      'unitsAvailable': unitsAvailable < 0 ? 0 : unitsAvailable,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  /// حذف سجل مخزون حسب المعرف
  Future<void> deleteInventoryItem(String itemId) async {
    await _inventoryCollection.doc(itemId).delete();
  }
}