import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../core/constants/firestore_collections.dart';
import '../models/coupon_model.dart';

class CouponRepository extends GetxService {
  static CouponRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<CouponModel>> streamCoupons() {
    return _db
        .collection(FirestoreCollections.coupons)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map(CouponModel.fromSnapshot).toList();
      list.sort((a, b) => a.code.compareTo(b.code));
      return list;
    });
  }

  Future<void> createCoupon({
    required String code,
    required String discountPercent,
  }) async {
    final upperCode = code.trim().toUpperCase();
    final trimmedDiscount = discountPercent.trim();
    final normalizedDiscount =
        trimmedDiscount.endsWith('%') ? trimmedDiscount : '$trimmedDiscount%';

    await _db.collection(FirestoreCollections.coupons).doc(upperCode).set({
      'code': upperCode,
      'discountPercent': normalizedDiscount,
      'isActive': true,
    });
  }

  Future<void> toggleCoupon({
    required String code,
    required bool isActive,
  }) async {
    await _db
        .collection(FirestoreCollections.coupons)
        .doc(code)
        .update({'isActive': isActive});
  }
}
