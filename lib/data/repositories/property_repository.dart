import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../core/constants/firestore_collections.dart';
import '../models/property_model.dart';

class PropertyRepository extends GetxService {
  static PropertyRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<PropertyModel>> streamAllProperties() {
    return _db
        .collection(FirestoreCollections.properties)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map(PropertyModel.fromSnapshot).toList();
      list.sort((a, b) {
        final da = a.createdAt ?? DateTime(1970);
        final db = b.createdAt ?? DateTime(1970);
        return db.compareTo(da);
      });
      return list;
    });
  }

  Future<void> updateApprovalStatus({
    required String propertyId,
    required String approvalStatus,
  }) async {
    await _db
        .collection(FirestoreCollections.properties)
        .doc(propertyId)
        .update({'approvalStatus': approvalStatus});
  }

  Future<void> toggleFeatured({
    required String propertyId,
    required bool isFeatured,
  }) async {
    await _db
        .collection(FirestoreCollections.properties)
        .doc(propertyId)
        .update({'isFeatured': isFeatured});
  }
}
