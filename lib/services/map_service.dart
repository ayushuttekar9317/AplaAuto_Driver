// lib/services/map_service.dart

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import '../utils/constants.dart';
import '../utils/colors.dart';

class MapService {
  // Singleton instance
  static final MapService _instance = MapService._internal();
  factory MapService() => _instance;
  MapService._internal();

  final PolylinePoints _polylinePoints = PolylinePoints();

  // ==================== MARKERS ====================

  /// Create custom marker for driver
  Future<BitmapDescriptor> createDriverMarker() async {
    return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
  }

  /// Create custom marker for pickup location
  Future<BitmapDescriptor> createPickupMarker() async {
    return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
  }

  /// Create custom marker for drop location
  Future<BitmapDescriptor> createDropMarker() async {
    return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
  }

  /// Create marker set for ride
  Future<Set<Marker>> createRideMarkers({
    required LatLng driverLocation,
    required LatLng pickupLocation,
    required LatLng dropLocation,
    bool showDriver = true,
    bool showPickup = true,
    bool showDrop = true,
  }) async {
    final markers = <Marker>{};

    if (showDriver) {
      markers.add(
        Marker(
          markerId: const MarkerId('driver'),
          position: driverLocation,
          icon: await createDriverMarker(),
          infoWindow: const InfoWindow(title: 'Your Location'),
          anchor: const Offset(0.5, 0.5),
        ),
      );
    }

    if (showPickup) {
      markers.add(
        Marker(
          markerId: const MarkerId('pickup'),
          position: pickupLocation,
          icon: await createPickupMarker(),
          infoWindow: const InfoWindow(title: 'Pickup Location'),
        ),
      );
    }

    if (showDrop) {
      markers.add(
        Marker(
          markerId: const MarkerId('drop'),
          position: dropLocation,
          icon: await createDropMarker(),
          infoWindow: const InfoWindow(title: 'Drop Location'),
        ),
      );
    }

    return markers;
  }

  // ==================== POLYLINES ====================

  /// Get route polyline between two points
  Future<List<LatLng>?> getRoutePolyline(
    LatLng origin,
    LatLng destination,
  ) async {
    try {
      // Use Google Directions API
      final result = await _polylinePoints.getRouteBetweenCoordinates(
        AppConstants.googleMapsApiKey,
        PointLatLng(origin.latitude, origin.longitude),
        PointLatLng(destination.latitude, destination.longitude),
        travelMode: TravelMode.driving,
      );

      if (result.points.isNotEmpty) {
        return result.points
            .map((point) => LatLng(point.latitude, point.longitude))
            .toList();
      }
      return null;
    } catch (e) {
      print('Error getting route polyline: $e');
      return null;
    }
  }

  /// Create polyline from points
  Polyline createPolyline(
    String polylineId,
    List<LatLng> points, {
    Color color = AppColors.primary,
    int width = 5,
  }) {
    return Polyline(
      polylineId: PolylineId(polylineId),
      points: points,
      color: color,
      width: width,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
    );
  }

  /// Get polyline for ride route
  Future<Set<Polyline>> getRidePolylines(
    LatLng driverLocation,
    LatLng pickupLocation,
    LatLng dropLocation, {
    bool showDriverToPickup = true,
    bool showPickupToDrop = true,
  }) async {
    final polylines = <Polyline>{};

    try {
      // Driver to Pickup route
      if (showDriverToPickup) {
        final driverToPickupPoints = await getRoutePolyline(
          driverLocation,
          pickupLocation,
        );
        if (driverToPickupPoints != null) {
          polylines.add(createPolyline(
            'driver_to_pickup',
            driverToPickupPoints,
            color: AppColors.primary,
          ));
        }
      }

      // Pickup to Drop route
      if (showPickupToDrop) {
        final pickupToDropPoints = await getRoutePolyline(
          pickupLocation,
          dropLocation,
        );
        if (pickupToDropPoints != null) {
          polylines.add(createPolyline(
            'pickup_to_drop',
            pickupToDropPoints,
            color: AppColors.accent,
          ));
        }
      }

      return polylines;
    } catch (e) {
      print('Error creating ride polylines: $e');
      return polylines;
    }
  }

  // ==================== CAMERA POSITIONING ====================

