# Krishistock

**Krishistock** is a dual-mode Flutter mobile application (**Farmer App** + **Seller / Shopkeeper App**) in a single clean-architecture codebase. Farmers can discover nearby verified agro dealers, view live stock & prices, watch crop/product reels, and reserve (hold) products for 3 hours before visiting.

---

## Features Implemented

### Design & Localization
- **Light Theme Only** with strict leaf-green (`#2E7D32`), light-green (`#E8F5E9`), warm-amber (`#F59E0B`), off-white (`#FAFAF5`), charcoal (`#2B2B2B`), and red strictly for errors / out-of-stock (no blue or purple anywhere).
- **3 Languages**: English (`en`), Hindi (`hi`), Marathi (`mr`) via `AppLocalizations` and persisted via `SharedPreferences`.
- **Large touch targets** (`48dp+`) and simple farmer-friendly wording.

### Farmer Mode
1. **Login & Location**: 10-digit mobile number + auto-verify OTP simulation, **Browse without login** option, GPS auto-detection (`geolocator`) + manual village selector.
2. **5-Tab Bottom Navigation**: `Seeds | Fertilizers | Pesticides | Herbicides | Nearby Shops`.
3. **Top App Bar**: Location + Change trigger, `"Search by need"` bar, and quick icons for **Reels**, **My Holds**, and **Profile**.
4. **Instagram-Style Category Feeds**: Story-style circular sub-categories (e.g., Fertilizers: `Urea, DAP, NPK, Organic, Micronutrients`) + vertical cards with shop name, green `Verified Dealer` badge, price, distance, live stock, and amber `Reserve` CTA.
5. **Product & Shops List**: Sorted by nearest distance with `Nearest`, `Lowest Price`, and `In-Stock Only` filters; displays `License Verified` badge, distance, live stock, price, and `"Updated X min ago"`.
6. **Shop Detail & Hold Stock**: Owner name, fertilizer license number, timings, **Google Maps Directions** button, `[-]` / `[+]` stepper bounded by live stock, atomic reservation with **4-digit booking code**, live 3-hour countdown, and shopkeeper SMS/push alert trigger.
7. **Reels**: Full-screen vertical swipeable short reels with Like, Share, and `View shop` action.
8. **My Holds**: Active, Completed, and Expired/Cancelled reservations with live countdowns and cancel option.
9. **Profile**: Name, village, language switcher (EN / HI / MR), Seller mode switch, and logout.

### Seller (Shopkeeper) Mode
1. **3-Tab Bottom Navigation**: `Stock | Reservations | Verification`.
2. **Legal Verification**: Mobile OTP login, Fertilizer/Seed License + Shop Act/GST number & document photo upload (`image_picker`), and `Verified Dealer` status controlled by Firestore `verified` flag (with an in-app demo toggle).
3. **Stock Dashboard**: Products grouped into `Seeds`, `Fertilizers`, `Pesticides`, `Herbicides` with quick `[-]` / `[+]` stock steppers, inline price editor, `"Updated X min ago"` refresh, **Barcode Scanner** (`mobile_scanner`) for shipment stock intake, **Add Product**, and **Post Offer / Reel** media publisher.
4. **Reservations**: Incoming farmer holds with customer name, quantity, booking code, valid-till countdown, and **"Handed Over"** button that verifies the 4-digit booking code and deducts reserved bags from stock.

---

## Project Architecture

```text
lib/
├── core/
│   ├── constants/       # Colors, categories, sub-categories, 3h hold duration
│   ├── l10n/            # English, Hindi, Marathi localizations + Riverpod locale state
│   ├── theme/           # Strict light theme (zero blue/purple)
│   ├── utils/           # Haversine distance, countdown/relative time, 4-digit code generator
│   └── widgets/         # VerifiedBadge, QuantityStepper, StockStatusChip, AgroProductArt
├── domain/
│   ├── entities/        # AppUser, Shop, Product, InventoryItem, Reservation, ReelPost
│   └── repositories/    # KrishistockRepository contract
├── data/
│   ├── mock/            # MockSeedData & reactive atomic MockBackendStore
│   └── firebase/        # FirebaseConfig, FirestoreSchema & FirebaseBackendService transactions
└── presentation/
    ├── providers/       # Riverpod session, repository, clock ticker & navigation providers
    ├── onboarding/      # LoginLocationScreen
    ├── farmer/          # FarmerShell, tabs, widgets & all Farmer screens
    └── seller/          # SellerShell & Stock / Reservations / Verification screens
```

---

## Firebase Setup Steps (Connecting Live Backend)

The app launches immediately on `MockBackendStore` so every screen and dual-mode interaction works offline without configuration. To connect live Firebase:

1. **Create a Firebase Project** in the [Firebase Console](https://console.firebase.google.com/).
2. **Enable Services**:
   - **Authentication**: Enable **Phone** sign-in provider (configure SHA-1 & SHA-256 fingerprints in Project Settings for Android SMS auto-retrieval).
   - **Cloud Firestore**: Create database in production/test mode with collections:
     - `users/{userId}`
     - `shops/{shopId}` (`ownerName`, `licenseNo`, `gstNo`, `verified`, `location` GeoPoint, `timings`)
     - `products/{productId}` (`category`: `seed` | `fertilizer` | `pesticide` | `herbicide`)
     - `inventory/{shopId}_{productId}` (`shopId`, `productId`, `stock`, `price`, `updatedAt`)
     - `reservations/{reservationId}` (`farmerId`, `shopId`, `productId`, `qty`, `code`, `status`, `validTill`)
     - `posts/{postId}` (reels & feed offers)
   - **Firebase Storage**: Enable Storage for shop license photos & reel videos.
   - **Cloud Messaging (FCM)**: Enable FCM for instant reservation notifications to shopkeepers (pair with a Cloud Function triggered on `reservations` creation to push FCM + optional SMS via MSG91/Twilio).
3. **Add Android Config**:
   - Register Android package `com.krishistock.krishistock`.
   - Download `google-services.json` into `android/app/google-services.json`.
   - Apply `id("com.google.gms.google-services")` in `android/app/build.gradle.kts` and `android/settings.gradle.kts` (or run `flutterfire configure` to generate `lib/firebase_options.dart`).
4. **Enable Live Initialization**:
   - Set `FirebaseConfig.enableLiveFirebase = true` in `lib/data/firebase/firebase_config.dart` and wire `FirebaseBackendService` methods into the repository provider.

---

## Running & Testing

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

---

## Copyright & License

**Copyright © 2026 Shivshambhu Enterprises. All Rights Reserved.**

All source code, UI/UX designs, brand marks, Krishistock logos, assets, and documentation are the exclusive intellectual property of and licensed to **Shivshambhu Enterprises**. See [`LICENSE`](LICENSE) for full terms.
