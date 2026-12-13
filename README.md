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

## Production Backend & `.env` Setup

The project includes a complete production Firebase backend alongside the reactive mock store:

- **Environment Config**: [`.env.example`](.env.example) (copy to `.env`, gitignored) + [`EnvConfig`](lib/core/config/env_config.dart).
- **Flutter Firestore Repository**: [`FirestoreKrishistockRepository`](lib/data/firebase/firestore_krishistock_repository.dart) with live snapshot sync, real Phone OTP auth, Firebase Storage uploads, FCM registration, and atomic `runTransaction` reservations & handovers.
- **Firebase Phone Number Verification (FPNV)**: Android native bridge in [`MainActivity.kt`](android/app/src/main/kotlin/com/krishistock/krishistock/MainActivity.kt) + [`FirebasePnvService`](lib/data/firebase/pnv_service.dart) + Cloud Function `verifyPnvLogin` in [`functions/index.js`](functions/index.js). For SIM-less testing only, place your Firebase Console test token in local `.env` (`FPNV_TEST_TOKEN`) and `FPNV_ALLOW_TEST_TOKENS=true` in `functions/.env`; keep `FPNV_TEST_TOKEN=` empty and `FPNV_ALLOW_TEST_TOKENS=false` in production.
- **Cloud Functions**: [`functions/index.js`](functions/index.js) (`onReservationCreated` FCM + MSG91/Twilio SMS alert, `onReservationCompleted` farmer pickup notification, and `expireStaleReservations` scheduled every 10 minutes).
- **Security Rules & Indexes**: [`firestore.rules`](firestore.rules), [`storage.rules`](storage.rules), [`firestore.indexes.json`](firestore.indexes.json), [`firebase.json`](firebase.json).

### Steps to Deploy

#### Option A: Firebase Spark (Free) Plan (No Billing Card Needed)
- **Works free on Spark**: Firebase Phone Auth (SMS OTP + Console Test Phone Numbers), Cloud Firestore (real-time stock, atomic `runTransaction` holds, client-side 3-hour hold expiry via `firestore.rules`), and starter catalog seeding from the Seller Stock Dashboard.
- Keep `ENABLE_FPNV=false` in `.env` so the app uses free Firebase SMS OTP directly, and deploy Firestore rules + indexes:
  ```bash
  firebase deploy --only firestore:rules,firestore:indexes
  ```

#### Option B: Full Blaze Plan (Adds Cloud Functions, Storage & Carrier FPNV)
1. **Configure `.env` & Firebase Project**:
   - Upgrade project to Blaze and enable Storage (`Get Started`) in Firebase Console.
   - Set `ENABLE_FPNV=true` and `FPNV_VERIFY_ENDPOINT` in `.env`.
2. **Deploy Rules, Indexes, Storage & Cloud Functions**:
   ```bash
   cp functions/.env.example functions/.env
   npm install --prefix functions
   firebase deploy --only firestore:rules,firestore:indexes,storage,functions
   ```
3. **Configure Android Release Signing & Build Play Store Bundle**:
   ```bash
   cp android/key.properties.example android/key.properties
   flutter build appbundle --release --dart-define-from-file=.env
   ```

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
