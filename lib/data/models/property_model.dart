import 'package:cloud_firestore/cloud_firestore.dart';

class PropertyModel {
  final String id;
  final String propertyId;
  final String ownerId;
  final String ownerName;
  final String ownerPhone;
  final String title;
  final String description;
  final String propertyType;
  final String roomType;
  final String genderPreference;
  final num price;
  final num maintenance;
  final num securityDeposit;
  final String location;
  final double? latitude;
  final double? longitude;
  final int bedrooms;
  final int bathrooms;
  final num areaSqFt;
  final bool isFurnished;
  final bool hasParking;
  final String floor;
  final List<String> amenities;
  final String heroImage;
  final List<String> galleryImages;
  final num rating;
  final String availability;
  final bool isFeatured;
  final String approvalStatus;
  final DateTime? createdAt;

  const PropertyModel({
    required this.id,
    required this.propertyId,
    required this.ownerId,
    required this.ownerName,
    required this.ownerPhone,
    required this.title,
    required this.description,
    required this.propertyType,
    required this.roomType,
    required this.genderPreference,
    required this.price,
    required this.maintenance,
    required this.securityDeposit,
    required this.location,
    this.latitude,
    this.longitude,
    required this.bedrooms,
    required this.bathrooms,
    required this.areaSqFt,
    required this.isFurnished,
    required this.hasParking,
    required this.floor,
    required this.amenities,
    required this.heroImage,
    required this.galleryImages,
    required this.rating,
    required this.availability,
    required this.isFeatured,
    required this.approvalStatus,
    this.createdAt,
  });

  factory PropertyModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    DateTime? parsedDate;
    final rawCreatedAt = data['createdAt'];
    if (rawCreatedAt is Timestamp) {
      parsedDate = rawCreatedAt.toDate();
    } else if (rawCreatedAt is String) {
      parsedDate = DateTime.tryParse(rawCreatedAt);
    }

    return PropertyModel(
      id: doc.id,
      propertyId: (data['propertyId'] ?? doc.id).toString(),
      ownerId: (data['ownerId'] ?? '').toString(),
      ownerName: (data['ownerName'] ?? 'Owner').toString(),
      ownerPhone: (data['ownerPhone'] ?? '').toString(),
      title: (data['title'] ?? 'Untitled Property').toString(),
      description: (data['description'] ?? '').toString(),
      propertyType: (data['propertyType'] ?? 'Property').toString(),
      roomType: (data['roomType'] ?? '').toString(),
      genderPreference: (data['genderPreference'] ?? '').toString(),
      price: _toNum(data['price']),
      maintenance: _toNum(data['maintenance']),
      securityDeposit: _toNum(data['securityDeposit']),
      location: (data['location'] ?? 'Location not provided').toString(),
      latitude: _toDoubleOrNull(data['latitude']),
      longitude: _toDoubleOrNull(data['longitude']),
      bedrooms: _toInt(data['bedrooms']),
      bathrooms: _toInt(data['bathrooms']),
      areaSqFt: _toNum(data['areaSqFt']),
      isFurnished: data['isFurnished'] == true,
      hasParking: data['hasParking'] == true,
      floor: (data['floor'] ?? '').toString(),
      amenities: _toStringList(data['amenities']),
      heroImage: (data['heroImage'] ?? '').toString(),
      galleryImages: _toStringList(data['galleryImages']),
      rating: _toNum(data['rating']),
      availability: (data['availability'] ?? '').toString(),
      isFeatured: data['isFeatured'] == true,
      approvalStatus:
          (data['approvalStatus'] ?? 'pending').toString().toLowerCase(),
      createdAt: parsedDate,
    );
  }

  static num _toNum(dynamic value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value) ?? 0;
    return 0;
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static double? _toDoubleOrNull(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static List<String> _toStringList(dynamic value) {
    if (value is Iterable) {
      return value.map((e) => e.toString()).toList();
    }
    return const [];
  }
}
