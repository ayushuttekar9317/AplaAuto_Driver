// lib/models/earnings_model.dart

class EarningsModel {
  final String id;
  final String driverId;
  final double totalEarnings;
  final double todayEarnings;
  final double weekEarnings;
  final double monthEarnings;
  final int totalRides;
  final int todayRides;
  final int weekRides;
  final int monthRides;
  final double onlineHours; // Total hours online
  final double todayOnlineHours;
  final DateTime lastUpdated;

  EarningsModel({
    required this.id,
    required this.driverId,
    this.totalEarnings = 0.0,
    this.todayEarnings = 0.0,
    this.weekEarnings = 0.0,
    this.monthEarnings = 0.0,
    this.totalRides = 0,
    this.todayRides = 0,
    this.weekRides = 0,
    this.monthRides = 0,
    this.onlineHours = 0.0,
    this.todayOnlineHours = 0.0,
    required this.lastUpdated,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'driverId': driverId,
      'totalEarnings': totalEarnings,
      'todayEarnings': todayEarnings,
      'weekEarnings': weekEarnings,
      'monthEarnings': monthEarnings,
      'totalRides': totalRides,
      'todayRides': todayRides,
      'weekRides': weekRides,
      'monthRides': monthRides,
      'onlineHours': onlineHours,
      'todayOnlineHours': todayOnlineHours,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  // Create from Firestore Map
  factory EarningsModel.fromMap(Map<String, dynamic> map) {
    return EarningsModel(
      id: map['id'] ?? '',
      driverId: map['driverId'] ?? '',
      totalEarnings: (map['totalEarnings'] ?? 0.0).toDouble(),
      todayEarnings: (map['todayEarnings'] ?? 0.0).toDouble(),
      weekEarnings: (map['weekEarnings'] ?? 0.0).toDouble(),
      monthEarnings: (map['monthEarnings'] ?? 0.0).toDouble(),
      totalRides: map['totalRides'] ?? 0,
      todayRides: map['todayRides'] ?? 0,
      weekRides: map['weekRides'] ?? 0,
      monthRides: map['monthRides'] ?? 0,
      onlineHours: (map['onlineHours'] ?? 0.0).toDouble(),
      todayOnlineHours: (map['todayOnlineHours'] ?? 0.0).toDouble(),
      lastUpdated: map['lastUpdated'] != null 
          ? DateTime.parse(map['lastUpdated']) 
          : DateTime.now(),
    );
  }

  // CopyWith method
  EarningsModel copyWith({
    String? id,
    String? driverId,
    double? totalEarnings,
    double? todayEarnings,
    double? weekEarnings,
    double? monthEarnings,
    int? totalRides,
    int? todayRides,
    int? weekRides,
    int? monthRides,
    double? onlineHours,
    double? todayOnlineHours,
    DateTime? lastUpdated,
  }) {
    return EarningsModel(
      id: id ?? this.id,
      driverId: driverId ?? this.driverId,
      totalEarnings: totalEarnings ?? this.totalEarnings,
      todayEarnings: todayEarnings ?? this.todayEarnings,
      weekEarnings: weekEarnings ?? this.weekEarnings,
      monthEarnings: monthEarnings ?? this.monthEarnings,
      totalRides: totalRides ?? this.totalRides,
      todayRides: todayRides ?? this.todayRides,
      weekRides: weekRides ?? this.weekRides,
      monthRides: monthRides ?? this.monthRides,
      onlineHours: onlineHours ?? this.onlineHours,
      todayOnlineHours: todayOnlineHours ?? this.todayOnlineHours,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  // Calculate average earning per ride
  double get averageEarningPerRide {
    if (totalRides == 0) return 0.0;
    return totalEarnings / totalRides;
  }

  // Calculate average earning per hour
  double get averageEarningPerHour {
    if (onlineHours == 0) return 0.0;
    return totalEarnings / onlineHours;
  }

  // Today's average
  double get todayAverageEarningPerRide {
    if (todayRides == 0) return 0.0;
    return todayEarnings / todayRides;
  }
}

// Individual Transaction Model for detailed earnings breakdown
class EarningTransactionModel {
  final String id;
  final String driverId;
  final String rideId;
  final double amount;
  final String type; // RIDE_FARE, BONUS, TIP, CANCELLATION_FEE
  final String paymentMethod; // CASH, ONLINE
  final DateTime timestamp;
  final String? description;

  EarningTransactionModel({
    required this.id,
    required this.driverId,
    required this.rideId,
    required this.amount,
    required this.type,
    this.paymentMethod = 'CASH',
    required this.timestamp,
    this.description,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'driverId': driverId,
      'rideId': rideId,
      'amount': amount,
      'type': type,
      'paymentMethod': paymentMethod,
      'timestamp': timestamp.toIso8601String(),
      'description': description,
    };
  }

  factory EarningTransactionModel.fromMap(Map<String, dynamic> map) {
    return EarningTransactionModel(
      id: map['id'] ?? '',
      driverId: map['driverId'] ?? '',
      rideId: map['rideId'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      type: map['type'] ?? 'RIDE_FARE',
      paymentMethod: map['paymentMethod'] ?? 'CASH',
      timestamp: DateTime.parse(map['timestamp']),
      description: map['description'],
    );
  }
}