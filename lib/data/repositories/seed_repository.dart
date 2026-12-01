import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../core/constants/firestore_collections.dart';

class SeedRepository extends GetxService {
  static SeedRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Seeds sample documents across collections using deterministic `seed_*` IDs.
  /// Existing documents (including all friend-created data) are never overwritten.
  Future<Map<String, int>> seedSampleData() async {
    int added = 0;
    int skipped = 0;
    final now = Timestamp.now();

    Future<void> insertIfAbsent(
      String collection,
      String docId,
      Map<String, dynamic> data,
    ) async {
      final ref = _db.collection(collection).doc(docId);
      final snap = await ref.get();
      if (snap.exists) {
        skipped++;
        return;
      }
      await ref.set(data);
      added++;
    }

    // 1. Sample Users (Tenants & Owners)
    final users = <String, Map<String, dynamic>>{
      'seed_user_tenant_1': {
        'uid': 'seed_user_tenant_1',
        'fullName': 'Marcus Chen',
        'email': 'marcus.chen@email.com',
        'phoneNumber': '+91 9876501001',
        'city': 'Ahmedabad',
        'gender': 'Male',
        'dob': '1999-05-14',
        'profilePicture': '',
        'role': 'tenant',
        'wishlist': <String>[],
        'assignedPropertyId': '',
        'createdAt': now,
      },
      'seed_user_owner_1': {
        'uid': 'seed_user_owner_1',
        'fullName': 'Priya Shah',
        'email': 'priya.shah@property.net',
        'phoneNumber': '+91 9876501002',
        'city': 'Ahmedabad',
        'gender': 'Female',
        'dob': '1990-08-22',
        'profilePicture': '',
        'role': 'owner',
        'wishlist': <String>[],
        'assignedPropertyId': '',
        'createdAt': now,
      },
      'seed_user_tenant_2': {
        'uid': 'seed_user_tenant_2',
        'fullName': 'Sarah Jenkins',
        'email': 'sarah.j@fitlife.com',
        'phoneNumber': '+91 9876501003',
        'city': 'Ahmedabad',
        'gender': 'Female',
        'dob': '2001-02-10',
        'profilePicture': '',
        'role': 'tenant',
        'wishlist': <String>[],
        'assignedPropertyId': '',
        'createdAt': now,
      },
      'seed_user_owner_2': {
        'uid': 'seed_user_owner_2',
        'fullName': 'Rahul Patel',
        'email': 'rahul.patel@email.com',
        'phoneNumber': '+91 9876501004',
        'city': 'Ahmedabad',
        'gender': 'Male',
        'dob': '1988-11-03',
        'profilePicture': '',
        'role': 'owner',
        'wishlist': <String>[],
        'assignedPropertyId': '',
        'createdAt': now,
      },
    };

    for (final entry in users.entries) {
      await insertIfAbsent(FirestoreCollections.users, entry.key, entry.value);
    }

    // 2. Sample Properties
    final properties = <String, Map<String, dynamic>>{
      'seed_prop_1': {
        'propertyId': 'seed_prop_1',
        'ownerId': 'seed_user_owner_2',
        'ownerName': 'Rahul Patel',
        'ownerPhone': '+91 9876501004',
        'title': 'Urban Loft',
        'description': 'Spacious modern loft near Navrangpura.',
        'propertyType': 'Apartment',
        'roomType': '2 BHK',
        'genderPreference': 'Any',
        'price': 35000,
        'maintenance': 2000,
        'securityDeposit': 70000,
        'location': 'Navrangpura, Ahmedabad',
        'latitude': 23.0365,
        'longitude': 72.5611,
        'bedrooms': 2,
        'bathrooms': 2,
        'areaSqFt': 1150,
        'isFurnished': true,
        'hasParking': true,
        'floor': '4th Floor',
        'amenities': ['WiFi', 'AC', 'Parking', 'Lift'],
        'heroImage':
            'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=900',
        'galleryImages': [
          'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=900',
        ],
        'rating': 4.6,
        'availability': 'Immediate',
        'isFeatured': false,
        'approvalStatus': 'pending',
        'createdAt': now,
      },
      'seed_prop_2': {
        'propertyId': 'seed_prop_2',
        'ownerId': 'seed_user_owner_1',
        'ownerName': 'Priya Shah',
        'ownerPhone': '+91 9876501002',
        'title': 'Green Valley PG',
        'description': 'Clean student PG with meals and high-speed WiFi.',
        'propertyType': 'PG / Hostel',
        'roomType': 'Twin Sharing',
        'genderPreference': 'Girls',
        'price': 12000,
        'maintenance': 0,
        'securityDeposit': 12000,
        'location': 'Prahlad Nagar, Ahmedabad',
        'latitude': 23.0120,
        'longitude': 72.5105,
        'bedrooms': 1,
        'bathrooms': 1,
        'areaSqFt': 260,
        'isFurnished': true,
        'hasParking': false,
        'floor': '2nd Floor',
        'amenities': ['WiFi', 'Meals', 'Laundry'],
        'heroImage':
            'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?w=900',
        'galleryImages': [
          'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?w=900',
        ],
        'rating': 4.4,
        'availability': 'Immediate',
        'isFeatured': true,
        'approvalStatus': 'pending',
        'createdAt': now,
      },
      'seed_prop_3': {
        'propertyId': 'seed_prop_3',
        'ownerId': 'seed_user_owner_2',
        'ownerName': 'Rahul Patel',
        'ownerPhone': '+91 9876501004',
        'title': 'City View Apartment',
        'description': 'Bright 2 BHK apartment in Satellite.',
        'propertyType': 'Apartment',
        'roomType': '2 BHK',
        'genderPreference': 'Family',
        'price': 28000,
        'maintenance': 1500,
        'securityDeposit': 56000,
        'location': 'Satellite, Ahmedabad',
        'latitude': 23.0258,
        'longitude': 72.5194,
        'bedrooms': 2,
        'bathrooms': 2,
        'areaSqFt': 1050,
        'isFurnished': true,
        'hasParking': true,
        'floor': '6th Floor',
        'amenities': ['WiFi', 'Parking', 'Security'],
        'heroImage':
            'https://images.unsplash.com/photo-1600566753086-00f18fb6b3ea?w=900',
        'galleryImages': [
          'https://images.unsplash.com/photo-1600566753086-00f18fb6b3ea?w=900',
        ],
        'rating': 4.8,
        'availability': 'Available',
        'isFeatured': true,
        'approvalStatus': 'approved',
        'createdAt': now,
      },
    };

    for (final entry in properties.entries) {
      await insertIfAbsent(
        FirestoreCollections.properties,
        entry.key,
        entry.value,
      );
    }

    // 3. Sample Support Tickets
    final tickets = <String, Map<String, dynamic>>{
      'seed_ticket_1': {
        'ticketId': 'seed_ticket_1',
        'userId': 'seed_user_tenant_1',
        'fullName': 'Marcus Chen',
        'email': 'marcus.chen@email.com',
        'subject': 'Maintenance issue',
        'message': 'Water heater in Room 204 is not heating properly.',
        'status': 'open',
        'createdAt': now,
      },
      'seed_ticket_2': {
        'ticketId': 'seed_ticket_2',
        'userId': 'seed_user_tenant_2',
        'fullName': 'Sarah Jenkins',
        'email': 'sarah.j@fitlife.com',
        'subject': 'Payment clarification',
        'message': 'Need receipt confirmation for October rent.',
        'status': 'pending',
        'createdAt': now,
      },
      'seed_ticket_3': {
        'ticketId': 'seed_ticket_3',
        'userId': 'seed_user_owner_1',
        'fullName': 'Priya Shah',
        'email': 'priya.shah@property.net',
        'subject': 'Property details update',
        'message': 'Please verify updated amenities for Green Valley PG.',
        'status': 'resolved',
        'createdAt': now,
      },
    };

    for (final entry in tickets.entries) {
      await insertIfAbsent(
        FirestoreCollections.supportTickets,
        entry.key,
        entry.value,
      );
    }

    // 4. Sample Coupons
    final coupons = <String, Map<String, dynamic>>{
      'RENT10': {
        'code': 'RENT10',
        'discountPercent': '10%',
        'isActive': true,
      },
      'SAVE20': {
        'code': 'SAVE20',
        'discountPercent': '20%',
        'isActive': true,
      },
    };

    for (final entry in coupons.entries) {
      await insertIfAbsent(
        FirestoreCollections.coupons,
        entry.key,
        entry.value,
      );
    }

    // 5. Sample Visits & Rental Requests
    await insertIfAbsent(FirestoreCollections.visits, 'seed_visit_1', {
      'visitId': 'seed_visit_1',
      'propertyId': 'seed_prop_3',
      'propertyTitle': 'City View Apartment',
      'userId': 'seed_user_tenant_1',
      'status': 'pending',
      'createdAt': now,
    });

    await insertIfAbsent(
      FirestoreCollections.rentalRequests,
      'seed_rental_1',
      {
        'requestId': 'seed_rental_1',
        'propertyId': 'seed_prop_3',
        'propertyTitle': 'City View Apartment',
        'userId': 'seed_user_tenant_2',
        'status': 'approved',
        'createdAt': now,
      },
    );

    return {'added': added, 'skipped': skipped};
  }
}
