// lib/screens/ride/navigate_to_pickup_screen.dart

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../models/ride_request_model.dart';
import '../../models/active_ride_model.dart';

class NavigateToPickupScreen extends StatefulWidget {
  final RideRequestModel rideRequest;

  const NavigateToPickupScreen({
    super.key,
    required this.rideRequest,
  });

  @override
  State<NavigateToPickupScreen> createState() => _NavigateToPickupScreenState();
}

class _NavigateToPickupScreenState extends State<NavigateToPickupScreen> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  
  // Mock driver location (should be real-time in production)
  final LatLng _driverLocation = const LatLng(19.0760, 72.8777);
  
  String _estimatedTime = '12 mins';
  double _distance = 3.5; // km
  Timer? _locationUpdateTimer;

  @override
  void initState() {
    super.initState();
    _setupMap();
    _startLocationUpdates();
  }

  void _setupMap() {
    final pickupLocation = LatLng(
      widget.rideRequest.pickupLat,
      widget.rideRequest.pickupLng,
    );

    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('driver'),
          position: _driverLocation,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: const InfoWindow(title: 'Your Location'),
        ),
        Marker(
          markerId: const MarkerId('pickup'),
          position: pickupLocation,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: 'Pickup Location',
            snippet: widget.rideRequest.passengerName,
          ),
        ),
      };

      // Mock route line
      _polylines = {
        Polyline(
          polylineId: const PolylineId('route'),
          points: [_driverLocation, pickupLocation],
          color: AppColors.primary,
          width: 4,
        ),
      };
    });
  }

  void _startLocationUpdates() {
    // Simulate location updates every 5 seconds
    _locationUpdateTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      // In production, get real location from GPS
      setState(() {
        _distance -= 0.2;
        if (_distance < 0.1) {
          _distance = 0.1;
          timer.cancel();
        }
        _estimatedTime = _calculateETA(_distance);
      });
    });
  }

  String _calculateETA(double distance) {
    int minutes = (distance * 3).round(); // Rough calculation
    if (minutes < 1) return '< 1 min';
    return '$minutes mins';
  }

  Future<void> _callPassenger() async {
    final Uri phoneUri = Uri(
      scheme: 'tel',
      path: widget.rideRequest.passengerPhone,
    );
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not make call')),
      );
    }
  }

  Future<void> _openMapsNavigation() async {
    final lat = widget.rideRequest.pickupLat;
    final lng = widget.rideRequest.pickupLng;
    
    // Try Google Maps first
    final googleMapsUri = Uri.parse('google.navigation:q=$lat,$lng&mode=d');
    if (await canLaunchUrl(googleMapsUri)) {
      await launchUrl(googleMapsUri);
      return;
    }

    // Fallback to web maps
    final webMapsUri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
    if (await canLaunchUrl(webMapsUri)) {
      await launchUrl(webMapsUri, mode: LaunchMode.externalApplication);
    }
  }

  void _arrivedAtPickup() {
    _locationUpdateTimer?.cancel();
    
    // Create active ride
    final activeRide = ActiveRideModel(
      id: 'ACTIVE_${DateTime.now().millisecondsSinceEpoch}',
      rideRequestId: widget.rideRequest.id,
      driverId: 'DRIVER001',
      driverName: 'Driver Name',
      passengerId: widget.rideRequest.passengerId,
      passengerName: widget.rideRequest.passengerName,
      passengerPhone: widget.rideRequest.passengerPhone,
      passengerRating: widget.rideRequest.passengerRating,
      pickupAddress: widget.rideRequest.pickupAddress,
      pickupLat: widget.rideRequest.pickupLat,
      pickupLng: widget.rideRequest.pickupLng,
      dropAddress: widget.rideRequest.dropAddress,
      dropLat: widget.rideRequest.dropLat,
      dropLng: widget.rideRequest.dropLng,
      vehicleType: widget.rideRequest.vehicleType,
      distance: widget.rideRequest.distance,
      estimatedFare: widget.rideRequest.estimatedFare,
      paymentMethod: widget.rideRequest.paymentMethod ?? 'CASH',
      status: 'ARRIVED',
      acceptedAt: DateTime.now().subtract(const Duration(minutes: 10)),
      arrivedAt: DateTime.now(),
      rideOtp: '1234',
    );

    Navigator.pushReplacementNamed(
      context,
      '/waiting-at-pickup',
      arguments: activeRide,
    );
  }

  void _cancelRide() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Cancel Ride?', style: AppTextStyles.h3),
        content: Text(
          'Are you sure you want to cancel this ride? This may affect your ratings.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () {
              _locationUpdateTimer?.cancel();
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Back to home
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ride cancelled'),
                  backgroundColor: AppColors.error,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _locationUpdateTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Google Map
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _driverLocation,
              zoom: 14,
            ),
            onMapCreated: (controller) => _mapController = controller,
            markers: _markers,
            polylines: _polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // Top Card - Passenger Info
          SafeArea(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 32,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.rideRequest.passengerName,
                              style: AppTextStyles.h3.copyWith(fontSize: 18),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.star, color: AppColors.accent, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  widget.rideRequest.passengerRating.toStringAsFixed(1),
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _callPassenger,
                        icon: const Icon(Icons.phone, color: AppColors.success),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.success.withOpacity(0.1),
                          padding: const EdgeInsets.all(12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Pickup Location
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.rideRequest.pickupAddress,
                          style: AppTextStyles.bodyMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Bottom Card - ETA & Actions
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ETA Banner
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDark],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              const Icon(Icons.access_time, color: Colors.white),
                              const SizedBox(height: 8),
                              Text(
                                _estimatedTime,
                                style: AppTextStyles.h2.copyWith(
                                  color: Colors.white,
                                  fontSize: 24,
                                ),
                              ),
                              Text(
                                'ETA',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            width: 1,
                            height: 50,
                            color: Colors.white30,
                          ),
                          Column(
                            children: [
                              const Icon(Icons.route, color: Colors.white),
                              const SizedBox(height: 8),
                              Text(
                                '${_distance.toStringAsFixed(1)} km',
                                style: AppTextStyles.h2.copyWith(
                                  color: Colors.white,
                                  fontSize: 24,
                                ),
                              ),
                              Text(
                                'Away',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Action Buttons
                    Row(
                      children: [
                        // Navigate Button
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _openMapsNavigation,
                            icon: const Icon(Icons.navigation),
                            label: const Text('Navigate'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary, width: 2),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Arrived Button
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: _arrivedAtPickup,
                            icon: const Icon(Icons.check_circle),
                            label: const Text('I\'ve Arrived'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Cancel Button
                    TextButton.icon(
                      onPressed: _cancelRide,
                      icon: const Icon(Icons.cancel, size: 20),
                      label: const Text('Cancel Ride'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}