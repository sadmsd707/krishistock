# Krishistock

**Krishistock** (`com.krishistock.krishistock`) is a dual-mode Flutter mobile and web application (**Farmer Mode** + **Seller / Shopkeeper Mode**) built for **Shivshambhu Enterprises**. It connects farmers with nearby verified agricultural input dealers so farmers can compare live stock, product photos, and prices across seeds, fertilizers, pesticides, and herbicides, and reserve bags atomically before visiting the store.

> **Copyright © 2026 Shivshambhu Enterprises. All Rights Reserved.**  
> Proprietary software. See [`LICENSE`](LICENSE) for full ownership and licensing terms.

---

## Table of Contents

- [Key Features](#key-features)
  - [Design & Localization Rules](#design--localization-rules)
  - [Farmer App](#farmer-app)
  - [Seller (Shopkeeper) App](#seller-shopkeeper-app)
- [Architecture & Project Structure](#architecture--project-structure)
- [Firestore Data Model & Business Logic](#firestore-data-model--business-logic)
- [Getting Started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Option 1: Quick Run (Mock Data Mode)](#option-1-quick-run-mock-data-mode)
  - [Option 2: Live Firebase — Spark (Free) Plan](#option-2-live-firebase--spark-free-plan)
  - [Option 3: Full Production — Blaze Plan](#option-3-full-production--blaze-plan)
- [Android Production Signing & Builds](#android-production-signing--builds)
- [Testing & Verification](#testing--verification)
- [Copyright & License](#copyright--license)

---

## Key Features

### Design & Localization Rules
- **Strict Light-Only Theme**: Leaf green (`#2E7D32`), light green (`#E8F5E9`), warm amber (`#F59E0B`), soft off-white (`#FAFAF5`), charcoal text (`#2B2B2B`), and red (`#D32F2F`) reserved strictly for errors and out-of-stock indicators (zero blue or purple anywhere).
- **Trilingual Farmer-First UX**: Full localization in **English** (`en`), **Hindi** (`hi`), and **Marathi** (`mr`) backed by [`AppLocalizations`](lib/core/l10n/app_localizations.dart) and persisted via `SharedPreferences`.
- **Accessible Touch Targets**: Large `48dp+` touch targets (`AppConstants.minTouchTarget`) and simple terminology tailored for rural users.
- **Custom Branding**: Leaf-and-amber-stock emblem ([`KrishistockLogo`](lib/core/widgets/krishistock_logo.dart)) across splash/onboarding, top headers, Android launcher icons, and Web icons.

### Farmer App
1. **Login & Location**:
   - **Farmer Login / Create Account**: Username & password authentication backed by Firebase Auth, plus `"Don't have an account? Create new"` collecting Full Name, 10-digit Phone Number, Location/Village, Username, and Password, along with **Browse without login** (authentication enforced when reserving).
   - **Shopkeeper Login**: Dedicated shopkeeper portal credentials (`Shivshambhu`).
   - GPS auto-detection (`geolocator`) with manual village/location selector ([`LocationPickerSheet`](lib/presentation/farmer/widgets/location_picker_sheet.dart)).
2. **5-Tab Bottom Navigation**: `Seeds` | `Fertilizers` | `Pesticides` | `Herbicides` | `Nearby Shops`.
3. **Top App Bar** ([`FarmerTopBar`](lib/presentation/farmer/widgets/farmer_top_bar.dart)): Current location + change button, `"Search by need"` query bar (`Urea`, `Confidor`, etc.), and quick actions for **My Holds** and **Profile**.
4. **Amazon / Flipkart-Style Category Catalogs** ([`CategoryFeedTab`](lib/presentation/farmer/tabs/category_feed_tab.dart), [`CatalogProductCard`](lib/presentation/farmer/widgets/catalog_product_card.dart)): Circular story-style sub-categories (`Soybean`, `Cotton`, `Wheat`, `Onion`, `Vegetables`, `Other` in Seeds, plus `Other` across all categories) with `Nearest`, `Lowest Price`, and `In-Stock Only` filters, **List / 2-Column Grid** toggle, studio product images, ₹ price, live stock, green `Verified` shop badge, full **shop street address**, and amber **Reserve** button.
5. **Nearby Shops** ([`NearbyShopsTab`](lib/presentation/farmer/tabs/nearby_shops_tab.dart)): Interactive map overview and distance-sorted list of verified shops with open/closed timings.
6. **Product & Shops Comparison** ([`ProductShopsScreen`](lib/presentation/farmer/screens/product_shops_screen.dart)): Compare verified dealers stocking a product with `Nearest`, `Lowest Price`, and `In-Stock Only` filters, `License Verified` badge, live stock count, and `"Updated X min ago"` timestamp.
7. **Shop Detail & Atomic Stock Hold** ([`ShopDetailHoldScreen`](lib/presentation/farmer/screens/shop_detail_hold_screen.dart)): Shop owner, fertilizer license number, timings, **Google Maps Directions** link (`url_launcher`), quantity stepper capped at live available stock, and instant 4-digit booking code with a live 3-hour countdown (`HOLD_DURATION_MINUTES=180`).
8. **My Holds & Profile**: Active/completed/expired/cancelled hold tracking with cancel action ([`MyHoldsScreen`](lib/presentation/farmer/screens/my_holds_screen.dart)); and profile/language/mode switcher ([`FarmerProfileScreen`](lib/presentation/farmer/screens/farmer_profile_screen.dart)).

### Seller (Shopkeeper) App
1. **3-Tab Bottom Navigation**: `Stock` | `Reservations` | `Verification`.
2. **Legal Verification** ([`SellerVerificationScreen`](lib/presentation/seller/screens/seller_verification_screen.dart)): Submit Fertilizer/Seed License number + photo and Shop Act/GST number + photo (`image_picker`). Only shops approved with `verified: true` in Firestore appear to farmers.
3. **Stock Dashboard** ([`SellerStockDashboardScreen`](lib/presentation/seller/screens/seller_stock_dashboard_screen.dart)):
   - Products grouped across `Seeds`, `Fertilizers`, `Pesticides`, and `Herbicides` with quick `[-]` / `[+]` stock steppers and inline price editing.
   - Automatic `"Updated X min ago"` refresh on every change.
   - **Barcode Scanner** (`mobile_scanner`) to add incoming shipment boxes straight to stock.
   - **Add Product**, **Post Offer** media composer, and 1-tap **Load Starter Agro Catalog (40 Products)** for onboarding live Firestore shops with 10+ priced items per category.
4. **Reservations & Handover** ([`SellerReservationsScreen`](lib/presentation/seller/screens/seller_reservations_screen.dart)): Review incoming holds (customer name, quantity, 4-digit booking code, expiry countdown) and confirm **"Handed Over"** after code verification to permanently deduct bags from total stock.

---

## Architecture & Project Structure

Clean separation between **domain**, **data** (mock + live Firebase), and **presentation** (Riverpod state management):

```text
Krushi/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── config/
│   │   │   └── env_config.dart                  # Reads --dart-define-from-file=.env + dotenv fallback
│   │   ├── constants/
│   │   │   └── app_constants.dart               # Strict light palette, categories, sub-categories, 3h hold duration
│   │   ├── l10n/
│   │   │   ├── app_localizations.dart           # English, Hindi, Marathi translations
│   │   │   └── locale_provider.dart             # Persisted language Riverpod provider
│   │   ├── theme/
│   │   │   └── app_theme.dart                   # Light Material 3 theme (no blue/purple)
│   │   ├── utils/
│   │   │   ├── auth_validator.dart              # Username, password & shopkeeper credential rules
│   │   │   ├── code_generator.dart              # 4-digit booking code generator
│   │   │   ├── distance_utils.dart              # Haversine distance calculator (km)
│   │   │   ├── product_media_helper.dart        # Maps products/sub-categories to studio asset images
│   │   │   └── time_utils.dart                  # Relative timestamps & hold countdown formatting
│   │   └── widgets/
│   │       ├── agro_product_art.dart            # Studio product image & vector fallback cards
│   │       ├── krishistock_logo.dart            # Custom Krishistock brand mark
│   │       ├── quantity_stepper.dart            # Accessible [-] qty [+] control
│   │       ├── stock_status_chip.dart           # In-stock / out-of-stock pill
│   │       └── verified_badge.dart              # Green "Verified Dealer" & "License Verified" badges
│   ├── domain/
│   │   ├── entities/                            # AppUser, Shop, Product, InventoryItem, Reservation, ReelPost
│   │   └── repositories/
│   │       └── krishistock_repository.dart      # Repository contract
│   ├── data/
│   │   ├── feed_entry_builder.dart              # Shared category feed + live-stock card builder
│   │   ├── mock/
│   │   │   ├── mock_seed_data.dart              # Realistic starter agro shops, catalog & posts
│   │   │   └── mock_backend_store.dart          # Reactive in-memory store for offline/demo mode
│   │   └── firebase/
│   │       ├── firebase_config.dart             # Firebase initialization with safe mock fallback
│   │       ├── firebase_repositories.dart       # Core Firestore transaction & FCM helpers
│   │       ├── firestore_krishistock_repository.dart # Live Firestore sync, auth & Spark fallbacks
│   │       └── pnv_service.dart                 # Optional Android FPNV channel client
│   └── presentation/
│       ├── providers/
│       │   └── app_providers.dart               # Repository, session, location & clock providers
│       ├── onboarding/
│       │   ├── login_location_screen.dart       # Farmer & Shopkeeper login + GPS/manual village
│       │   └── widgets/
│       │       └── auth_forms.dart              # Shared Farmer login/register & Shopkeeper forms
│       ├── farmer/
│       │   ├── farmer_shell.dart                # 5-tab navigation shell
│       │   ├── tabs/                            # CategoryFeedTab, NearbyShopsTab
│       │   ├── widgets/                         # FarmerTopBar, CatalogProductCard, StorySubcategoryRow, LocationPickerSheet
│       │   └── screens/                         # ProductShops, ShopDetailHold, MyHolds, SearchResults, FarmerProfile
│       └── seller/
│           ├── seller_shell.dart                # 3-tab navigation shell
│           └── screens/                         # SellerStockDashboard, SellerReservations, SellerVerification
├── assets/
│   └── images/products/                         # Studio product imagery for Seeds, Fertilizers, Pesticides, Herbicides
├── android/
│   ├── app/
│   │   ├── build.gradle.kts                     # package com.krishistock.krishistock, compileSdk 36, minSdk 24, R8 + signing
│   │   └── src/main/kotlin/.../MainActivity.kt  # MethodChannel ("com.krishistock/pnv") for Android FPNV
│   └── key.properties.example                   # Template for release keystore properties
├── functions/
│   ├── index.js                                 # onReservationCreated, onReservationCompleted, expireStaleReservations, verifyPnvLogin
│   ├── package.json
│   └── .env.example                             # SMS (MSG91 / Twilio) & FPNV server env template
├── test/
│   └── widget_test.dart                         # Business logic + full Farmer/Seller UI flow + theme tests
├── .env.example                                 # Client env configuration template
├── .firebaserc.example                          # Firebase project alias template
├── firebase.json                                # Firestore, Storage & Functions config
├── firestore.rules                              # Security rules (verified shop gating & atomic hold lifecycle)
├── firestore.indexes.json                       # Composite indexes for live holds & expiry queries
├── storage.rules                                # Upload rules for verification docs & post media
└── LICENSE                                      # Proprietary license belonging to Shivshambhu Enterprises
```

---

## Firestore Data Model & Business Logic

| Collection | Key Fields | Notes |
| --- | --- | --- |
| `users/{userId}` | `username`, `name`, `phone`, `village`, `mode`, `fcmToken`, `updatedAt` | Readable/writable only by authenticated owner |
| `shops/{shopId}` | `ownerUid`, `ownerName`, `licenseNo`, `gstNo`, `verified`, `location` (`GeoPoint`), `timings`, `fcmToken` | Farmers see only `verified == true` shops; `Shivshambhu` can manage shop status |
| `products/{productId}` | `name`, `category` (`seed` \| `fertilizer` \| `pesticide` \| `herbicide`), `subCategory`, `packSize`, `unit`, `barcode` | Public catalog readable by all users |
| `inventory/{shopId}_{productId}` | `shopId`, `productId`, `stock`, `price`, `updatedAt` | Updated only by owning seller |
| `reservations/{reservationId}` | `farmerId`, `farmerName`, `shopId`, `productId`, `qty`, `code`, `status` (`active` \| `completed` \| `expired` \| `cancelled`), `validTill` | Created inside an atomic Firestore `runTransaction` |
| `posts/{postId}` | `shopId`, `type` (`offer` \| `new_arrival` \| `farming_tip`), `caption`, `mediaUrl`, `likes` | Shop offers, arrivals, and farming tips |

- **Live Stock Calculation**: `liveStock = totalStock - sum(active non-expired holds)`.
- **Concurrency Safety**: Reservations run inside atomic Firestore transactions (`runTransaction`), preventing double-booking of the last bags.
- **Distance Sorting**: Calculated client-side from the farmer's GPS coordinates (or selected village) to each shop's `GeoPoint`.

---

## Getting Started

### Prerequisites
- **Flutter SDK** (Dart `^3.7.2`)
- **Android Studio / Android SDK** (`compileSdk 36`, `NDK 27.0.12077973`, `minSdk 24`)
- **JDK 17** for Gradle `8.10.2` (if Android Studio bundles JDK 25+, point Flutter to JDK 17 once):
  ```powershell
  flutter config --jdk-dir "<path-to-jdk-17>"
  ```
- **Firebase CLI** (`npm install -g firebase-tools`) for deploying rules, indexes, and functions.

---

### Option 1: Quick Run (Mock Data Mode)

Run immediately without any backend keys using [`MockSeedData`](lib/data/mock/mock_seed_data.dart) and [`MockBackendStore`](lib/data/mock/mock_backend_store.dart):

```powershell
flutter pub get
flutter run
```

---

### Option 2: Live Firebase — Spark (Free) Plan

Works without a billing card using **Firebase Email/Password Auth** (backing Username & Password login cleanly) and **Cloud Firestore**:

1. **Prepare local config files** (kept gitignored):
   - Copy `.env.example` to `.env` and fill in `FIREBASE_*` values from Firebase Console (with `USE_LIVE_FIREBASE=true` and `ENABLE_FPNV=false`).
   - Copy `.firebaserc.example` to `.firebaserc` with your Firebase project ID.
   - Download `google-services.json` into `android/app/google-services.json`.
2. **Configure Firebase Console**:
   - Under **Authentication → Sign-in method**, enable **Email/Password** (used behind the scenes for Username & Password login on Spark).
   - Under **Project settings → Your Android app** (`com.krishistock.krishistock`), add your debug and release **SHA-1** and **SHA-256** fingerprints, then re-download `google-services.json`.
3. **Deploy Firestore security rules and composite indexes**:
   ```powershell
   firebase deploy --only firestore:rules,firestore:indexes
   ```
4. **Run with `.env` baked in**:
   ```powershell
   flutter pub get
   flutter run --dart-define-from-file=.env
   ```
5. **Initial Seller Onboarding**: Sign in via **I am a Shopkeeper** (`Shivshambhu`) and tap **Load Starter Agro Catalog (40 Products)** on the Seller Stock Dashboard.

> **Spark Plan Behavior**: Active holds past `validTill` are expired client-side (`expireStaleReservations`) within [`firestore.rules`](firestore.rules), and local document picks fall back gracefully when Firebase Storage is not enabled.

---

### Option 3: Full Production — Blaze Plan

Upgrading Firebase to the Blaze plan enables Cloud Functions, Firebase Storage media uploads, SMS alerts, scheduled cleanup, and Android carrier FPNV:

1. Enable **Firebase Storage** (`Get Started` in Firebase Console) and copy `functions/.env.example` to `functions/.env` (configure `SMS_PROVIDER=msg91` or `twilio` if SMS alerts are desired, keeping `FPNV_ALLOW_TEST_TOKENS=false` in production).
2. Install dependencies and deploy all backend resources:
   ```powershell
   npm install --prefix functions
   firebase deploy --only firestore:rules,firestore:indexes,storage,functions
   ```
3. In `.env`, set `ENABLE_FPNV=true`, set `FPNV_VERIFY_ENDPOINT` to your deployed `verifyPnvLogin` HTTPS URL, and leave `FPNV_TEST_TOKEN=` empty before release builds.

---

## Android Production Signing & Builds

1. Generate an upload keystore (`android/app/krishistock-release.jks`, gitignored) using `keytool`:
   ```powershell
   keytool -genkeypair -v -keystore android/app/krishistock-release.jks -alias krishistock -keyalg RSA -keysize 2048 -validity 10000
   ```
2. Copy `android/key.properties.example` to `android/key.properties` (gitignored) and enter your keystore credentials.
3. Register the release keystore's `SHA-1` and `SHA-256` fingerprints in Firebase Console and refresh `android/app/google-services.json`.
4. Build signed production artifacts:
   ```powershell
   # Production APK (direct install / testing)
   flutter build apk --release --dart-define-from-file=.env

   # Play Store App Bundle (.aab)
   flutter build appbundle --release --dart-define-from-file=.env

   # Production Web build
   flutter build web --release --dart-define-from-file=.env
   ```

> **Important**: Never commit `.env`, `.firebaserc`, `functions/.env`, `android/key.properties`, `android/app/*.jks`, or `android/app/google-services.json`. Keep an offline backup of your release `.jks` keystore and `key.properties`.

---

## Testing & Verification

Run static analysis and the unit & UI flow tests in [`test/widget_test.dart`](test/widget_test.dart):

```powershell
flutter analyze
flutter test
```

Covered tests verify:
- Live stock calculation (`totalStock - activeHolds`) and over-reservation rejection
- 4-digit booking code validation and permanent stock deduction on Seller handover
- Unverified shop filtering from Farmer discovery feeds
- Barcode scan inventory addition & `"Updated"` timestamp refresh
- Safe `EnvConfig` / `FirebaseConfig` fallback behavior with placeholder configs
- End-to-end Farmer & Seller mobile workflows across English and Marathi
- Strict light-theme `ColorScheme` enforcement (zero blue or purple tones)

---

## Copyright & License

**Copyright © 2026 Shivshambhu Enterprises. All Rights Reserved.**

All source code, UI/UX designs, brand marks, Krishistock logos, visual assets, documentation, and compiled binaries are the exclusive intellectual property of **Shivshambhu Enterprises**. Unauthorized copying, modification, redistribution, reverse-engineering, or commercial use is strictly prohibited without a written license agreement from **Shivshambhu Enterprises**. See [`LICENSE`](LICENSE) for complete terms.
