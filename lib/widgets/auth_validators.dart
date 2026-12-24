/// Shared form validation helpers for AirVault authentication screens.
///
/// Centralizes email, name, Indian mobile, and password validation so all
/// authentication forms behave consistently without duplicated logic.
class AuthValidators {
  AuthValidators._();

  static final RegExp _namePattern = RegExp(r"^[a-zA-Z\s.\-']+$");
  static final RegExp _emailPattern = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp _indiaMobilePattern = RegExp(
    r'^(?:\+91|91|0)?[6-9]\d{9}$',
  );

  /// Validates customer full name for Registration.
  static String? validateFullName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Full name must be at least 2 characters.';
    }
    if (!_namePattern.hasMatch(trimmed)) {
      return 'Full name can only contain letters and spaces.';
    }
    return null;
  }

  /// Validates email address across Registration, Login, and Forgot Password.
  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your email address.';
    }
    if (trimmed.contains(' ') || trimmed.contains('..')) {
      return 'Please enter a valid email address.';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  /// Validates 10-digit Indian mobile numbers (with optional +91, 91, or 0).
  static String? validateIndianMobile(String? value) {
    final cleaned = (value ?? '').replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.isEmpty) {
      return 'Please enter your mobile number.';
    }
    if (!_indiaMobilePattern.hasMatch(cleaned)) {
      return 'Enter a valid mobile number.';
    }
    return null;
  }

  /// Validates password strength for Registration.
  static String? validateRegistrationPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Please enter a password.';
    }
    if (password.contains(' ')) {
      return 'Password cannot contain spaces.';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters long.';
    }
    final hasUppercase = RegExp(r'[A-Z]').hasMatch(password);
    final hasLowercase = RegExp(r'[a-z]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    if (!hasUppercase || !hasLowercase || !hasDigit) {
      return 'Include uppercase, lowercase, and at least 1 number.';
    }
    return null;
  }

  /// Validates password presence for Login.
  static String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }
    return null;
  }

  /// Validates that Confirm Password is non-empty and matches [password].
  static String? validateConfirmPassword(String? value, String password) {
    final confirmPassword = value ?? '';
    if (confirmPassword.isEmpty) {
      return 'Please confirm your password.';
    }
    if (confirmPassword != password) {
      return 'Passwords do not match.';
    }
    return null;
  }
}
