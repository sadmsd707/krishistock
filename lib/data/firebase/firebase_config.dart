// Copyright (c) 2026 Shivshambhu Enterprises. All Rights Reserved.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../core/config/env_config.dart';

/// Initializes Firebase when valid production configuration is supplied via
/// `.env` (`--dart-define-from-file=.env`) or native `google-services.json`.
/// Falls back cleanly to `MockBackendStore` when unconfigured.
class FirebaseConfig {
  FirebaseConfig._();

  static bool isFirebaseInitialized = false;

  static Future<void> tryInitialize() async {
    await EnvConfig.load();

    final compileLiveFlag =
        const String.fromEnvironment('USE_LIVE_FIREBASE').toLowerCase() ==
            'true';
    final shouldInit =
        (EnvConfig.useLiveFirebase && EnvConfig.hasValidFirebaseOptions) ||
            compileLiveFlag;

    if (!shouldInit) {
      isFirebaseInitialized = false;
      return;
    }

    try {
      if (EnvConfig.hasValidFirebaseOptions) {
        final apiKey = kIsWeb
            ? EnvConfig.firebaseWebApiKey
            : EnvConfig.firebaseAndroidApiKey;
        final appId = kIsWeb
            ? EnvConfig.firebaseWebAppId
            : EnvConfig.firebaseAndroidAppId;

        if (apiKey.isNotEmpty && appId.isNotEmpty) {
          await Firebase.initializeApp(
            options: FirebaseOptions(
              apiKey: apiKey,
              appId: appId,
              messagingSenderId: EnvConfig.firebaseMessagingSenderId,
              projectId: EnvConfig.firebaseProjectId,
              storageBucket: EnvConfig.firebaseStorageBucket.isEmpty
                  ? null
                  : EnvConfig.firebaseStorageBucket,
              authDomain: EnvConfig.firebaseAuthDomain.isEmpty
                  ? null
                  : EnvConfig.firebaseAuthDomain,
            ),
          );
          isFirebaseInitialized = true;
          return;
        }
      }

      // Falls back to native google-services.json if compileLiveFlag was set.
      await Firebase.initializeApp();
      isFirebaseInitialized = true;
    } catch (e) {
      debugPrint('Firebase initialization failed, using mock data mode: $e');
      isFirebaseInitialized = false;
    }
  }
}
