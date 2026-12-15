import '../constants/app_constants.dart';

/// Shared username, password, phone, and synthetic auth email helpers.
class AuthValidator {
  AuthValidator._();

  static final RegExp _usernameAllow = RegExp(r'^[a-z0-9._-]{3,30}$');

  static String normalizeUsername(String raw) {
    return raw.trim().toLowerCase();
  }

  static String? validateUsername(
    String raw, {
    bool disallowShopkeeper = false,
  }) {
    final clean = normalizeUsername(raw);
    if (clean.isEmpty) {
      return 'Please enter a username';
    }
    if (!_usernameAllow.hasMatch(clean)) {
      return 'Username must be 3-30 characters (letters, numbers, . _ -)';
    }
    if (disallowShopkeeper &&
        clean == AppConstants.shopkeeperUsername.toLowerCase()) {
      return 'This username is reserved for Shopkeeper';
    }
    return null;
  }

  static String? validatePassword(String raw) {
    if (raw.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String cleanPhoneDigits(String raw) {
    return raw.replaceAll(RegExp(r'[^0-9]'), '');
  }

  static String emailForUsername(String username) {
    final clean = normalizeUsername(username);
    return '$clean@krishistock.app';
  }

  static bool isValidShopkeeperCredentials({
    required String username,
    required String password,
  }) {
    return normalizeUsername(username) ==
            AppConstants.shopkeeperUsername.toLowerCase() &&
        password == AppConstants.shopkeeperPassword;
  }
}
