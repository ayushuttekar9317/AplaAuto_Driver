// lib/models/vehicle_model.dart

class VehicleModel {
  final String id;
  final String driverId;
  final String vehicleType; // AUTO, BIKE, CAR
  final String vehicleNumber;
  final String vehicleBrand;
  final String vehicleModel;
  final String? vehicleColor;
  final String? rcNumber;
  final String? insuranceNumber;
  final DateTime? rcExpiryDate;
  final DateTime? insuranceExpiryDate;
  final bool isVerified;

  VehicleModel({
    required this.id,
    required this.driverId,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.vehicleBrand,
    required this.vehicleModel,
    this.vehicleColor,
    this.rcNumber,
    this.insuranceNumber,
    this.rcExpiryDate,
    this.insuranceExpiryDate,
    this.isVerified = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'driverId': driverId,
      'vehicleType': vehicleType,
      'vehicleNumber': vehicleNumber,
      'vehicleBrand': vehicleBrand,
      'vehicleModel': vehicleModel,
      'vehicleColor': vehicleColor,
      'rcNumber': rcNumber,
      'insuranceNumber': insuranceNumber,
      'rcExpiryDate': rcExpiryDate?.toIso8601String(),
      'insuranceExpiryDate': insuranceExpiryDate?.toIso8601String(),
      'isVerified': isVerified,
    };
  }

  factory VehicleModel.fromMap(Map<String, dynamic> map) {
    return VehicleModel(
      id: map['id'] ?? '',
      driverId: map['driverId'] ?? '',
      vehicleType: map['vehicleType'] ?? 'AUTO',
      vehicleNumber: map['vehicleNumber'] ?? '',
      vehicleBrand: map['vehicleBrand'] ?? '',
      vehicleModel: map['vehicleModel'] ?? '',
      vehicleColor: map['vehicleColor'],
      rcNumber: map['rcNumber'],
      insuranceNumber: map['insuranceNumber'],
      rcExpiryDate: map['rcExpiryDate'] != null ? DateTime.parse(map['rcExpiryDate']) : null,
      insuranceExpiryDate: map['insuranceExpiryDate'] != null ? DateTime.parse(map['insuranceExpiryDate']) : null,
      isVerified: map['isVerified'] ?? false,
    );
  }
}