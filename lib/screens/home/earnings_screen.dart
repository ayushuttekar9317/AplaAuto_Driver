// lib/screens/home/earnings_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../models/earnings_model.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Mock earnings data
  final EarningsModel _earnings = EarningsModel(
    id: 'EARN001',
    driverId: 'DRIVER001',
    totalEarnings: 12450.0,
    todayEarnings: 450.0,
    weekEarnings: 3200.0,
    monthEarnings: 8900.0,
    totalRides: 156,
    todayRides: 8,
    weekRides: 42,
    monthRides: 98,
    onlineHours: 245.5,
    todayOnlineHours: 6.5,
    lastUpdated: DateTime.now(),
  );

  // Mock transaction history
  final List<EarningTransactionModel> _transactions = [
    EarningTransactionModel(
      id: 'TXN001',
      driverId: 'DRIVER001',
      rideId: 'RIDE123',
      amount: 85.0,
      type: 'RIDE_FARE',
      paymentMethod: 'CASH',
      timestamp: DateTime.now().subtract(const Duration(hours: 1)),
      description: 'Andheri to BKC',
    ),
    EarningTransactionModel(
      id: 'TXN002',
      driverId: 'DRIVER001',
      rideId: 'RIDE122',
      amount: 120.0,
      type: 'RIDE_FARE',
      paymentMethod: 'ONLINE',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      description: 'Bandra to Powai',
    ),
    EarningTransactionModel(
      id: 'TXN003',
      driverId: 'DRIVER001',
      rideId: 'RIDE121',
      amount: 50.0,
      type: 'BONUS',
      paymentMethod: 'ONLINE',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      description: 'Peak hour bonus',
    ),
    EarningTransactionModel(
      id: 'TXN004',
      driverId: 'DRIVER001',
      rideId: 'RIDE120',
      amount: 95.0,
      type: 'RIDE_FARE',
      paymentMethod: 'CASH',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      description: 'Worli to Churchgate',
    ),
    EarningTransactionModel(
      id: 'TXN005',
      driverId: 'DRIVER001',
      rideId: 'RIDE119',
      amount: 100.0,
      type: 'RIDE_FARE',
      paymentMethod: 'ONLINE',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      description: 'Dadar to Thane',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Earnings',
          style: AppTextStyles.h3.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today, color: Colors.white),
            onPressed: () {
              // Open date range picker
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Today'),
            Tab(text: 'Week'),
            Tab(text: 'Month'),
            Tab(text: 'Total'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Earnings Summary Card
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.primary,
                  AppColors.primaryDark,
                ],
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildEarningsCard(
                    earnings: _earnings.todayEarnings,
                    rides: _earnings.todayRides,
                    hours: _earnings.todayOnlineHours,
                    avgPerRide: _earnings.todayAverageEarningPerRide,
                  ),
                  _buildEarningsCard(
                    earnings: _earnings.weekEarnings,
                    rides: _earnings.weekRides,
                    hours: 45.0,
                    avgPerRide: _earnings.weekEarnings / _earnings.weekRides,
                  ),
                  _buildEarningsCard(
                    earnings: _earnings.monthEarnings,
                    rides: _earnings.monthRides,
                    hours: 180.0,
                    avgPerRide: _earnings.monthEarnings / _earnings.monthRides,
                  ),
                  _buildEarningsCard(
                    earnings: _earnings.totalEarnings,
                    rides: _earnings.totalRides,
                    hours: _earnings.onlineHours,
                    avgPerRide: _earnings.averageEarningPerRide,
                  ),
                ],
              ),
            ),
          ),

          // Transaction History
          Expanded(
            child: Container(
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recent Transactions',
                          style: AppTextStyles.h3.copyWith(fontSize: 18),
                        ),
                        TextButton(
                          onPressed: () {
                            // View all transactions
                          },
                          child: Text(
                            'View All',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: _transactions.length,
                      itemBuilder: (context, index) {
                        return _buildTransactionTile(_transactions[index]);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarningsCard({
    required double earnings,
    required int rides,
    required double hours,
    required double avgPerRide,
  }) {
    return Column(
      children: [
        // Main Earnings Display
        Column(
          children: [
            Text(
              'Total Earnings',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '₹',
                  style: AppTextStyles.h2.copyWith(
                    color: AppColors.success,
                    fontSize: 28,
                  ),
                ),
                Text(
                  earnings.toStringAsFixed(0),
                  style: AppTextStyles.h1.copyWith(
                    color: AppColors.success,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 30),

        // Stats Grid
        Row(
          children: [
            Expanded(
              child: _buildStatBox(
                icon: Icons.local_taxi,
                label: 'Rides',
                value: rides.toString(),
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatBox(
                icon: Icons.access_time,
                label: 'Hours',
                value: hours.toStringAsFixed(1),
                color: AppColors.info,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatBox(
                icon: Icons.trending_up,
                label: 'Avg/Ride',
                value: '₹${avgPerRide.toStringAsFixed(0)}',
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatBox({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.h3.copyWith(
              color: color,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionTile(EarningTransactionModel transaction) {
    final timeAgo = _getTimeAgo(transaction.timestamp);
    final isBonus = transaction.type == 'BONUS';
    final isCash = transaction.paymentMethod == 'CASH';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: isBonus
                  ? AppColors.accent.withOpacity(0.1)
                  : AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isBonus ? Icons.star : Icons.currency_rupee,
              color: isBonus ? AppColors.accent : AppColors.success,
            ),
          ),
          const SizedBox(width: 16),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.description ?? 'Ride Fare',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      isCash ? Icons.money : Icons.credit_card,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      isCash ? 'Cash' : 'Online',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      timeAgo,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Amount
          Text(
            '+₹${transaction.amount.toStringAsFixed(0)}',
            style: AppTextStyles.h3.copyWith(
              color: AppColors.success,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime timestamp) {
    final difference = DateTime.now().difference(timestamp);
    
    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}