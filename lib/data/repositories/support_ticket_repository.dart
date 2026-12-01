import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../core/constants/firestore_collections.dart';
import '../models/support_ticket_model.dart';

class SupportTicketRepository extends GetxService {
  static SupportTicketRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<SupportTicketModel>> streamAllTickets() {
    return _db
        .collection(FirestoreCollections.supportTickets)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map(SupportTicketModel.fromSnapshot).toList();
      list.sort((a, b) {
        final da = a.createdAt ?? DateTime(1970);
        final db = b.createdAt ?? DateTime(1970);
        return db.compareTo(da);
      });
      return list;
    });
  }

  Future<void> markResolved(String ticketDocId) async {
    await _db
        .collection(FirestoreCollections.supportTickets)
        .doc(ticketDocId)
        .update({'status': 'resolved'});
  }
}
