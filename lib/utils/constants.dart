// lib/utils/constants.dart

class AppConstants {
  // App Info
  static const String appName = 'Apla Auto Driver';
  static const String appVersion = '1.0.0';
  
  // API Keys (Replace with your actual keys)
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
  
  // Ride Status
  static const String rideRequested = 'REQUESTED';
  static const String rideAccepted = 'ACCEPTED';
  static const String rideStarted = 'STARTED';
  static const String rideCompleted = 'COMPLETED';
  static const String rideCancelled = 'CANCELLED';
  
  // Driver Status
  static const String driverOnline = 'ONLINE';
  static const String driverOffline = 'OFFLINE';
  static const String driverBusy = 'BUSY';
  
  // Document Types
  static const String licenseDoc = 'LICENSE';
  static const String rcDoc = 'RC';
  static const String insuranceDoc = 'INSURANCE';
  static const String aadharDoc = 'AADHAR';
  static const String panDoc = 'PAN';
  
  // Vehicle Types
  static const String vehicleAuto = 'AUTO';
  static const String vehicleBike = 'BIKE';
  static const String vehicleCar = 'CAR';
  
  // SharedPreferences Keys
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyDriverId = 'driver_id';
  static const String keyDriverPhone = 'driver_phone';
  static const String keyDriverName = 'driver_name';
  static const String keyIsVerified = 'is_verified';
  
  // Firebase Collections
  static const String driversCollection = 'drivers';
  static const String ridesCollection = 'rides';
  static const String earningsCollection = 'earnings';
  static const String documentsCollection = 'documents';
  
  // Ride Request Timer
  static const int rideRequestTimeout = 30; // seconds
  
  // Minimum Distance
  static const double minRideDistance = 1.0; // km
  static const double maxRideDistance = 50.0; // km
}