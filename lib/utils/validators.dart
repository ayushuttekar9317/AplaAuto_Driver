// lib/utils/validators.dart

class Validators {
  /// Validate if a field is empty
  static String? validateEmpty(String? value, {String fieldName = "Field"}) {
    if (value == null || value.trim().isEmpty) {
      return "$fieldName cannot be empty";
    }
    return null;
  }

  /// Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Email cannot be empty";
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return "Enter a valid email address";
    }

    return null;
  }

  /// Phone number validation (10-digit)
  static String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Phone number cannot be empty";
    }

    final phoneRegex = RegExp(r'^[0-9]{10}$');
    if (!phoneRegex.hasMatch(value.trim())) {
      return "Enter a valid 10-digit phone number";
    }

    return null;
  }

  /// OTP validation (6 digits)
  static String? validateOTP(String? value) {
    if (value == null || value.isEmpty) {
      return "OTP cannot be empty";
    }

    if (value.length != 6) {
      return "OTP must be 6 digits";
    }

    return null;
  }

  /// Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Password cannot be empty";
    }

    if (value.length < 6) {
      return "Password must be at least 6 characters long";
    }

    return null;
  }
}
