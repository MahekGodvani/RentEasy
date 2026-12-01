import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String uid;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String city;
  final String gender;
  final String dob;
  final String profilePicture;
  final String role;
  final List<String> wishlist;
  final String assignedPropertyId;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.uid,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.city,
    required this.gender,
    required this.dob,
    required this.profilePicture,
    required this.role,
    required this.wishlist,
    required this.assignedPropertyId,
    this.createdAt,
  });

  factory UserModel.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    DateTime? parsedDate;
    final rawCreatedAt = data['createdAt'];
    if (rawCreatedAt is Timestamp) {
      parsedDate = rawCreatedAt.toDate();
    } else if (rawCreatedAt is String) {
      parsedDate = DateTime.tryParse(rawCreatedAt);
    }

    final rawWishlist = data['wishlist'];
    final wishlist = rawWishlist is Iterable
        ? rawWishlist.map((e) => e.toString()).toList()
        : const <String>[];

    return UserModel(
      id: doc.id,
      uid: (data['uid'] ?? doc.id).toString(),
      fullName: (data['fullName'] ?? 'Unnamed User').toString(),
      email: (data['email'] ?? '').toString(),
      phoneNumber: (data['phoneNumber'] ?? '').toString(),
      city: (data['city'] ?? '').toString(),
      gender: (data['gender'] ?? '').toString(),
      dob: (data['dob'] ?? '').toString(),
      profilePicture: (data['profilePicture'] ?? '').toString(),
      role: (data['role'] ?? 'tenant').toString().toLowerCase(),
      wishlist: wishlist,
      assignedPropertyId: (data['assignedPropertyId'] ?? '').toString(),
      createdAt: parsedDate,
    );
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .toList();
    if (parts.isEmpty) return 'U';
    return parts.map((p) => p[0].toUpperCase()).join();
  }
}
