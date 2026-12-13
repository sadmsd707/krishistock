// Copyright (c) 2026 Shivshambhu Enterprises. All Rights Reserved.

import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Central environment configuration reader.
/// Priority order:
/// 1. Compile-time `--dart-define` / `--dart-define-from-file=.env`
/// 2. Runtime `flutter_dotenv` values loaded from `.env.example` / `.env`
class EnvConfig {
  EnvConfig._();

  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env.example');
    } catch (_) {
      // Safe fallback in unit tests or environments without bundled env asset.
    }
  }

  static String _get(String key, String compileTimeValue, {String fallback = ''}) {
    if (compileTimeValue.isNotEmpty) return compileTimeValue;
    try {
      final runtime = dotenv.maybeGet(key);
      if (runtime != null && runtime.isNotEmpty) return runtime;
    } catch (_) {}
    return fallback;
  }

  static String get appEnv => _get(
        'APP_ENV',
        const String.fromEnvironment('APP_ENV'),
        fallback: 'development',
      );

  static bool get useLiveFirebase {
    final val = _get(
      'USE_LIVE_FIREBASE',
      const String.fromEnvironment('USE_LIVE_FIREBASE'),
      fallback: 'false',
    ).toLowerCase();
    return val == 'true' || val == '1';
  }

  static String get firebaseProjectId => _get(
        'FIREBASE_PROJECT_ID',
        const String.fromEnvironment('FIREBASE_PROJECT_ID'),
      );

  static String get firebaseAndroidApiKey => _get(
        'FIREBASE_ANDROID_API_KEY',
        const String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
      );

  static String get firebaseAndroidAppId => _get(
        'FIREBASE_ANDROID_APP_ID',
        const String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
      );

  static String get firebaseWebApiKey => _get(
        'FIREBASE_WEB_API_KEY',
        const String.fromEnvironment('FIREBASE_WEB_API_KEY'),
      );

  static String get firebaseWebAppId => _get(
        'FIREBASE_WEB_APP_ID',
        const String.fromEnvironment('FIREBASE_WEB_APP_ID'),
      );

  static String get firebaseMessagingSenderId => _get(
        'FIREBASE_MESSAGING_SENDER_ID',
        const String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
      );

  static String get firebaseStorageBucket => _get(
        'FIREBASE_STORAGE_BUCKET',
        const String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
      );

  static String get firebaseAuthDomain => _get(
        'FIREBASE_AUTH_DOMAIN',
        const String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
      );

  static String get googleMapsApiKey => _get(
        'GOOGLE_MAPS_API_KEY',
        const String.fromEnvironment('GOOGLE_MAPS_API_KEY'),
      );

  static bool get enableFpnv {
    final val = _get(
      'ENABLE_FPNV',
      const String.fromEnvironment('ENABLE_FPNV'),
      fallback: 'true',
    ).toLowerCase();
    return val == 'true' || val == '1';
  }

  static String get fpnvTestToken => _get(
        'FPNV_TEST_TOKEN',
        const String.fromEnvironment('FPNV_TEST_TOKEN'),
      );

  static String get fpnvVerifyEndpoint => _get(
        'FPNV_VERIFY_ENDPOINT',
        const String.fromEnvironment('FPNV_VERIFY_ENDPOINT'),
      );

  static bool get hasValidFirebaseOptions {
    return firebaseProjectId.isNotEmpty &&
        !firebaseProjectId.startsWith('your-') &&
        firebaseMessagingSenderId.isNotEmpty &&
        !firebaseMessagingSenderId.startsWith('0000');
  }
}
