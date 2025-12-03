// lib/models/active_ride_model.dart

class ActiveRideModel {
  final String id;
  final String rideRequestId;
  final String driverId;
  final String driverName;
  final String passengerId;
  final String passengerName;
  final String passengerPhone;
  final double passengerRating;
  
  // Pickup Details
  final String pickupAddress;
  final double pickupLat;
  final double pickupLng;
  
  // Drop Details
  final String dropAddress;
  final double dropLat;
  final double dropLng;
  
  // Ride Details
  final String vehicleType;
  final double distance; // in km
  final double estimatedFare;
  final double? actualFare;
  final String paymentMethod; // CASH, UPI, CARD, WALLET
  final String paymentStatus; // PENDING, PAID
  
  // Ride Status
  final String status; // ACCEPTED, ARRIVING, ARRIVED, STARTED, COMPLETED
  final DateTime acceptedAt;
  final DateTime? arrivedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  
  // OTP for ride verification
  final String? rideOtp;
  
  // Current location (updated in real-time)
  final double? currentLat;
  final double? currentLng;
  
  // Rating & Review
  final double? driverRating;
  final String? driverReview;
  final double? passengerRatingByDriver;
  final String? passengerReviewByDriver;

  ActiveRideModel({
    required this.id,
    required this.rideRequestId,
    required this.driverId,
    required this.driverName,
    required this.passengerId,
    required this.passengerName,
    required this.passengerPhone,
    this.passengerRating = 5.0,
    required this.pickupAddress,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropAddress,
    required this.dropLat,
    required this.dropLng,
    required this.vehicleType,
    required this.distance,
    required this.estimatedFare,
    this.actualFare,
    this.paymentMethod = 'CASH',
    this.paymentStatus = 'PENDING',
    required this.status,
    required this.acceptedAt,
    this.arrivedAt,
    this.startedAt,
    this.completedAt,
    this.rideOtp,
    this.currentLat,
    this.currentLng,
    this.driverRating,
    this.driverReview,
    this.passengerRatingByDriver,
    this.passengerReviewByDriver,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'rideRequestId': rideRequestId,
      'driverId': driverId,
      'driverName': driverName,
      'passengerId': passengerId,
      'passengerName': passengerName,
      'passengerPhone': passengerPhone,
      'passengerRating': passengerRating,
      'pickupAddress': pickupAddress,
      'pickupLat': pickupLat,
      'pickupLng': pickupLng,
      'dropAddress': dropAddress,
      'dropLat': dropLat,
      'dropLng': dropLng,
      'vehicleType': vehicleType,
      'distance': distance,
      'estimatedFare': estimatedFare,
      'actualFare': actualFare,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'status': status,
      'acceptedAt': acceptedAt.toIso8601String(),
      'arrivedAt': arrivedAt?.toIso8601String(),
      'startedAt': startedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'rideOtp': rideOtp,
      'currentLat': currentLat,
      'currentLng': currentLng,
      'driverRating': driverRating,
      'driverReview': driverReview,
      'passengerRatingByDriver': passengerRatingByDriver,
      'passengerReviewByDriver': passengerReviewByDriver,
    };
  }

