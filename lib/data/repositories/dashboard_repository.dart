import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../core/constants/firestore_collections.dart';

class DashboardRepository extends GetxService {
  static DashboardRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> streamUsers() {
    return _db.collection(FirestoreCollections.users).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamProperties() {
    return _db.collection(FirestoreCollections.properties).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamSupportTickets() {
    return _db.collection(FirestoreCollections.supportTickets).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamVisits() {
    return _db.collection(FirestoreCollections.visits).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamRentalRequests() {
    return _db.collection(FirestoreCollections.rentalRequests).snapshots();
  }

  Future<void> updatePropertyApprovalStatus({
    required String propertyId,
    required String approvalStatus,
  }) async {
    await _db
        .collection(FirestoreCollections.properties)
        .doc(propertyId)
        .update({'approvalStatus': approvalStatus});
  }
}
