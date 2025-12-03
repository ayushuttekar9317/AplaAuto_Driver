// lib/models/driver_model.dart

class DriverModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String? profilePhoto;
  final double rating;
  final int totalRides;
  final String status; // ONLINE, OFFLINE, BUSY
  final bool isVerified;
  final DateTime createdAt;
  final DateTime? updatedAt;

  DriverModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.profilePhoto,
    this.rating = 5.0,
    this.totalRides = 0,
    this.status = 'OFFLINE',
    this.isVerified = false,
    required this.createdAt,
    this.updatedAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'profilePhoto': profilePhoto,
      'rating': rating,
      'totalRides': totalRides,
      'status': status,
      'isVerified': isVerified,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Create from Firestore Map
  factory DriverModel.fromMap(Map<String, dynamic> map) {
    return DriverModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      profilePhoto: map['profilePhoto'],
      rating: (map['rating'] ?? 5.0).toDouble(),
      totalRides: map['totalRides'] ?? 0,
      status: map['status'] ?? 'OFFLINE',
      isVerified: map['isVerified'] ?? false,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : null,
    );
  }

  // CopyWith method
  DriverModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? profilePhoto,
    double? rating,
    int? totalRides,
    String? status,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DriverModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      rating: rating ?? this.rating,
      totalRides: totalRides ?? this.totalRides,
      status: status ?? this.status,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}