import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../core/constants/firestore_collections.dart';
import '../models/user_model.dart';

class UserRepository extends GetxService {
  static UserRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<UserModel>> streamAllUsers() {
    return _db
        .collection(FirestoreCollections.users)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map(UserModel.fromSnapshot).toList();
      list.sort((a, b) {
        final da = a.createdAt ?? DateTime(1970);
        final db = b.createdAt ?? DateTime(1970);
        return db.compareTo(da);
      });
      return list;
    });
  }
}
