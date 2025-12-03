// lib/services/ride_service.dart

import 'dart:math';
import '../models/ride_request_model.dart';
import '../models/active_ride_model.dart';
import 'firebase_service.dart';
import 'location_service.dart';

class RideService {
  // Singleton instance
  static final RideService _instance = RideService._internal();
  factory RideService() => _instance;
  RideService._internal();

  final FirebaseService _firebaseService = FirebaseService();
  final LocationService _locationService = LocationService();

  // ==================== FARE CALCULATION ====================

  /// Base fare rates per vehicle type
  static const Map<String, Map<String, double>> _fareRates = {
    'AUTO': {
      'baseFare': 25.0,
      'perKmRate': 12.0,
      'perMinRate': 1.5,
      'minimumFare': 30.0,
    },
    'BIKE': {
      'baseFare': 20.0,
      'perKmRate': 8.0,
      'perMinRate': 1.0,
      'minimumFare': 25.0,
    },
    'CAR': {
      'baseFare': 40.0,
      'perKmRate': 15.0,
      'perMinRate': 2.0,
      'minimumFare': 50.0,
    },
  };

  /// Calculate fare for a ride
  double calculateFare(
    String vehicleType,
    double distanceKm,
    int durationMinutes,
  ) {
    final rates = _fareRates[vehicleType] ?? _fareRates['AUTO']!;

    final baseFare = rates['baseFare']!;
    final distanceFare = distanceKm * rates['perKmRate']!;
    final timeFare = durationMinutes * rates['perMinRate']!;
    final minimumFare = rates['minimumFare']!;

    final totalFare = baseFare + distanceFare + timeFare;

    // Return minimum fare if calculated fare is less
    return totalFare < minimumFare ? minimumFare : totalFare;
  }

  /// Calculate fare with surge pricing
  double calculateFareWithSurge(
    String vehicleType,
    double distanceKm,
    int durationMinutes, {
    double surgeMultiplier = 1.0,
  }) {
    final baseFare = calculateFare(vehicleType, distanceKm, durationMinutes);
    return baseFare * surgeMultiplier;
  }

  /// Get surge multiplier based on demand (mock implementation)
  double getSurgeMultiplier() {
    // In production, this would be calculated based on:
    // - Number of available drivers
    // - Number of ride requests
    // - Time of day
    // - Location
    final random = Random();
    final surge = 1.0 + (random.nextDouble() * 0.5); // 1.0 to 1.5x
    return double.parse(surge.toStringAsFixed(2));
  }

  // ==================== RIDE MANAGEMENT ====================

  /// Accept a ride request
  Future<ActiveRideModel?> acceptRide(
    RideRequestModel rideRequest,
    String driverId,
    String driverName,
  ) async {
    try {
      // Generate OTP for ride verification
      final otp = _generateOTP();

      // Create active ride
      final activeRide = ActiveRideModel(
        id: 'RIDE_${DateTime.now().millisecondsSinceEpoch}',
        rideRequestId: rideRequest.id,
        driverId: driverId,
        driverName: driverName,
        passengerId: rideRequest.passengerId,
        passengerName: rideRequest.passengerName,
        passengerPhone: rideRequest.passengerPhone,
        passengerRating: rideRequest.passengerRating,
        pickupAddress: rideRequest.pickupAddress,
        pickupLat: rideRequest.pickupLat,
        pickupLng: rideRequest.pickupLng,
        dropAddress: rideRequest.dropAddress,
        dropLat: rideRequest.dropLat,
        dropLng: rideRequest.dropLng,
        vehicleType: rideRequest.vehicleType,
        distance: rideRequest.distance,
        estimatedFare: rideRequest.estimatedFare,
        paymentMethod: rideRequest.paymentMethod ?? 'CASH',
        status: 'ACCEPTED',
        acceptedAt: DateTime.now(),
        rideOtp: otp,
      );

      // Save to Firebase
      final success = await _firebaseService.createRide(activeRide);
      if (success) {
        return activeRide;
      }
      return null;
    } catch (e) {
      print('Error accepting ride: $e');
      return null;
    }
  }

