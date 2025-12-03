// lib/screens/onboarding/verification_pending_screen.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';

class VerificationPendingScreen extends StatefulWidget {
  const VerificationPendingScreen({super.key});

  @override
  State<VerificationPendingScreen> createState() => _VerificationPendingScreenState();
}

class _VerificationPendingScreenState extends State<VerificationPendingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;
  String _driverName = '';

  @override
  void initState() {
    super.initState();
    _loadDriverName();
    _setupAnimations();
  }

  void _loadDriverName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _driverName = prefs.getString(AppConstants.keyDriverName) ?? 'Driver';
    });
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  // For testing purposes - simulate approval
  void _simulateApproval() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIsVerified, true);

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/home',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Top Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Apla Auto',
                    style: AppTextStyles.h3.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout, color: AppColors.error),
                    onPressed: _logout,
                  ),
                ],
              ),

              const Spacer(),

              // Animated Icon
              ScaleTransition(
                scale: _pulseAnimation,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.hourglass_empty,
                    size: 60,
                    color: AppColors.warning,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Title
              Text(
                'Verification Pending',
                style: AppTextStyles.h1.copyWith(fontSize: 28),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // Subtitle
              Text(
                'Hi $_driverName! Your documents are under review',
                style: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              // Status Cards
              _buildStatusCard(
                icon: Icons.upload_file,
                title: 'Documents Submitted',
                subtitle: 'All required documents received',
                status: 'COMPLETED',
              ),

              const SizedBox(height: 16),

              _buildStatusCard(
                icon: Icons.verified_user,
                title: 'Verification in Progress',
                subtitle: 'Our team is reviewing your documents',
                status: 'IN_PROGRESS',
              ),

              const SizedBox(height: 16),

              _buildStatusCard(
                icon: Icons.check_circle,
                title: 'Account Activation',
                subtitle: 'Will be activated once verified',
                status: 'PENDING',
              ),

              const SizedBox(height: 40),

              // Info Box
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.info.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.info.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.access_time,
                      size: 40,
                      color: AppColors.info,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Verification usually takes 24-48 hours',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.info,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You will receive a notification once your account is approved',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.info,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Support Button
              OutlinedButton.icon(
                onPressed: () {
                  // Contact support
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Support: +91 1800-XXX-XXXX'),
                      backgroundColor: AppColors.primary,
                    ),
                  );
                },
                icon: const Icon(Icons.headset_mic),
                label: Text(
                  'Contact Support',
                  style: AppTextStyles.button.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Test Button (Remove in production)
              if (const String.fromEnvironment('FLUTTER_ENV') != 'production')
                TextButton(
                  onPressed: _simulateApproval,
                  child: Text(
                    'Simulate Approval (Test Only)',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String status,
  }) {
    Color statusColor;
    Color bgColor;

    switch (status) {
      case 'COMPLETED':
        statusColor = AppColors.success;
        bgColor = AppColors.success.withOpacity(0.1);
        break;
      case 'IN_PROGRESS':
        statusColor = AppColors.warning;
        bgColor = AppColors.warning.withOpacity(0.1);
        break;
      case 'PENDING':
        statusColor = AppColors.textSecondary;
        bgColor = AppColors.background;
        break;
      default:
        statusColor = AppColors.textSecondary;
        bgColor = AppColors.background;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: status == 'IN_PROGRESS'
              ? AppColors.warning
              : AppColors.border,
          width: status == 'IN_PROGRESS' ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (status == 'COMPLETED')
            const Icon(
              Icons.check_circle,
              color: AppColors.success,
              size: 24,
            )
          else if (status == 'IN_PROGRESS')
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.warning),
              ),
            )
          else
            const Icon(
              Icons.radio_button_unchecked,
              color: AppColors.textSecondary,
              size: 24,
            ),
        ],
      ),
    );
  }
}