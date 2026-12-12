import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Initializes Firebase only when platform Firebase config is present
/// (e.g. google-services.json on Android or firebase_options.dart).
/// When unconfigured, Krishistock cleanly runs on the realistic MockBackendStore
/// so every Farmer and Seller screen works out of the box.
class FirebaseConfig {
  FirebaseConfig._();

  static bool isFirebaseInitialized = false;

  /// Flip to true once you generate `firebase_options.dart` via `flutterfire configure`
  /// and add `google-services.json` in `android/app/`.
  static const bool enableLiveFirebase = false;

  static Future<void> tryInitialize() async {
    if (!enableLiveFirebase) {
      isFirebaseInitialized = false;
      return;
    }
    try {
      await Firebase.initializeApp();
      isFirebaseInitialized = true;
    } catch (e) {
      debugPrint('Firebase not configured, running in mock data mode: $e');
      isFirebaseInitialized = false;
    }
  }
}
