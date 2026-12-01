import 'package:cloud_firestore/cloud_firestore.dart';

class CouponModel {
  final String id;
  final String code;
  final String discountPercent;
  final bool isActive;

  const CouponModel({
    required this.id,
    required this.code,
    required this.discountPercent,
    required this.isActive,
  });

  factory CouponModel.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return CouponModel(
      id: doc.id,
      code: (data['code'] ?? doc.id).toString().toUpperCase(),
      discountPercent: (data['discountPercent'] ?? '0%').toString(),
      isActive: data['isActive'] == true,
    );
  }
}
