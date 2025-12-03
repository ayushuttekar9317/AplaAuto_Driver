// lib/services/auth_service.dart

import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';
import 'firebase_service.dart';

class AuthService {
  // Singleton instance
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseService _firebaseService = FirebaseService();

  // Current user
  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  // Auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ==================== PHONE AUTHENTICATION ====================

  String? _verificationId;
  int? _resendToken;

  /// Send OTP to phone number
  Future<bool> sendOTP(
    String phoneNumber, {
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
    Function(PhoneAuthCredential credential)? onAutoVerify,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification (Android only)
          if (onAutoVerify != null) {
            onAutoVerify(credential);
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(e.message ?? 'Verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _resendToken = resendToken;
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        forceResendingToken: _resendToken,
      );
      return true;
    } catch (e) {
      onError(e.toString());
      return false;
    }
  }

  /// Verify OTP and sign in
  Future<User?> verifyOTP(String otp) async {
    try {
      if (_verificationId == null) {
        throw Exception('Verification ID is null');
      }

      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      
      // Save login state
      await _saveLoginState(userCredential.user);
      
      return userCredential.user;
    } catch (e) {
      print('Error verifying OTP: $e');
      return null;
    }
  }

  /// Verify OTP with custom verification ID
  Future<User?> verifyOTPWithId(String verificationId, String otp) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      
      // Save login state
      await _saveLoginState(userCredential.user);
      
      return userCredential.user;
    } catch (e) {
      print('Error verifying OTP: $e');
      return null;
    }
  }

  // ==================== SESSION MANAGEMENT ====================

  /// Save login state to SharedPreferences
  Future<void> _saveLoginState(User? user) async {
    if (user == null) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIsLoggedIn, true);
    await prefs.setString(AppConstants.keyDriverId, user.uid);
    await prefs.setString(
      AppConstants.keyDriverPhone,
      user.phoneNumber ?? '',
    );
  }

  /// Check if user is registered (has profile in Firestore)
  Future<bool> isUserRegistered(String userId) async {
    final driver = await _firebaseService.getDriver(userId);
    return driver != null;
  }

  /// Get current driver ID from SharedPreferences
  Future<String?> getCurrentDriverId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyDriverId);
  }

  /// Get current driver phone from SharedPreferences
  Future<String?> getCurrentDriverPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.keyDriverPhone);
  }

  /// Check if driver is verified
  Future<bool> isDriverVerified() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppConstants.keyIsVerified) ?? false;
  }

  /// Set driver verified status
  Future<void> setDriverVerified(bool isVerified) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIsVerified, isVerified);
  }

  // ==================== LOGOUT ====================

  /// Sign out user
  Future<bool> signOut() async {
    try {
      // Update driver status to OFFLINE
      final driverId = await getCurrentDriverId();
      if (driverId != null) {
        await _firebaseService.updateDriverStatus(driverId, 'OFFLINE');
      }

      // Sign out from Firebase
      await _auth.signOut();

      // Clear SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      return true;
    } catch (e) {
      print('Error signing out: $e');
      return false;
    }
  }

  // ==================== ACCOUNT MANAGEMENT ====================

  /// Delete user account
  Future<bool> deleteAccount() async {
    try {
      final user = currentUser;
      if (user == null) return false;

      // Delete driver data from Firestore
      await _firebaseService.deleteDriver(user.uid);

      // Delete Firebase Auth account
      await user.delete();

      // Clear local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      return true;
    } catch (e) {
      print('Error deleting account: $e');
      return false;
    }
  }

  /// Re-authenticate user (required for sensitive operations)
  Future<bool> reauthenticate(String phoneNumber, String otp) async {
    try {
      if (_verificationId == null) return false;

      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      await currentUser?.reauthenticateWithCredential(credential);
      return true;
    } catch (e) {
      print('Error re-authenticating: $e');
      return false;
    }
  }

  // ==================== TOKEN MANAGEMENT ====================

  /// Get Firebase ID token
  Future<String?> getIdToken() async {
    try {
      return await currentUser?.getIdToken();
    } catch (e) {
      print('Error getting ID token: $e');
      return null;
    }
  }

  /// Refresh ID token
  Future<String?> refreshIdToken() async {
    try {
      return await currentUser?.getIdToken(true);
    } catch (e) {
      print('Error refreshing ID token: $e');
      return null;
    }
  }

  // ==================== UTILITY METHODS ====================

  /// Check if phone number is valid
  bool isValidPhoneNumber(String phoneNumber) {
    // Basic validation - should start with + and have 10-15 digits
    final regex = RegExp(r'^\+[1-9]\d{9,14}$');
    return regex.hasMatch(phoneNumber);
  }

  /// Format phone number
  String formatPhoneNumber(String countryCode, String phoneNumber) {
    // Remove any spaces or special characters
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d]'), '');
    return '$countryCode$cleanNumber';
  }

  /// Get user display name
  String? get displayName => currentUser?.phoneNumber;

  /// Check if current session is valid
  Future<bool> isSessionValid() async {
    try {
      if (currentUser == null) return false;
      
      // Try to refresh token to verify session
      final token = await refreshIdToken();
      return token != null;
    } catch (e) {
      print('Session validation error: $e');
      return false;
    }
  }
}