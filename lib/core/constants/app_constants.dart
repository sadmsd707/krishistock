import 'package:flutter/material.dart';

/// Strict Krishistock color palette.
/// Design rules: LIGHT THEME only, NO blue or purple anywhere,
/// red strictly reserved for errors and out-of-stock states.
class AppColors {
  AppColors._();

  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color darkGreen = Color(0xFF1B5E20);
  static const Color mediumGreen = Color(0xFF4CAF50);
  static const Color lightGreen = Color(0xFFE8F5E9);

  static const Color amber = Color(0xFFF59E0B);
  static const Color amberDark = Color(0xFFB45309);
  static const Color amberLight = Color(0xFFFEF3C7);
  static const Color amberSoft = Color(0xFFFFFBEB);

  static const Color scaffoldBg = Color(0xFFFAFAF5);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color warmCream = Color(0xFFF3F4EC);
  static const Color divider = Color(0xFFE5E6DC);

  static const Color charcoal = Color(0xFF2B2B2B);
  static const Color mutedText = Color(0xFF5F635B);
  static const Color subtleText = Color(0xFF7D8178);

  // Reserved strictly for errors and out-of-stock.
  static const Color errorRed = Color(0xFFD32F2F);
  static const Color errorBg = Color(0xFFFDECEC);

  static const Color warmShadow = Color(0x142B2B2B);
}

enum ProductCategory {
  seed('seed'),
  fertilizer('fertilizer'),
  pesticide('pesticide'),
  herbicide('herbicide');

  const ProductCategory(this.firestoreValue);
  final String firestoreValue;

  static ProductCategory fromString(String value) {
    return ProductCategory.values.firstWhere(
      (c) => c.firestoreValue == value || c.name == value,
      orElse: () => ProductCategory.fertilizer,
    );
  }
}

enum UserMode { farmer, seller }

enum ReservationStatus {
  active('active'),
  completed('completed'),
  expired('expired'),
  cancelled('cancelled');

  const ReservationStatus(this.firestoreValue);
  final String firestoreValue;

  static ReservationStatus fromString(String value) {
    return ReservationStatus.values.firstWhere(
      (s) => s.firestoreValue == value || s.name == value,
      orElse: () => ReservationStatus.active,
    );
  }
}

enum FeedPostType {
  offer('offer'),
  newArrival('new_arrival'),
  farmingTip('farming_tip');

  const FeedPostType(this.firestoreValue);
  final String firestoreValue;

  static FeedPostType fromString(String value) {
    return FeedPostType.values.firstWhere(
      (t) => t.firestoreValue == value || t.name == value,
      orElse: () => FeedPostType.offer,
    );
  }
}

class AppConstants {
  AppConstants._();

  static const String appName = 'Krishistock';
  static const Duration holdDuration = Duration(hours: 3);
  static const double minTouchTarget = 48.0;
  static const String shopkeeperUsername = 'Shivshambhu';
  static const String shopkeeperPassword = r'Shivshambhu@123';

  static const Map<ProductCategory, List<String>> subCategoriesByCategory = {
    ProductCategory.seed: [
      'all',
      'Soybean',
      'Cotton',
      'Wheat',
      'Onion',
      'Vegetables',
      'Other',
    ],
    ProductCategory.fertilizer: [
      'all',
      'Urea',
      'DAP',
      'NPK',
      'Organic',
      'Micronutrients',
      'Other',
    ],
    ProductCategory.pesticide: [
      'all',
      'Insecticides',
      'Fungicides',
      'Bio-Control',
      'Seed Treat',
      'Sucking Pest',
      'Other',
    ],
    ProductCategory.herbicide: [
      'all',
      'Pre-Emergent',
      'Post-Emergent',
      'Glyphosate',
      'Selective',
      'Broadleaf',
      'Other',
    ],
  };

  static const List<PresetLocation> presetLocations = [
    PresetLocation(
      name: 'Sinnar, Nashik',
      taluka: 'Sinnar',
      district: 'Nashik',
      latitude: 19.8453,
      longitude: 73.9977,
    ),
    PresetLocation(
      name: 'Niphad, Nashik',
      taluka: 'Niphad',
      district: 'Nashik',
      latitude: 20.0751,
      longitude: 74.1066,
    ),
    PresetLocation(
      name: 'Pimpalgaon Baswant',
      taluka: 'Niphad',
      district: 'Nashik',
      latitude: 20.1684,
      longitude: 73.9873,
    ),
    PresetLocation(
      name: 'Lasalgaon, Nashik',
      taluka: 'Niphad',
      district: 'Nashik',
      latitude: 20.1456,
      longitude: 74.2367,
    ),
    PresetLocation(
      name: 'Dindori, Nashik',
      taluka: 'Dindori',
      district: 'Nashik',
      latitude: 20.2033,
      longitude: 73.8382,
    ),
    PresetLocation(
      name: 'Baramati, Pune',
      taluka: 'Baramati',
      district: 'Pune',
      latitude: 18.1517,
      longitude: 74.5777,
    ),
  ];
}

class PresetLocation {
  const PresetLocation({
    required this.name,
    required this.taluka,
    required this.district,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final String taluka;
  final String district;
  final double latitude;
  final double longitude;
}
