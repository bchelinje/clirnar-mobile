import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { client, cleaner, admin }

enum CleanerLevel { bronze, silver, gold }

class UserModel {
  final String id;
  final String email;
  final String? phoneNumber;
  final String fullName;
  final UserRole role;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;

  // Cleaner-specific fields
  final CleanerProfile? cleanerProfile;

  // Client-specific fields
  final ClientProfile? clientProfile;

  UserModel({
    required this.id,
    required this.email,
    this.phoneNumber,
    required this.fullName,
    required this.role,
    this.photoUrl,
    required this.createdAt,
    required this.updatedAt,
    this.isActive = true,
    this.cleanerProfile,
    this.clientProfile,
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      id: doc.id,
      email: data['email'] ?? '',
      phoneNumber: data['phoneNumber'],
      fullName: data['fullName'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.name == data['role'],
        orElse: () => UserRole.client,
      ),
      photoUrl: data['photoUrl'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      isActive: data['isActive'] ?? true,
      cleanerProfile: data['cleanerProfile'] != null
          ? CleanerProfile.fromMap(data['cleanerProfile'])
          : null,
      clientProfile: data['clientProfile'] != null
          ? ClientProfile.fromMap(data['clientProfile'])
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'phoneNumber': phoneNumber,
      'fullName': fullName,
      'role': role.name,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'isActive': isActive,
      'cleanerProfile': cleanerProfile?.toMap(),
      'clientProfile': clientProfile?.toMap(),
    };
  }

  UserModel copyWith({
    String? email,
    String? phoneNumber,
    String? fullName,
    UserRole? role,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    CleanerProfile? cleanerProfile,
    ClientProfile? clientProfile,
  }) {
    return UserModel(
      id: id,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      cleanerProfile: cleanerProfile ?? this.cleanerProfile,
      clientProfile: clientProfile ?? this.clientProfile,
    );
  }
}

class CleanerProfile {
  final String bio;
  final double serviceRadiusMiles;
  final CleanerLevel level;
  final double rating;
  final int totalJobs;
  final int totalReviews;
  final List<String> availability; // e.g., ['monday_morning', 'tuesday_afternoon']
  final bool isVerified;
  final String? stripeConnectId;
  final GeoLocation? currentLocation;

  CleanerProfile({
    required this.bio,
    required this.serviceRadiusMiles,
    this.level = CleanerLevel.bronze,
    this.rating = 0.0,
    this.totalJobs = 0,
    this.totalReviews = 0,
    this.availability = const [],
    this.isVerified = false,
    this.stripeConnectId,
    this.currentLocation,
  });

  factory CleanerProfile.fromMap(Map<String, dynamic> map) {
    return CleanerProfile(
      bio: map['bio'] ?? '',
      serviceRadiusMiles: (map['serviceRadiusMiles'] ?? 10.0).toDouble(),
      level: CleanerLevel.values.firstWhere(
        (e) => e.name == map['level'],
        orElse: () => CleanerLevel.bronze,
      ),
      rating: (map['rating'] ?? 0.0).toDouble(),
      totalJobs: map['totalJobs'] ?? 0,
      totalReviews: map['totalReviews'] ?? 0,
      availability: List<String>.from(map['availability'] ?? []),
      isVerified: map['isVerified'] ?? false,
      stripeConnectId: map['stripeConnectId'],
      currentLocation: map['currentLocation'] != null
          ? GeoLocation.fromMap(map['currentLocation'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'bio': bio,
      'serviceRadiusMiles': serviceRadiusMiles,
      'level': level.name,
      'rating': rating,
      'totalJobs': totalJobs,
      'totalReviews': totalReviews,
      'availability': availability,
      'isVerified': isVerified,
      'stripeConnectId': stripeConnectId,
      'currentLocation': currentLocation?.toMap(),
    };
  }
}

class ClientProfile {
  final String? defaultAddress;
  final int totalJobsPosted;
  final List<String> favoriteCleaners;
  final String? stripeCustomerId;

  ClientProfile({
    this.defaultAddress,
    this.totalJobsPosted = 0,
    this.favoriteCleaners = const [],
    this.stripeCustomerId,
  });

  factory ClientProfile.fromMap(Map<String, dynamic> map) {
    return ClientProfile(
      defaultAddress: map['defaultAddress'],
      totalJobsPosted: map['totalJobsPosted'] ?? 0,
      favoriteCleaners: List<String>.from(map['favoriteCleaners'] ?? []),
      stripeCustomerId: map['stripeCustomerId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'defaultAddress': defaultAddress,
      'totalJobsPosted': totalJobsPosted,
      'favoriteCleaners': favoriteCleaners,
      'stripeCustomerId': stripeCustomerId,
    };
  }
}

class GeoLocation {
  final double latitude;
  final double longitude;
  final GeoPoint geopoint;

  GeoLocation({
    required this.latitude,
    required this.longitude,
  }) : geopoint = GeoPoint(latitude, longitude);

  factory GeoLocation.fromMap(Map<String, dynamic> map) {
    // Handle both GeoPoint object and Map with latitude/longitude
    double lat, lng;

    if (map['geopoint'] != null) {
      final geopoint = map['geopoint'];
      if (geopoint is GeoPoint) {
        // Direct GeoPoint object
        lat = geopoint.latitude;
        lng = geopoint.longitude;
      } else if (geopoint is Map) {
        // Map with latitude/longitude
        lat = (geopoint['latitude'] ?? map['latitude'] ?? 0.0).toDouble();
        lng = (geopoint['longitude'] ?? map['longitude'] ?? 0.0).toDouble();
      } else {
        // Fallback to top-level latitude/longitude
        lat = (map['latitude'] ?? 0.0).toDouble();
        lng = (map['longitude'] ?? 0.0).toDouble();
      }
    } else {
      // Use top-level latitude/longitude fields
      lat = (map['latitude'] ?? 0.0).toDouble();
      lng = (map['longitude'] ?? 0.0).toDouble();
    }

    return GeoLocation(
      latitude: lat,
      longitude: lng,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'geopoint': geopoint,
    };
  }
}