  // Create from Firestore Map
  factory ActiveRideModel.fromMap(Map<String, dynamic> map) {
    return ActiveRideModel(
      id: map['id'] ?? '',
      rideRequestId: map['rideRequestId'] ?? '',
      driverId: map['driverId'] ?? '',
      driverName: map['driverName'] ?? '',
      passengerId: map['passengerId'] ?? '',
      passengerName: map['passengerName'] ?? '',
      passengerPhone: map['passengerPhone'] ?? '',
      passengerRating: (map['passengerRating'] ?? 5.0).toDouble(),
      pickupAddress: map['pickupAddress'] ?? '',
      pickupLat: (map['pickupLat'] ?? 0.0).toDouble(),
      pickupLng: (map['pickupLng'] ?? 0.0).toDouble(),
      dropAddress: map['dropAddress'] ?? '',
      dropLat: (map['dropLat'] ?? 0.0).toDouble(),
      dropLng: (map['dropLng'] ?? 0.0).toDouble(),
      vehicleType: map['vehicleType'] ?? 'AUTO',
      distance: (map['distance'] ?? 0.0).toDouble(),
      estimatedFare: (map['estimatedFare'] ?? 0.0).toDouble(),
      actualFare: map['actualFare'] != null ? (map['actualFare'] as num).toDouble() : null,
      paymentMethod: map['paymentMethod'] ?? 'CASH',
      paymentStatus: map['paymentStatus'] ?? 'PENDING',
      status: map['status'] ?? 'ACCEPTED',
      acceptedAt: DateTime.parse(map['acceptedAt']),
      arrivedAt: map['arrivedAt'] != null ? DateTime.parse(map['arrivedAt']) : null,
      startedAt: map['startedAt'] != null ? DateTime.parse(map['startedAt']) : null,
      completedAt: map['completedAt'] != null ? DateTime.parse(map['completedAt']) : null,
      rideOtp: map['rideOtp'],
      currentLat: map['currentLat'] != null ? (map['currentLat'] as num).toDouble() : null,
      currentLng: map['currentLng'] != null ? (map['currentLng'] as num).toDouble() : null,
      driverRating: map['driverRating'] != null ? (map['driverRating'] as num).toDouble() : null,
      driverReview: map['driverReview'],
      passengerRatingByDriver: map['passengerRatingByDriver'] != null 
          ? (map['passengerRatingByDriver'] as num).toDouble() 
          : null,
      passengerReviewByDriver: map['passengerReviewByDriver'],
    );
  }

  // CopyWith method for updating ride status
  ActiveRideModel copyWith({
    String? id,
    String? rideRequestId,
    String? driverId,
    String? driverName,
    String? passengerId,
    String? passengerName,
    String? passengerPhone,
    double? passengerRating,
    String? pickupAddress,
    double? pickupLat,
    double? pickupLng,
    String? dropAddress,
    double? dropLat,
    double? dropLng,
    String? vehicleType,
    double? distance,
    double? estimatedFare,
    double? actualFare,
    String? paymentMethod,
    String? paymentStatus,
    String? status,
    DateTime? acceptedAt,
    DateTime? arrivedAt,
    DateTime? startedAt,
    DateTime? completedAt,
    String? rideOtp,
    double? currentLat,
    double? currentLng,
    double? driverRating,
    String? driverReview,
    double? passengerRatingByDriver,
    String? passengerReviewByDriver,
  }) {
    return ActiveRideModel(
      id: id ?? this.id,
      rideRequestId: rideRequestId ?? this.rideRequestId,
      driverId: driverId ?? this.driverId,
      driverName: driverName ?? this.driverName,
      passengerId: passengerId ?? this.passengerId,
      passengerName: passengerName ?? this.passengerName,
      passengerPhone: passengerPhone ?? this.passengerPhone,
      passengerRating: passengerRating ?? this.passengerRating,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      pickupLat: pickupLat ?? this.pickupLat,
      pickupLng: pickupLng ?? this.pickupLng,
      dropAddress: dropAddress ?? this.dropAddress,
      dropLat: dropLat ?? this.dropLat,
      dropLng: dropLng ?? this.dropLng,
      vehicleType: vehicleType ?? this.vehicleType,
      distance: distance ?? this.distance,
      estimatedFare: estimatedFare ?? this.estimatedFare,
      actualFare: actualFare ?? this.actualFare,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      status: status ?? this.status,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      arrivedAt: arrivedAt ?? this.arrivedAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      rideOtp: rideOtp ?? this.rideOtp,
      currentLat: currentLat ?? this.currentLat,
      currentLng: currentLng ?? this.currentLng,
      driverRating: driverRating ?? this.driverRating,
      driverReview: driverReview ?? this.driverReview,
      passengerRatingByDriver: passengerRatingByDriver ?? this.passengerRatingByDriver,
      passengerReviewByDriver: passengerReviewByDriver ?? this.passengerReviewByDriver,
    );
  }

  // Helper method to check if ride is in progress
  bool get isInProgress {
    return status == 'ACCEPTED' || 
           status == 'ARRIVING' || 
           status == 'ARRIVED' || 
           status == 'STARTED';
  }

  // Helper method to check if ride is completed
  bool get isCompleted {
    return status == 'COMPLETED';
  }

  // Calculate ride duration
  Duration? get rideDuration {
    if (startedAt != null && completedAt != null) {
      return completedAt!.difference(startedAt!);
    }
    return null;
  }
}