  /// Get camera position to show all markers
  CameraPosition getCameraPositionForBounds(List<LatLng> points) {
    if (points.isEmpty) {
      return const CameraPosition(
        target: LatLng(19.0760, 72.8777), // Default Mumbai
        zoom: 12,
      );
    }

    if (points.length == 1) {
      return CameraPosition(
        target: points[0],
        zoom: 15,
      );
    }

    // Calculate bounds
    double minLat = points[0].latitude;
    double maxLat = points[0].latitude;
    double minLng = points[0].longitude;
    double maxLng = points[0].longitude;

    for (var point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    final centerLat = (minLat + maxLat) / 2;
    final centerLng = (minLng + maxLng) / 2;

    return CameraPosition(
      target: LatLng(centerLat, centerLng),
      zoom: _calculateZoomLevel(minLat, maxLat, minLng, maxLng),
    );
  }

  /// Calculate appropriate zoom level for bounds
  double _calculateZoomLevel(
    double minLat,
    double maxLat,
    double minLng,
    double maxLng,
  ) {
    final latDiff = maxLat - minLat;
    final lngDiff = maxLng - minLng;
    final maxDiff = latDiff > lngDiff ? latDiff : lngDiff;

    if (maxDiff > 0.5) return 10;
    if (maxDiff > 0.2) return 12;
    if (maxDiff > 0.1) return 13;
    if (maxDiff > 0.05) return 14;
    return 15;
  }

  /// Animate camera to position
  Future<void> animateCameraToPosition(
    GoogleMapController controller,
    CameraPosition position, {
    int durationMs = 1000,
  }) async {
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(position),
    );
  }

  /// Animate camera to bounds
  Future<void> animateCameraToBounds(
    GoogleMapController controller,
    LatLngBounds bounds, {
    double padding = 100,
  }) async {
    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, padding),
    );
  }

  /// Get bounds for multiple locations
  LatLngBounds getBoundsForLocations(List<LatLng> locations) {
    double minLat = locations[0].latitude;
    double maxLat = locations[0].latitude;
    double minLng = locations[0].longitude;
    double maxLng = locations[0].longitude;

    for (var location in locations) {
      if (location.latitude < minLat) minLat = location.latitude;
      if (location.latitude > maxLat) maxLat = location.latitude;
      if (location.longitude < minLng) minLng = location.longitude;
      if (location.longitude > maxLng) maxLng = location.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  // ==================== DIRECTIONS API ====================

  /// Get route details using Google Directions API
  Future<Map<String, dynamic>?> getRouteDetails(
    LatLng origin,
    LatLng destination,
  ) async {
    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json'
        '?origin=${origin.latitude},${origin.longitude}'
        '&destination=${destination.latitude},${destination.longitude}'
        '&mode=driving'
        '&key=${AppConstants.googleMapsApiKey}',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['status'] == 'OK' && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final leg = route['legs'][0];

          return {
            'distance': leg['distance']['value'] / 1000, // Convert to km
            'duration': leg['duration']['value'] / 60, // Convert to minutes
            'distanceText': leg['distance']['text'],
            'durationText': leg['duration']['text'],
            'startAddress': leg['start_address'],
            'endAddress': leg['end_address'],
          };
        }
      }
      return null;
    } catch (e) {
      print('Error getting route details: $e');
      return null;
    }
  }

  // ==================== MAP STYLES ====================

  /// Get custom map style (dark/light mode)
  Future<String?> getMapStyle({bool isDark = false}) async {
    // You can load custom map styles from assets
    // For now, return null to use default style
    return null;
  }

  /// Apply custom map style to controller
  Future<void> setMapStyle(
    GoogleMapController controller,
    String? style,
  ) async {
    if (style != null) {
      await controller.setMapStyle(style);
    }
  }

  // ==================== UTILITY METHODS ====================

  /// Convert bearing to rotation angle for marker
  double bearingToRotation(double bearing) {
    return bearing;
  }

  /// Check if location is valid
  bool isValidLocation(LatLng location) {
    return location.latitude >= -90 &&
        location.latitude <= 90 &&
        location.longitude >= -180 &&
        location.longitude <= 180;
  }

  /// Format coordinates for display
  String formatCoordinates(LatLng location) {
    return '${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}';
  }
}