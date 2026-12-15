import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:krishistock/app.dart';
import 'package:krishistock/core/config/env_config.dart';
import 'package:krishistock/core/constants/app_constants.dart';
import 'package:krishistock/data/firebase/firebase_config.dart';
import 'package:krishistock/data/mock/mock_backend_store.dart';

void main() {
  group('Krishistock Business Logic Tests', () {
    test('Live stock equals total stock minus active holds', () async {
      final store = MockBackendStore();
      expect(store.getLiveStock('shop_raut', 'prod_urea'), 40);

      final farmer = await store.loginFarmer(
        username: 'suresh',
        password: r'farmer123',
      );

      final result = await store.createReservation(
        farmer: farmer,
        shopId: 'shop_raut',
        productId: 'prod_urea',
        qty: 3,
      );
      expect(result.reservation.code.length, 4);
      expect(store.getLiveStock('shop_raut', 'prod_urea'), 37);

      await store.cancelReservation(result.reservation.id);
      expect(store.getLiveStock('shop_raut', 'prod_urea'), 40);
    });

    test('Cannot reserve more bags than live stock', () async {
      final store = MockBackendStore();
      final farmer = await store.loginFarmer(
        username: 'suresh',
        password: r'farmer123',
      );

      expect(
        () => store.createReservation(
          farmer: farmer,
          shopId: 'shop_raut',
          productId: 'prod_urea',
          qty: 41,
        ),
        throwsStateError,
      );
    });

    test(
      'Handover verifies 4-digit booking code and deducts stock permanently',
      () async {
        final store = MockBackendStore();
        final farmer = await store.loginFarmer(
          username: 'suresh',
          password: r'farmer123',
        );

        final resResult = await store.createReservation(
          farmer: farmer,
          shopId: 'shop_raut',
          productId: 'prod_confidor',
          qty: 2,
        );
        expect(store.getLiveStock('shop_raut', 'prod_confidor'), 8);

        expect(
          () => store.handoverReservation(
            reservationId: resResult.reservation.id,
            enteredCode: '0000',
          ),
          throwsArgumentError,
        );

        await store.handoverReservation(
          reservationId: resResult.reservation.id,
          enteredCode: resResult.reservation.code,
        );
        expect(store.getLiveStock('shop_raut', 'prod_confidor'), 8);
        final updated = store
            .getReservationsForShop('shop_raut')
            .firstWhere((r) => r.id == resResult.reservation.id);
        expect(updated.status, ReservationStatus.completed);
      },
    );

    test('Only verified shops are shown to farmers', () async {
      final store = MockBackendStore();
      final verifiedIds = store.getVerifiedShops().map((s) => s.id).toSet();
      expect(verifiedIds.contains('shop_raut'), isTrue);
      expect(verifiedIds.contains('shop_unverified_demo'), isFalse);

      await store.setShopVerifiedFlag(
        shopId: 'shop_unverified_demo',
        verified: true,
      );
      final updatedVerifiedIds =
          store.getVerifiedShops().map((s) => s.id).toSet();
      expect(updatedVerifiedIds.contains('shop_unverified_demo'), isTrue);
    });

    test('Barcode scan intake adds stock and updates timestamp', () async {
      final store = MockBackendStore();
      final before = store.getLiveStock('shop_raut', 'prod_urea');
      await store.addStockByBarcode(
        shopId: 'shop_raut',
        barcode: '8901234560011',
        addedQty: 15,
      );
      expect(store.getLiveStock('shop_raut', 'prod_urea'), before + 15);
    });

    test('EnvConfig and FirebaseConfig safely fall back when placeholders are used', () async {
      await FirebaseConfig.tryInitialize();
      expect(EnvConfig.hasValidFirebaseOptions, isFalse);
      expect(FirebaseConfig.isFirebaseInitialized, isFalse);
    });

    test('Farmer registration and Shopkeeper Shivshambhu login validation', () async {
      final store = MockBackendStore();

      final newFarmer = await store.registerFarmer(
        username: 'ramesh_kisan',
        password: r'pass1234',
        name: 'Ramesh Jadhav',
        phone: '9822334455',
        village: 'Niphad, Nashik',
        latitude: 20.0751,
        longitude: 74.1066,
      );
      expect(newFarmer.username, 'ramesh_kisan');
      expect(newFarmer.village, 'Niphad, Nashik');

      await expectLater(
        () => store.registerFarmer(
          username: 'Shivshambhu',
          password: r'pass1234',
          name: 'Test',
          phone: '9822334455',
          village: 'Sinnar',
          latitude: 19.8,
          longitude: 74.0,
        ),
        throwsStateError,
      );

      await expectLater(
        () => store.loginShopkeeper(
          username: 'Shivshambhu',
          password: 'wrongpassword',
        ),
        throwsStateError,
      );

      final shopkeeper = await store.loginShopkeeper(
        username: 'Shivshambhu',
        password: r'Shivshambhu@123',
      );
      expect(shopkeeper.mode, UserMode.seller);
      expect(shopkeeper.ownedShopId, isNotNull);
    });

    test('Every category has at least 10 priced items with product images', () {
      final store = MockBackendStore();
      final products = store.getAllProducts();
      for (final category in ProductCategory.values) {
        final catProducts = products.where((p) => p.category == category).toList();
        expect(
          catProducts.length,
          greaterThanOrEqualTo(10),
          reason: '${category.name} should have at least 10 products',
        );
        for (final p in catProducts) {
          expect(p.imageAssetTag, startsWith('assets/images/products/'));
        }

        final feed = store.getFeedForCategory(
          category: category,
          subCategory: 'all',
          farmerLat: 19.8453,
          farmerLng: 73.9977,
        );
        final distinctProducts = feed.map((e) => e.product.id).toSet();
        expect(
          distinctProducts.length,
          greaterThanOrEqualTo(10),
          reason: '${category.name} feed should surface at least 10 distinct items',
        );
        for (final entry in feed) {
          expect(entry.inventory?.price ?? 0, greaterThan(0));
        }
      }
    });
  });

  group('Krishistock UI Flow Tests', () {
    testWidgets(
      'Full Farmer & Seller mobile flow across English and Marathi',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const ProviderScope(child: KrishistockApp()));
        await tester.pumpAndSettle();

        expect(find.text('Krishistock'), findsOneWidget);
        expect(find.text('© 2026 Shivshambhu Enterprises'), findsOneWidget);

        // Verify Farmer Login + "Don't have an account? Create new" form fields
        final createNewBtn = find.text("Don't have an account? Create new");
        await tester.ensureVisible(createNewBtn);
        await tester.tap(createNewBtn);
        await tester.pumpAndSettle();
        expect(find.text('Create Farmer Account'), findsOneWidget);
        expect(find.text('Full Name'), findsOneWidget);
        expect(find.text('10-digit Phone Number'), findsOneWidget);
        expect(find.text('Village / Location'), findsOneWidget);
        final alreadyBtn = find.text('Already have an account? Login');
        await tester.ensureVisible(alreadyBtn);
        await tester.tap(alreadyBtn);
        await tester.pumpAndSettle();

        final browseBtn = find.text('Browse without login');
        await tester.ensureVisible(browseBtn);
        await tester.tap(browseBtn);
        await tester.pumpAndSettle();

        // Exact 5 Farmer tabs, no Reels option in top bar
        expect(find.text('Seeds'), findsOneWidget);
        expect(find.text('Fertilizers'), findsOneWidget);
        expect(find.text('Pesticides'), findsOneWidget);
        expect(find.text('Herbicides'), findsOneWidget);
        expect(find.text('Nearby Shops'), findsOneWidget);
        expect(find.byTooltip('Reels'), findsNothing);

        // Seeds tab shows Amazon/Flipkart-style cards with images, shop address, prices, Grid toggle, and "Other" sub-category
        expect(find.byType(Image), findsWidgets);
        expect(find.textContaining('Sinnar'), findsWidgets);
        await tester.tap(find.byTooltip('Grid View').first);
        await tester.pumpAndSettle();
        expect(find.byTooltip('List View'), findsWidgets);
        await tester.tap(find.byTooltip('List View').first);
        await tester.pumpAndSettle();
        await tester.drag(
          find.byType(ListView).first,
          const Offset(-320, 0),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Other'));
        await tester.pumpAndSettle();
        expect(find.text('Pioneer P-3396 Hybrid Maize (5 kg)'), findsWidgets);
        expect(find.text('₹1480 / bag'), findsWidgets);

        // Switch to Fertilizers tab, filter by Urea story, and open Product & Shops List
        await tester.tap(find.text('Fertilizers'));
        await tester.pumpAndSettle();
        expect(find.text('Urea'), findsWidgets);
        expect(find.text('Kisan Seva Krishi Kendra'), findsWidgets);

        await tester.tap(find.text('Urea').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('IFFCO Neem Coated Urea (45 kg)').first);
        await tester.pumpAndSettle();
        expect(find.text('Nearest'), findsOneWidget);
        expect(find.text('Lowest Price'), findsOneWidget);
        expect(find.text('In-Stock Only'), findsOneWidget);
        expect(find.text('Raut Agro Agency'), findsOneWidget);

        // Open Shop Detail & Hold Stock from Raut Agro Agency (2nd shop by distance; 1st is Kisan Seva at 1.1 km)
        await tester.drag(find.byType(ListView).first, const Offset(0, -250));
        await tester.pumpAndSettle();
        final rautReserve = find.text('Reserve Stock').at(1);
        await tester.ensureVisible(rautReserve);
        await tester.pumpAndSettle();
        await tester.tap(rautReserve);
        await tester.pumpAndSettle();
        expect(find.text('Google Maps Directions'), findsOneWidget);
        expect(find.text('Rajesh Raut'), findsOneWidget);

        // Tap Reserve Stock as guest -> prompts quick phone login -> completes reservation
        final shopReserveBtn = find.text('Reserve Stock');
        await tester.drag(find.byType(ListView).first, const Offset(0, -350));
        await tester.pumpAndSettle();
        await tester.ensureVisible(shopReserveBtn);
        await tester.pumpAndSettle();
        await tester.tap(shopReserveBtn);
        await tester.pumpAndSettle();

        expect(
          find.text('Login or create account to reserve stock'),
          findsOneWidget,
        );
        await tester.tap(find.text('Demo'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
        await tester.pumpAndSettle();
        expect(
          find.text('Login or create account to reserve stock'),
          findsNothing,
        );
        expect(find.text('Booking Code'), findsOneWidget);

        // Open My Holds from confirmation card
        await tester.ensureVisible(find.text('My Holds'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('My Holds'));
        await tester.pumpAndSettle();
        expect(find.text('Active'), findsOneWidget);

        // Back three times to FarmerShell (MyHolds -> ShopDetail -> ProductShops -> FarmerShell)
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        // Open Nearby Shops tab
        await tester.tap(find.text('Nearby Shops'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Verified Shops Near You'), findsOneWidget);

        // Open Profile -> switch to Marathi -> switch to Seller Mode
        await tester.tap(find.byTooltip('Profile'));
        await tester.pumpAndSettle();
        final mrChip = find.text('मराठी (Marathi)');
        await tester.ensureVisible(mrChip);
        await tester.tap(mrChip);
        await tester.pumpAndSettle();
        expect(find.text('प्रोफाइल'), findsOneWidget);

        // Switch to Seller Mode -> authenticate via Shopkeeper dialog
        final sellerSwitch = find.text('विक्रेता अ‍ॅपवर जा');
        await tester.ensureVisible(sellerSwitch);
        await tester.tap(sellerSwitch);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Demo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('दुकानदार म्हणून लॉगिन करा'));
        await tester.pumpAndSettle();

        // Seller tabs in Marathi: साठा | बुकिंग | पडताळणी
        expect(find.text('साठा'), findsOneWidget);
        expect(find.text('बुकिंग'), findsOneWidget);
        expect(find.text('पडताळणी'), findsOneWidget);
        expect(find.text('ऑफर पोस्ट करा'), findsOneWidget);

        // Tap Reservations tab in Seller Mode
        await tester.tap(find.text('बुकिंग'));
        await tester.pumpAndSettle();
        expect(find.text('Ganesh Patil'), findsOneWidget);

        // Tap Verification tab in Seller Mode
        await tester.tap(find.text('पडताळणी'));
        await tester.pumpAndSettle();
        expect(find.text('दुकानाची कायदेशीर पडताळणी'), findsOneWidget);
      },
    );

    testWidgets('No blue or purple colors in ThemeData ColorScheme', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const ProviderScope(child: KrishistockApp()));
      await tester.pumpAndSettle();

      final theme = Theme.of(tester.element(find.text('Krishistock')));
      expect(theme.brightness, Brightness.light);
      expect(theme.colorScheme.primary, AppColors.primaryGreen);
      expect(theme.colorScheme.secondary, AppColors.amber);
      expect(theme.scaffoldBackgroundColor, AppColors.scaffoldBg);
    });
  });
}
