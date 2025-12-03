// lib/services/firebase_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/driver_model.dart';
import '../models/vehicle_model.dart';
import '../models/active_ride_model.dart';
import '../models/earnings_model.dart';
import '../models/document_model.dart';
import '../utils/constants.dart';

class FirebaseService {
  // Singleton instance
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  // Firestore instance
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collections
  CollectionReference get _driversCollection =>
      _firestore.collection(AppConstants.driversCollection);
  CollectionReference get _ridesCollection =>
      _firestore.collection(AppConstants.ridesCollection);
  CollectionReference get _earningsCollection =>
      _firestore.collection(AppConstants.earningsCollection);
  CollectionReference get _documentsCollection =>
      _firestore.collection(AppConstants.documentsCollection);

  // ==================== DRIVER METHODS ====================

  /// Create new driver profile
  Future<bool> createDriver(DriverModel driver) async {
    try {
      await _driversCollection.doc(driver.id).set(driver.toMap());
      return true;
    } catch (e) {
      print('Error creating driver: $e');
      return false;
    }
  }

  /// Get driver by ID
  Future<DriverModel?> getDriver(String driverId) async {
    try {
      final doc = await _driversCollection.doc(driverId).get();
      if (doc.exists) {
        return DriverModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting driver: $e');
      return null;
    }
  }

  /// Update driver profile
  Future<bool> updateDriver(String driverId, Map<String, dynamic> data) async {
    try {
      await _driversCollection.doc(driverId).update(data);
      return true;
    } catch (e) {
      print('Error updating driver: $e');
      return false;
    }
  }

  /// Update driver status (ONLINE/OFFLINE/BUSY)
  Future<bool> updateDriverStatus(String driverId, String status) async {
    try {
      await _driversCollection.doc(driverId).update({
        'status': status,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error updating driver status: $e');
      return false;
    }
  }

  /// Update driver location
  Future<bool> updateDriverLocation(
    String driverId,
    double lat,
    double lng,
  ) async {
    try {
      await _driversCollection.doc(driverId).update({
        'currentLocation': GeoPoint(lat, lng),
        'updatedAt': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error updating driver location: $e');
      return false;
    }
  }

  /// Listen to driver status changes
  Stream<DriverModel?> listenToDriver(String driverId) {
    return _driversCollection.doc(driverId).snapshots().map((snapshot) {
      if (snapshot.exists) {
        return DriverModel.fromMap(snapshot.data() as Map<String, dynamic>);
      }
      return null;
    });
  }

  // ==================== VEHICLE METHODS ====================

  /// Save vehicle information
  Future<bool> saveVehicle(VehicleModel vehicle) async {
    try {
      await _driversCollection
          .doc(vehicle.driverId)
          .collection('vehicles')
          .doc(vehicle.id)
          .set(vehicle.toMap());
      return true;
    } catch (e) {
      print('Error saving vehicle: $e');
      return false;
    }
  }

  /// Get vehicle by driver ID
  Future<VehicleModel?> getVehicle(String driverId) async {
    try {
      final snapshot = await _driversCollection
          .doc(driverId)
          .collection('vehicles')
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return VehicleModel.fromMap(snapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      print('Error getting vehicle: $e');
      return null;
    }
  }

  // ==================== RIDE METHODS ====================

  /// Create new ride
  Future<bool> createRide(ActiveRideModel ride) async {
    try {
      await _ridesCollection.doc(ride.id).set(ride.toMap());
      return true;
    } catch (e) {
      print('Error creating ride: $e');
      return false;
    }
  }

  /// Update ride status
  Future<bool> updateRideStatus(
    String rideId,
    String status, {
    DateTime? timestamp,
  }) async {
    try {
      final data = <String, dynamic>{
        'status': status,
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (timestamp != null) {
        if (status == 'ARRIVED') {
          data['arrivedAt'] = timestamp.toIso8601String();
        } else if (status == 'STARTED') {
          data['startedAt'] = timestamp.toIso8601String();
        } else if (status == 'COMPLETED') {
          data['completedAt'] = timestamp.toIso8601String();
        }
      }

      await _ridesCollection.doc(rideId).update(data);
      return true;
    } catch (e) {
      print('Error updating ride status: $e');
      return false;
    }
  }

  /// Get active ride for driver
  Future<ActiveRideModel?> getActiveRide(String driverId) async {
    try {
      final snapshot = await _ridesCollection
          .where('driverId', isEqualTo: driverId)
          .where('status', whereIn: ['ACCEPTED', 'ARRIVED', 'STARTED'])
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return ActiveRideModel.fromMap(
          snapshot.docs.first.data() as Map<String, dynamic>,
        );
      }
      return null;
    } catch (e) {
      print('Error getting active ride: $e');
      return null;
    }
  }

  /// Listen to active ride changes
  Stream<ActiveRideModel?> listenToActiveRide(String driverId) {
    return _ridesCollection
        .where('driverId', isEqualTo: driverId)
        .where('status', whereIn: ['ACCEPTED', 'ARRIVED', 'STARTED'])
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return ActiveRideModel.fromMap(
          snapshot.docs.first.data() as Map<String, dynamic>,
        );
      }
      return null;
    });
  }

  /// Get ride history
  Future<List<ActiveRideModel>> getRideHistory(
    String driverId, {
    int limit = 20,
  }) async {
    try {
      final snapshot = await _ridesCollection
          .where('driverId', isEqualTo: driverId)
          .orderBy('completedAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) =>
              ActiveRideModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting ride history: $e');
      return [];
    }
  }

  /// Complete ride
  Future<bool> completeRide(
    String rideId,
    double actualFare,
    double? driverRating,
    String? driverReview,
  ) async {
    try {
      await _ridesCollection.doc(rideId).update({
        'status': 'COMPLETED',
        'completedAt': DateTime.now().toIso8601String(),
        'actualFare': actualFare,
        'passengerRatingByDriver': driverRating,
        'passengerReviewByDriver': driverReview,
      });
      return true;
    } catch (e) {
      print('Error completing ride: $e');
      return false;
    }
  }

  // ==================== EARNINGS METHODS ====================

  /// Get driver earnings
  Future<EarningsModel?> getEarnings(String driverId) async {
    try {
      final doc = await _earningsCollection.doc(driverId).get();
      if (doc.exists) {
        return EarningsModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting earnings: $e');
      return null;
    }
  }

  /// Update earnings after ride completion
  Future<bool> updateEarnings(String driverId, double fareAmount) async {
    try {
      final doc = await _earningsCollection.doc(driverId).get();

      if (doc.exists) {
        final earnings =
            EarningsModel.fromMap(doc.data() as Map<String, dynamic>);

        await _earningsCollection.doc(driverId).update({
          'totalEarnings': earnings.totalEarnings + fareAmount,
          'todayEarnings': earnings.todayEarnings + fareAmount,
          'weekEarnings': earnings.weekEarnings + fareAmount,
          'monthEarnings': earnings.monthEarnings + fareAmount,
          'totalRides': earnings.totalRides + 1,
          'todayRides': earnings.todayRides + 1,
          'weekRides': earnings.weekRides + 1,
          'monthRides': earnings.monthRides + 1,
          'lastUpdated': DateTime.now().toIso8601String(),
        });
      } else {
        // Create new earnings document
        final newEarnings = EarningsModel(
          id: driverId,
          driverId: driverId,
          totalEarnings: fareAmount,
          todayEarnings: fareAmount,
          weekEarnings: fareAmount,
          monthEarnings: fareAmount,
          totalRides: 1,
          todayRides: 1,
          weekRides: 1,
          monthRides: 1,
          lastUpdated: DateTime.now(),
        );
        await _earningsCollection.doc(driverId).set(newEarnings.toMap());
      }

      return true;
    } catch (e) {
      print('Error updating earnings: $e');
      return false;
    }
  }

  /// Listen to earnings changes
  Stream<EarningsModel?> listenToEarnings(String driverId) {
    return _earningsCollection.doc(driverId).snapshots().map((snapshot) {
      if (snapshot.exists) {
        return EarningsModel.fromMap(snapshot.data() as Map<String, dynamic>);
      }
      return null;
    });
  }

  // ==================== DOCUMENT METHODS ====================

  /// Upload document to Firebase Storage
  Future<String?> uploadDocument(
    String driverId,
    String documentType,
    File file,
  ) async {
    try {
      final fileName = '${driverId}_${documentType}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage.ref().child('driver_documents/$driverId/$fileName');

      final uploadTask = await ref.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      print('Error uploading document: $e');
      return null;
    }
  }

  /// Save document metadata
  Future<bool> saveDocument(DocumentModel document) async {
    try {
      await _documentsCollection.doc(document.id).set(document.toMap());
      return true;
    } catch (e) {
      print('Error saving document: $e');
      return false;
    }
  }

  /// Get driver documents
  Future<List<DocumentModel>> getDocuments(String driverId) async {
    try {
      final snapshot = await _documentsCollection
          .where('driverId', isEqualTo: driverId)
          .get();

      return snapshot.docs
          .map((doc) =>
              DocumentModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting documents: $e');
      return [];
    }
  }

  // ==================== UTILITY METHODS ====================

  /// Check if driver exists by phone
  Future<String?> getDriverIdByPhone(String phone) async {
    try {
      final snapshot = await _driversCollection
          .where('phone', isEqualTo: phone)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.first.id;
      }
      return null;
    } catch (e) {
      print('Error getting driver by phone: $e');
      return null;
    }
  }

  /// Delete driver account
  Future<bool> deleteDriver(String driverId) async {
    try {
      await _driversCollection.doc(driverId).delete();
      return true;
    } catch (e) {
      print('Error deleting driver: $e');
      return false;
    }
  }
}