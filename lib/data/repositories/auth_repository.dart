import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../core/constants/firestore_collections.dart';

class AuthRepository extends GetxService {
  static AuthRepository get instance => Get.find();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user != null) {
      final profile = await fetchUserProfile(user.uid);
      if (profile != null) {
        final role = (profile['role'] ?? '').toString().toLowerCase();
        if (role.isNotEmpty && role != 'admin') {
          await _auth.signOut();
          throw FirebaseAuthException(
            code: 'admin-only',
            message: 'Access denied. Only administrator accounts can sign in.',
          );
        }
      }
    }

    return credential;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<Map<String, dynamic>?> fetchUserProfile(String uid) async {
    final doc = await _db
        .collection(FirestoreCollections.users)
        .doc(uid)
        .get();
    return doc.exists ? doc.data() : null;
  }

  Future<void> updateAdminName(String fullName) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await user.updateDisplayName(fullName.trim());

    final docRef = _db.collection(FirestoreCollections.users).doc(user.uid);
    final doc = await docRef.get();
    if (doc.exists) {
      // Partial update only — never overwrite shared user fields.
      await docRef.update({'fullName': fullName.trim()});
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Creates the admin user in Firebase Auth (if missing) and ensures
  /// their `users/{uid}` document has `role: 'admin'` without overwriting
  /// any other existing user documents.
  Future<void> setupAdminAccount({
    required String email,
    required String password,
  }) async {
    UserCredential credential;
    try {
      credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        credential = await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      } else {
        rethrow;
      }
    }

    final user = credential.user;
    if (user == null) return;

    await user.updateDisplayName('Admin');

    final docRef = _db.collection(FirestoreCollections.users).doc(user.uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'uid': user.uid,
        'fullName': 'Admin',
        'email': email.trim(),
        'phoneNumber': '',
        'city': '',
        'gender': '',
        'dob': '',
        'profilePicture': '',
        'role': 'admin',
        'wishlist': <String>[],
        'assignedPropertyId': '',
        'createdAt': Timestamp.now(),
      });
    } else {
      await docRef.update({'role': 'admin'});
    }
  }
}
