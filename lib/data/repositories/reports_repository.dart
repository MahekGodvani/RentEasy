import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../core/constants/firestore_collections.dart';

class ReportsRepository extends GetxService {
  static ReportsRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> streamUsers() =>
      _db.collection(FirestoreCollections.users).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> streamProperties() =>
      _db.collection(FirestoreCollections.properties).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> streamSupportTickets() =>
      _db.collection(FirestoreCollections.supportTickets).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> streamVisits() =>
      _db.collection(FirestoreCollections.visits).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> streamRentalRequests() =>
      _db.collection(FirestoreCollections.rentalRequests).snapshots();
}