  /// Update ride status
  Future<bool> updateRideStatus(
    String rideId,
    String status,
  ) async {
    try {
      return await _firebaseService.updateRideStatus(
        rideId,
        status,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      print('Error updating ride status: $e');
      return false;
    }
  }

  /// Mark driver arrived at pickup
  Future<bool> markArrived(String rideId) async {
    return await updateRideStatus(rideId, 'ARRIVED');
  }

  /// Start trip (after OTP verification)
  Future<bool> startTrip(String rideId, String enteredOtp, String actualOtp) async {
    if (enteredOtp != actualOtp) {
      return false;
    }
    return await updateRideStatus(rideId, 'STARTED');
  }

  /// Complete trip
  Future<bool> completeTrip(
    String rideId,
    double actualFare,
    String driverId, {
    double? passengerRating,
    String? passengerReview,
  }) async {
    try {
      // Update ride status
      final rideSuccess = await _firebaseService.completeRide(
        rideId,
        actualFare,
        passengerRating,
        passengerReview,
      );

      if (!rideSuccess) return false;

      // Update earnings
      final earningsSuccess = await _firebaseService.updateEarnings(
        driverId,
        actualFare,
      );

      return earningsSuccess;
    } catch (e) {
      print('Error completing trip: $e');
      return false;
    }
  }

  /// Cancel ride
  Future<bool> cancelRide(
    String rideId,
    String cancellationReason,
  ) async {
    try {
      // In production, you might want to:
      // 1. Add cancellation fee logic
      // 2. Update driver's cancellation rate
      // 3. Notify passenger
      
      return await _firebaseService.updateRideStatus(
        rideId,
        'CANCELLED',
      );
    } catch (e) {
      print('Error cancelling ride: $e');
      return false;
    }
  }

  // ==================== RIDE REQUESTS ====================

  /// Listen for new ride requests (in production, use Cloud Functions)
  Stream<List<RideRequestModel>> listenForRideRequests(
    String driverId,
    double driverLat,
    double driverLng,
    double radiusKm,
  ) {
    // In production, this would query for rides near the driver
    // For now, return empty stream
    return Stream.value([]);
  }

  /// Get active ride for driver
  Future<ActiveRideModel?> getActiveRide(String driverId) async {
    return await _firebaseService.getActiveRide(driverId);
  }

  /// Listen to active ride updates
  Stream<ActiveRideModel?> listenToActiveRide(String driverId) {
    return _firebaseService.listenToActiveRide(driverId);
  }

  // ==================== RIDE HISTORY ====================

  /// Get ride history
  Future<List<ActiveRideModel>> getRideHistory(
    String driverId, {
    int limit = 20,
  }) async {
    return await _firebaseService.getRideHistory(driverId, limit: limit);
  }

  /// Get today's rides count
  Future<int> getTodayRidesCount(String driverId) async {
    final rides = await _firebaseService.getRideHistory(driverId, limit: 100);
    
    final today = DateTime.now();
    final todayRides = rides.where((ride) {
      if (ride.completedAt == null) return false;
      return ride.completedAt!.year == today.year &&
          ride.completedAt!.month == today.month &&
          ride.completedAt!.day == today.day;
    }).toList();

    return todayRides.length;
  }

  // ==================== STATISTICS ====================

  /// Calculate ride statistics
  Future<Map<String, dynamic>> getRideStatistics(String driverId) async {
    final rides = await _firebaseService.getRideHistory(driverId, limit: 1000);

    int totalRides = rides.length;
    int completedRides = rides.where((r) => r.status == 'COMPLETED').length;
    int cancelledRides = rides.where((r) => r.status == 'CANCELLED').length;

    double totalDistance = 0;
    double totalEarnings = 0;
    int totalDuration = 0; // in minutes

    for (var ride in rides) {
      if (ride.status == 'COMPLETED') {
        totalDistance += ride.distance;
        totalEarnings += ride.actualFare ?? ride.estimatedFare;
        
        if (ride.startedAt != null && ride.completedAt != null) {
          totalDuration += ride.completedAt!.difference(ride.startedAt!).inMinutes;
        }
      }
    }

    return {
      'totalRides': totalRides,
      'completedRides': completedRides,
      'cancelledRides': cancelledRides,
      'completionRate': totalRides > 0 ? (completedRides / totalRides * 100) : 0,
      'totalDistance': totalDistance,
      'totalEarnings': totalEarnings,
      'averageRideDistance': completedRides > 0 ? totalDistance / completedRides : 0,
      'averageRideEarnings': completedRides > 0 ? totalEarnings / completedRides : 0,
      'averageRideDuration': completedRides > 0 ? totalDuration / completedRides : 0,
    };
  }

  // ==================== UTILITY METHODS ====================

  /// Generate 4-digit OTP
  String _generateOTP() {
    final random = Random();
    return (1000 + random.nextInt(9000)).toString();
  }

  /// Validate OTP
  bool validateOTP(String entered, String actual) {
    return entered == actual;
  }

  /// Calculate estimated duration
  int calculateEstimatedDuration(double distanceKm) {
    // Assuming average speed of 30 km/h
    const averageSpeed = 30.0;
    final hours = distanceKm / averageSpeed;
    return (hours * 60).round(); // Convert to minutes
  }

  /// Check if ride can be started
  bool canStartRide(ActiveRideModel ride) {
    return ride.status == 'ARRIVED';
  }

  /// Check if ride can be completed
  bool canCompleteRide(ActiveRideModel ride) {
    return ride.status == 'STARTED';
  }

  /// Get ride duration in minutes
  int? getRideDuration(ActiveRideModel ride) {
    if (ride.startedAt == null || ride.completedAt == null) {
      return null;
    }
    return ride.completedAt!.difference(ride.startedAt!).inMinutes;
  }

  /// Format ride duration
  String formatRideDuration(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    } else {
      final hours = minutes ~/ 60;
      final mins = minutes % 60;
      return '${hours}h ${mins}min';
    }
  }
}