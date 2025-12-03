// lib/models/ride_request_model.dart

class RideRequestModel {
  final String id;
  final String passengerId;
  final String passengerName;
  final String passengerPhone;
  final double passengerRating;
  final String pickupAddress;
  final double pickupLat;
  final double pickupLng;
  final String dropAddress;
  final double dropLat;
  final double dropLng;
  final double distance; // in km
  final double estimatedFare;
  final String vehicleType;
  final DateTime requestTime;
  final String? paymentMethod;

  RideRequestModel({
    required this.id,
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
    required this.distance,
    required this.estimatedFare,
    required this.vehicleType,
    required this.requestTime,
    this.paymentMethod,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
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
      'distance': distance,
      'estimatedFare': estimatedFare,
      'vehicleType': vehicleType,
      'requestTime': requestTime.toIso8601String(),
      'paymentMethod': paymentMethod,
    };
  }

  factory RideRequestModel.fromMap(Map<String, dynamic> map) {
    return RideRequestModel(
      id: map['id'] ?? '',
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
      distance: (map['distance'] ?? 0.0).toDouble(),
      estimatedFare: (map['estimatedFare'] ?? 0.0).toDouble(),
      vehicleType: map['vehicleType'] ?? 'AUTO',
      requestTime: DateTime.parse(map['requestTime']),
      paymentMethod: map['paymentMethod'],
    );
  }
}