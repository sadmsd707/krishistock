// Copyright (c) 2026 Shivshambhu Enterprises. All Rights Reserved.

import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/auth_validator.dart';
import '../../core/utils/code_generator.dart';
import '../../core/utils/distance_utils.dart';
import '../../core/utils/product_media_helper.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/reel_post.dart';
import '../../domain/entities/reservation.dart';
import '../../domain/entities/shop.dart';
import '../../domain/repositories/krishistock_repository.dart';
import '../feed_entry_builder.dart';
import '../mock/mock_seed_data.dart';
import 'firebase_repositories.dart';

/// Production Firestore + FirebaseAuth + Storage + FCM implementation of
/// [KrishistockRepository]. Maintains live snapshot caches so all Farmer &
/// Seller UI screens react instantaneously to Firestore updates.
class FirestoreKrishistockRepository extends KrishistockRepository {
  FirestoreKrishistockRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseMessaging? messaging,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _db = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance,
       _messaging = messaging ?? FirebaseMessaging.instance {
    final now = DateTime.now();
    for (final s in MockSeedData.buildShops()) {
      _previewShops[s.id] = s;
    }
    for (final p in MockSeedData.buildProducts()) {
      _previewProducts[p.id] = p;
    }
    for (final i in MockSeedData.buildInventory(now)) {
      _previewInventory[i.id] = i;
    }
    _previewPosts.addAll(MockSeedData.buildPosts(now));
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;
  final FirebaseMessaging _messaging;

  final Map<String, Shop> _shops = {};
  final Map<String, Shop> _ownedShops = {};
  final Map<String, Product> _products = {};
  final Map<String, InventoryItem> _inventory = {};
  final Map<String, Reservation> _reservations = {};
  final Map<String, _HoldEntry> _stockHolds = {};
  final List<ReelPost> _posts = [];
  final Set<String> _likedPostIds = {};
  final Set<String> _expiringIds = {};

  final Map<String, Shop> _previewShops = {};
  final Map<String, Product> _previewProducts = {};
  final Map<String, InventoryItem> _previewInventory = {};
  final List<ReelPost> _previewPosts = [];

  final List<StreamSubscription<dynamic>> _subs = [];
  final List<StreamSubscription<dynamic>> _authSubs = [];
  bool _syncStarted = false;

  bool get _usePreviewFallback =>
      !_shops.values.any((s) => s.verified) || _inventory.isEmpty;

  Map<String, Shop> get _activeShops {
    if (_usePreviewFallback && _ownedShops.isEmpty) return _previewShops;
    return {..._shops, ..._ownedShops};
  }

  Map<String, Product> get _activeProducts =>
      _usePreviewFallback && _products.isEmpty ? _previewProducts : _products;

  Map<String, InventoryItem> get _activeInventory =>
      _usePreviewFallback ? _previewInventory : _inventory;

  List<ReelPost> get _activePosts =>
      _usePreviewFallback && _posts.isEmpty ? _previewPosts : _posts;

  void startSync() {
    if (_syncStarted) return;
    _syncStarted = true;

    _subs.add(
      _db
          .collection(FirestoreSchema.shops)
          .where('verified', isEqualTo: true)
          .snapshots()
          .listen((snap) {
            _shops.clear();
            for (final doc in snap.docs) {
              _shops[doc.id] = _shopFromDoc(doc);
            }
            notifyListeners();
          }, onError: (Object e) => debugPrint('Shops stream error: $e')),
    );

    _subs.add(
      _db.collection(FirestoreSchema.products).snapshots().listen((snap) {
        _products.clear();
        for (final doc in snap.docs) {
          _products[doc.id] = _productFromDoc(doc);
        }
        notifyListeners();
      }, onError: (Object e) => debugPrint('Products stream error: $e')),
    );

    _subs.add(
      _db.collection(FirestoreSchema.inventory).snapshots().listen((snap) {
        _inventory.clear();
        for (final doc in snap.docs) {
          _inventory[doc.id] = _inventoryFromDoc(doc);
        }
        notifyListeners();
      }, onError: (Object e) => debugPrint('Inventory stream error: $e')),
    );

    _subs.add(
      _db
          .collection(FirestoreSchema.stockHolds)
          .where('status', isEqualTo: ReservationStatus.active.firestoreValue)
          .snapshots()
          .listen((snap) {
            _stockHolds.clear();
            for (final doc in snap.docs) {
              final d = doc.data();
              final vt = (d['validTill'] as Timestamp?)?.toDate();
              if (vt == null) continue;
              _stockHolds[doc.id] = _HoldEntry(
                shopId: (d['shopId'] as String?) ?? '',
                productId: (d['productId'] as String?) ?? '',
                qty: (d['qty'] as num?)?.toInt() ?? 0,
                validTill: vt,
              );
            }
            notifyListeners();
          }, onError: (Object e) => debugPrint('StockHolds stream error: $e')),
    );

    _subs.add(
      _db
          .collection(FirestoreSchema.posts)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen((snap) {
            _posts
              ..clear()
              ..addAll(snap.docs.map(_postFromDoc));
            notifyListeners();
          }, onError: (Object e) => debugPrint('Posts stream error: $e')),
    );

    _subs.add(
      _auth.authStateChanges().listen((_) => _syncAuthListeners()),
    );
    _syncAuthListeners();
  }

  void _syncAuthListeners() {
    for (final s in _authSubs) {
      s.cancel();
    }
    _authSubs.clear();
    _reservations.clear();
    _ownedShops.clear();

    final user = _auth.currentUser;
    if (user == null) {
      notifyListeners();
      return;
    }

    final isShopkeeper =
        (user.email ?? '').toLowerCase() == 'shivshambhu@krishistock.app';

    if (isShopkeeper) {
      _authSubs.add(
        _db
            .collection(FirestoreSchema.shops)
            .where('ownerUid', isEqualTo: user.uid)
            .snapshots()
            .listen((snap) {
              _ownedShops.clear();
              for (final doc in snap.docs) {
                _ownedShops[doc.id] = _shopFromDoc(doc);
              }
              notifyListeners();
            }, onError: (Object e) => debugPrint('Owned shop error: $e')),
      );
      _authSubs.add(
        _db.collection(FirestoreSchema.reservations).snapshots().listen((snap) {
          _reservations.clear();
          for (final doc in snap.docs) {
            _reservations[doc.id] = _reservationFromDoc(doc);
          }
          notifyListeners();
        }, onError: (Object e) => debugPrint('Seller reservations error: $e')),
      );
    } else {
      _authSubs.add(
        _db
            .collection(FirestoreSchema.reservations)
            .where('farmerId', isEqualTo: user.uid)
            .snapshots()
            .listen((snap) {
              _reservations.clear();
              for (final doc in snap.docs) {
                _reservations[doc.id] = _reservationFromDoc(doc);
              }
              notifyListeners();
            }, onError: (Object e) => debugPrint('Farmer reservations error: $e')),
      );
    }
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    for (final s in _authSubs) {
      s.cancel();
    }
    super.dispose();
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'operation-not-allowed':
        return 'Enable Email/Password sign-in in Firebase Console -> Authentication -> Sign-in method.';
      case 'email-already-in-use':
        return 'This username is already taken. Try logging in or pick another username.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Invalid username format. Use letters, numbers, dots, or underscores.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect username or password.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return e.message ?? 'Authentication failed.';
    }
  }

  Future<String?> _getFcmTokenSafe() async {
    try {
      await _messaging.requestPermission(alert: true, badge: true, sound: true);
      return await _messaging.getToken();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AppUser> loginFarmer({
    required String username,
    required String password,
    String? village,
    double? latitude,
    double? longitude,
  }) async {
    final userErr = AuthValidator.validateUsername(
      username,
      disallowShopkeeper: true,
    );
    if (userErr != null) throw StateError(userErr);
    final passErr = AuthValidator.validatePassword(password);
    if (passErr != null) throw StateError(passErr);

    final clean = AuthValidator.normalizeUsername(username);
    UserCredential cred;
    try {
      cred = await _auth.signInWithEmailAndPassword(
        email: AuthValidator.emailForUsername(clean),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw StateError(_mapAuthError(e));
    }

    final uid = cred.user?.uid ?? _auth.currentUser?.uid ?? clean;
    final defaultLoc = AppConstants.presetLocations.first;
    final userRef = _db.collection(FirestoreSchema.users).doc(uid);
    final doc = await userRef.get();
    final data = doc.data() ?? const <String, dynamic>{};
    final geo = data['location'] as GeoPoint?;

    final resolvedName = (data['name'] as String?)?.trim().isNotEmpty == true
        ? (data['name'] as String).trim()
        : clean;
    final resolvedPhone = (data['phone'] as String?) ?? '';
    final resolvedVillage =
        (data['village'] as String?)?.trim().isNotEmpty == true
            ? (data['village'] as String).trim()
            : (village ?? defaultLoc.name);
    final resolvedLat = geo?.latitude ?? latitude ?? defaultLoc.latitude;
    final resolvedLng = geo?.longitude ?? longitude ?? defaultLoc.longitude;

    final fcmToken = await _getFcmTokenSafe();
    await userRef.set({
      'username': clean,
      'name': resolvedName,
      'phone': resolvedPhone,
      'village': resolvedVillage,
      'mode': UserMode.farmer.name,
      'location': GeoPoint(resolvedLat, resolvedLng),
      if (fcmToken != null) 'fcmToken': fcmToken,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return AppUser(
      id: uid,
      username: clean,
      name: resolvedName,
      phone: resolvedPhone,
      village: resolvedVillage,
      latitude: resolvedLat,
      longitude: resolvedLng,
      mode: UserMode.farmer,
      isGuest: false,
    );
  }

  @override
  Future<AppUser> registerFarmer({
    required String username,
    required String password,
    required String name,
    required String phone,
    required String village,
    required double latitude,
    required double longitude,
  }) async {
    if (name.trim().isEmpty) {
      throw StateError('Please enter your full name.');
    }
    final cleanPhone = AuthValidator.cleanPhoneDigits(phone);
    if (cleanPhone.length != 10) {
      throw StateError('Please enter a valid 10-digit mobile number.');
    }
    if (village.trim().isEmpty) {
      throw StateError('Please enter your village / location.');
    }
    final userErr = AuthValidator.validateUsername(
      username,
      disallowShopkeeper: true,
    );
    if (userErr != null) throw StateError(userErr);
    final passErr = AuthValidator.validatePassword(password);
    if (passErr != null) throw StateError(passErr);

    final clean = AuthValidator.normalizeUsername(username);
    UserCredential cred;
    try {
      cred = await _auth.createUserWithEmailAndPassword(
        email: AuthValidator.emailForUsername(clean),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw StateError(_mapAuthError(e));
    }

    final uid = cred.user?.uid ?? _auth.currentUser?.uid ?? clean;
    final fcmToken = await _getFcmTokenSafe();
    final trimmedName = name.trim();
    final trimmedVillage = village.trim();

    await _db.collection(FirestoreSchema.users).doc(uid).set({
      'username': clean,
      'name': trimmedName,
      'phone': cleanPhone,
      'village': trimmedVillage,
      'mode': UserMode.farmer.name,
      'location': GeoPoint(latitude, longitude),
      if (fcmToken != null) 'fcmToken': fcmToken,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return AppUser(
      id: uid,
      username: clean,
      name: trimmedName,
      phone: cleanPhone,
      village: trimmedVillage,
      latitude: latitude,
      longitude: longitude,
      mode: UserMode.farmer,
      isGuest: false,
    );
  }

  @override
  Future<AppUser> loginShopkeeper({
    required String username,
    required String password,
    String? village,
    double? latitude,
    double? longitude,
  }) async {
    if (!AuthValidator.isValidShopkeeperCredentials(
      username: username,
      password: password,
    )) {
      throw StateError('Invalid shopkeeper username or password.');
    }

    final email = AuthValidator.emailForUsername(AppConstants.shopkeeperUsername);
    UserCredential cred;
    try {
      cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        try {
          cred = await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
        } on FirebaseAuthException catch (createErr) {
          throw StateError(_mapAuthError(createErr));
        }
      } else {
        throw StateError(_mapAuthError(e));
      }
    }

    final uid = cred.user?.uid ?? _auth.currentUser?.uid ?? 'shivshambhu';
    final defaultLoc = AppConstants.presetLocations.first;
    final lat = latitude ?? defaultLoc.latitude;
    final lng = longitude ?? defaultLoc.longitude;
    final locName = village ?? defaultLoc.name;

    String ownedShopId;
    final existingShop = await _db
        .collection(FirestoreSchema.shops)
        .where('ownerUid', isEqualTo: uid)
        .limit(1)
        .get();

    if (existingShop.docs.isNotEmpty) {
      ownedShopId = existingShop.docs.first.id;
    } else {
      final shopRef = _db.collection(FirestoreSchema.shops).doc('shop_shivshambhu');
      ownedShopId = shopRef.id;
      await shopRef.set({
        'ownerUid': uid,
        'name': 'Shivshambhu Enterprises Agro',
        'ownerName': AppConstants.shopkeeperUsername,
        'phone': '',
        'address': 'Shop No. 12, Krushi Bazaar Market Yard, Sinnar',
        'village': locName,
        'licenseNo': 'MH-NSK-FERT-2026-0108',
        'gstNo': '27AADCS7001K1Z5',
        'verified': true,
        'location': GeoPoint(lat, lng),
        'openHour': 7,
        'closeHour': 22,
        'timings': '07:00 AM - 10:00 PM',
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    // Automatically stock all 40 starter products on first shopkeeper login
    // so live Firestore immediately serves Seeds, Fertilizers, Pesticides & Herbicides.
    try {
      final invCheck = await _db
          .collection(FirestoreSchema.inventory)
          .where('shopId', isEqualTo: ownedShopId)
          .limit(1)
          .get();
      if (invCheck.docs.isEmpty) {
        await seedStarterCatalogForShop(ownedShopId);
      }
    } catch (e) {
      debugPrint('Auto starter catalog check skipped: $e');
    }

    final fcmToken = await _getFcmTokenSafe();
    await _db.collection(FirestoreSchema.users).doc(uid).set({
      'username': 'shivshambhu',
      'name': AppConstants.shopkeeperUsername,
      'phone': '',
      'village': locName,
      'mode': UserMode.seller.name,
      'location': GeoPoint(lat, lng),
      'ownedShopId': ownedShopId,
      if (fcmToken != null) 'fcmToken': fcmToken,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    if (fcmToken != null) {
      await _db.collection(FirestoreSchema.shops).doc(ownedShopId).set({
        'fcmToken': fcmToken,
      }, SetOptions(merge: true));
    }

    return AppUser(
      id: uid,
      username: 'shivshambhu',
      name: AppConstants.shopkeeperUsername,
      phone: '',
      village: locName,
      latitude: lat,
      longitude: lng,
      mode: UserMode.seller,
      isGuest: false,
      ownedShopId: ownedShopId,
    );
  }

  @override
  Future<AppUser> continueAsGuest({
    required double latitude,
    required double longitude,
    required String village,
  }) async {
    return AppUser(
      id: 'guest_farmer',
      name: 'Guest Farmer',
      phone: '',
      village: village,
      latitude: latitude,
      longitude: longitude,
      mode: UserMode.farmer,
      isGuest: true,
    );
  }

  @override
  Future<void> updateUserProfile(AppUser user) async {
    if (user.isGuest) return;
    await _db.collection(FirestoreSchema.users).doc(user.id).set({
      'name': user.name,
      'village': user.village,
      'location': GeoPoint(user.latitude, user.longitude),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }

  @override
  List<Shop> getVerifiedShops() {
    return _activeShops.values
        .where((s) => s.verified)
        .toList(growable: false);
  }

  @override
  Shop? getShopById(String shopId) => _activeShops[shopId];

  @override
  List<Product> getAllProducts() =>
      _activeProducts.values.toList(growable: false);

  @override
  Product? getProductById(String productId) => _activeProducts[productId];

  @override
  Product? findProductByBarcode(String barcode) {
    final trimmed = barcode.trim();
    return _activeProducts.values.where((p) => p.barcode == trimmed).firstOrNull;
  }

  int _activeHeldQty(String shopId, String productId) {
    final now = DateTime.now();
    var held = 0;
    if (_stockHolds.isNotEmpty) {
      for (final h in _stockHolds.values) {
        if (h.shopId == shopId &&
            h.productId == productId &&
            h.validTill.isAfter(now)) {
          held += h.qty;
        }
      }
      return held;
    }
    for (final res in _reservations.values) {
      if (res.shopId == shopId &&
          res.productId == productId &&
          res.effectiveStatus(now) == ReservationStatus.active) {
        held += res.qty;
      }
    }
    return held;
  }

  InventoryItem? _findInventory(String shopId, String productId) {
    final map = _activeInventory;
    return map['${shopId}_$productId'] ??
        map.values
            .where((i) => i.shopId == shopId && i.productId == productId)
            .firstOrNull;
  }

  @override
  int getLiveStock(String shopId, String productId) {
    final inv = _findInventory(shopId, productId);
    if (inv == null) return 0;
    return (inv.totalStock - _activeHeldQty(shopId, productId)).clamp(
      0,
      999999,
    );
  }

  @override
  List<ProductShopOffer> getOffersForProduct({
    required String productId,
    required double farmerLat,
    required double farmerLng,
  }) {
    final product = _activeProducts[productId];
    if (product == null) return const [];
    final offers = <ProductShopOffer>[];

    for (final inv in _activeInventory.values) {
      if (inv.productId != productId) continue;
      final shop = _activeShops[inv.shopId];
      if (shop == null || !shop.verified) continue;
      offers.add(
        ProductShopOffer(
          shop: shop,
          product: product,
          inventory: inv,
          liveStock: getLiveStock(shop.id, productId),
          distanceKm: DistanceUtils.calculateKm(
            fromLat: farmerLat,
            fromLng: farmerLng,
            toLat: shop.latitude,
            toLng: shop.longitude,
          ),
        ),
      );
    }
    offers.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return offers;
  }

  @override
  List<ProductShopOffer> getInventoryForShop({
    required String shopId,
    required double farmerLat,
    required double farmerLng,
  }) {
    final shop = _activeShops[shopId];
    if (shop == null) return const [];
    final distKm = DistanceUtils.calculateKm(
      fromLat: farmerLat,
      fromLng: farmerLng,
      toLat: shop.latitude,
      toLng: shop.longitude,
    );
    final list = <ProductShopOffer>[];
    for (final inv in _activeInventory.values) {
      if (inv.shopId != shopId) continue;
      final product = _activeProducts[inv.productId];
      if (product == null) continue;
      list.add(
        ProductShopOffer(
          shop: shop,
          product: product,
          inventory: inv,
          liveStock: getLiveStock(shopId, product.id),
          distanceKm: distKm,
        ),
      );
    }
    list.sort((a, b) => a.product.name.compareTo(b.product.name));
    return list;
  }

  @override
  List<FeedEntry> getFeedForCategory({
    required ProductCategory category,
    required String subCategory,
    required double farmerLat,
    required double farmerLng,
  }) {
    return FeedEntryBuilder.buildCategoryFeed(
      category: category,
      subCategory: subCategory,
      farmerLat: farmerLat,
      farmerLng: farmerLng,
      posts: _activePosts,
      inventory: _activeInventory.values,
      getShop: (id) => _activeShops[id],
      getProduct: (id) => _activeProducts[id],
      findInventory: _findInventory,
      getLiveStock: getLiveStock,
    );
  }

  @override
  List<Product> searchProducts(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return getAllProducts();
    return _activeProducts.values.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.subCategory.toLowerCase().contains(q) ||
          p.description.toLowerCase().contains(q) ||
          p.category.name.toLowerCase().contains(q);
    }).toList(growable: false);
  }

  @override
  Future<ReservationResult> createReservation({
    required AppUser farmer,
    required String shopId,
    required String productId,
    required int qty,
  }) async {
    if (_usePreviewFallback && _shops[shopId] == null && _ownedShops[shopId] == null) {
      throw StateError(
        'Demo catalog preview active. Login once as Shopkeeper (Shivshambhu) to publish live shop stock for reservations.',
      );
    }

    final invDocId = '${shopId}_$productId';
    final invRef = _db.collection(FirestoreSchema.inventory).doc(invDocId);
    final shopRef = _db.collection(FirestoreSchema.shops).doc(shopId);
    final resRef = _db.collection(FirestoreSchema.reservations).doc();
    final holdRef = _db.collection(FirestoreSchema.stockHolds).doc(resRef.id);

    final activeSnap = await _db
        .collection(FirestoreSchema.stockHolds)
        .where('shopId', isEqualTo: shopId)
        .get();

    final reservation = await _db.runTransaction<Reservation>((tx) async {
      final shopSnap = await tx.get(shopRef);
      if (!shopSnap.exists || shopSnap.data()?['verified'] != true) {
        throw StateError('Only verified shops accept reservations.');
      }

      final invSnap = await tx.get(invRef);
      if (!invSnap.exists) {
        throw StateError('Product is not stocked at this shop.');
      }

      final invData = invSnap.data()!;
      final totalStock = (invData['stock'] as num?)?.toInt() ?? 0;
      final unitPrice = (invData['price'] as num?)?.toDouble() ?? 0.0;
      final now = DateTime.now();

      var activeHeld = 0;
      for (final doc in activeSnap.docs) {
        final d = doc.data();
        if (d['productId'] != productId ||
            d['status'] != ReservationStatus.active.firestoreValue) {
          continue;
        }
        final fresh = await tx.get(doc.reference);
        final data = fresh.data();
        if (data == null) continue;
        final st = data['status'] as String?;
        final validTill = (data['validTill'] as Timestamp?)?.toDate();
        if (st == ReservationStatus.active.firestoreValue &&
            validTill != null &&
            validTill.isAfter(now)) {
          activeHeld += (data['qty'] as num?)?.toInt() ?? 0;
        }
      }

      final liveStock = totalStock - activeHeld;
      if (qty <= 0 || qty > liveStock) {
        throw StateError('Only $liveStock available in live stock.');
      }

      final code = CodeGenerator.generate4DigitCode();
      final validTill = now.add(AppConstants.holdDuration);

      tx.set(resRef, {
        'farmerId': farmer.id,
        'farmerName': farmer.name,
        'farmerPhone': farmer.phone,
        'shopId': shopId,
        'productId': productId,
        'qty': qty,
        'unitPrice': unitPrice,
        'code': code,
        'status': ReservationStatus.active.firestoreValue,
        'createdAt': Timestamp.fromDate(now),
        'validTill': Timestamp.fromDate(validTill),
      });

      tx.set(holdRef, {
        'shopId': shopId,
        'productId': productId,
        'farmerId': farmer.id,
        'qty': qty,
        'status': ReservationStatus.active.firestoreValue,
        'validTill': Timestamp.fromDate(validTill),
      });

      return Reservation(
        id: resRef.id,
        farmerId: farmer.id,
        farmerName: farmer.name,
        farmerPhone: farmer.phone,
        shopId: shopId,
        productId: productId,
        qty: qty,
        unitPrice: unitPrice,
        code: code,
        status: ReservationStatus.active,
        createdAt: now,
        validTill: validTill,
      );
    });

    return ReservationResult(
      reservation: reservation,
      notificationMessage:
          'Reservation placed! Booking Code: ${reservation.code}.',
    );
  }

  @override
  Future<void> cancelReservation(String reservationId) async {
    final batch = _db.batch();
    batch.update(
      _db.collection(FirestoreSchema.reservations).doc(reservationId),
      {
        'status': ReservationStatus.cancelled.firestoreValue,
        'cancelledAt': FieldValue.serverTimestamp(),
      },
    );
    batch.update(
      _db.collection(FirestoreSchema.stockHolds).doc(reservationId),
      {'status': ReservationStatus.cancelled.firestoreValue},
    );
    await batch.commit();
  }

  @override
  Future<void> handoverReservation({
    required String reservationId,
    required String enteredCode,
  }) async {
    final resRef = _db
        .collection(FirestoreSchema.reservations)
        .doc(reservationId);
    final holdRef = _db
        .collection(FirestoreSchema.stockHolds)
        .doc(reservationId);
    await _db.runTransaction<void>((tx) async {
      final resSnap = await tx.get(resRef);
      if (!resSnap.exists) throw StateError('Reservation not found.');
      final data = resSnap.data()!;
      if (data['status'] != ReservationStatus.active.firestoreValue) {
        throw StateError('Reservation is no longer active.');
      }
      if (data['code'] != enteredCode.trim()) {
        throw ArgumentError('Invalid booking code');
      }

      final shopId = data['shopId'] as String;
      final productId = data['productId'] as String;
      final qty = (data['qty'] as num).toInt();

      final invRef = _db
          .collection(FirestoreSchema.inventory)
          .doc('${shopId}_$productId');
      final invSnap = await tx.get(invRef);
      if (invSnap.exists) {
        final currentStock = (invSnap.data()?['stock'] as num?)?.toInt() ?? 0;
        tx.update(invRef, {
          'stock': (currentStock - qty).clamp(0, 999999),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      tx.update(resRef, {
        'status': ReservationStatus.completed.firestoreValue,
        'completedAt': FieldValue.serverTimestamp(),
      });
      tx.update(holdRef, {
        'status': ReservationStatus.completed.firestoreValue,
      });
    });
  }

  @override
  List<Reservation> getReservationsForFarmer(String farmerId) {
    final now = DateTime.now();
    final list = _reservations.values
        .where((r) => r.farmerId == farmerId)
        .map((r) => r.copyWith(status: r.effectiveStatus(now)))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  List<Reservation> getReservationsForShop(String shopId) {
    final now = DateTime.now();
    final list = _reservations.values
        .where((r) => r.shopId == shopId)
        .map((r) => r.copyWith(status: r.effectiveStatus(now)))
        .toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  void toggleLikePost(String postId) {
    final alreadyLiked = _likedPostIds.contains(postId);
    if (alreadyLiked) {
      _likedPostIds.remove(postId);
    } else {
      _likedPostIds.add(postId);
    }
    notifyListeners();
    if (_usePreviewFallback || _auth.currentUser == null) return;
    _db
        .collection(FirestoreSchema.posts)
        .doc(postId)
        .update({'likes': FieldValue.increment(alreadyLiked ? -1 : 1)})
        .catchError((_) {});
  }

  @override
  Future<void> updateStockDelta({
    required String shopId,
    required String productId,
    required int delta,
  }) async {
    final inv = _findInventory(shopId, productId);
    if (inv == null) return;
    final held = _activeHeldQty(shopId, productId);
    final nextTotal = (inv.totalStock + delta).clamp(held, 999999);
    await _db.collection(FirestoreSchema.inventory).doc(inv.id).update({
      'stock': nextTotal,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> updatePrice({
    required String shopId,
    required String productId,
    required double newPrice,
  }) async {
    final inv = _findInventory(shopId, productId);
    if (inv == null || newPrice <= 0) return;
    await _db.collection(FirestoreSchema.inventory).doc(inv.id).update({
      'price': newPrice,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<Product> addProductToShop({
    required String shopId,
    required String name,
    required String brand,
    required ProductCategory category,
    required String subCategory,
    required String packSize,
    required String unit,
    required String barcode,
    required int initialStock,
    required double price,
    required String description,
  }) async {
    final existing = barcode.trim().isNotEmpty
        ? findProductByBarcode(barcode.trim())
        : null;

    final productRef = existing != null
        ? _db.collection(FirestoreSchema.products).doc(existing.id)
        : _db.collection(FirestoreSchema.products).doc();

    final resolvedImage = ProductMediaHelper.assetForCategoryAndSub(
      category,
      subCategory,
    );
    final product =
        existing ??
        Product(
          id: productRef.id,
          name: name.trim(),
          brand: brand.trim().isEmpty ? 'KrishiBrand' : brand.trim(),
          category: category,
          subCategory: subCategory,
          packSize: packSize.trim().isEmpty ? '1 unit' : packSize.trim(),
          unit: unit.trim().isEmpty ? 'bag' : unit.trim(),
          barcode: barcode.trim(),
          description: description.trim(),
          usageTip: 'Follow label dosage and crop advisor recommendations.',
          imageAssetTag: resolvedImage,
        );

    if (existing == null) {
      await productRef.set({
        'name': product.name,
        'brand': product.brand,
        'category': product.category.firestoreValue,
        'subCategory': product.subCategory,
        'packSize': product.packSize,
        'unit': product.unit,
        'barcode': product.barcode,
        'description': product.description,
        'usageTip': product.usageTip,
        'imageAssetTag': product.imageAssetTag,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    final invId = '${shopId}_${product.id}';
    await _db.collection(FirestoreSchema.inventory).doc(invId).set({
      'shopId': shopId,
      'productId': product.id,
      'stock': initialStock,
      'price': price,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    return product;
  }

  @override
  Future<void> addStockByBarcode({
    required String shopId,
    required String barcode,
    required int addedQty,
  }) async {
    final product = findProductByBarcode(barcode);
    if (product == null) {
      throw StateError('No catalog product matched barcode $barcode');
    }
    final invId = '${shopId}_${product.id}';
    final invRef = _db.collection(FirestoreSchema.inventory).doc(invId);
    final snap = await invRef.get();
    if (snap.exists) {
      await invRef.update({
        'stock': FieldValue.increment(addedQty),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await invRef.set({
        'shopId': shopId,
        'productId': product.id,
        'stock': addedQty,
        'price': 350.0,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<String?> _uploadLocalFileIfExists(
    String? path,
    String storagePath,
  ) async {
    if (path == null || path.isEmpty || kIsWeb) return path;
    final file = File(path);
    if (!await file.exists()) return path;
    try {
      final ref = _storage.ref(storagePath);
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      // Spark free plan projects without Storage enabled gracefully fall back
      // to storing the local document reference path without blocking the workflow.
      debugPrint('Firebase Storage unavailable (Spark fallback): $e');
      return path;
    }
  }

  @override
  Future<ReelPost> createShopPost({
    required String shopId,
    required String productId,
    required FeedPostType type,
    required String title,
    required String caption,
    required String offerBadge,
    String? localMediaPath,
  }) async {
    final product = _products[productId];
    if (product == null) throw StateError('Selected product not found.');

    final postRef = _db.collection(FirestoreSchema.posts).doc();
    final mediaUrl = await _uploadLocalFileIfExists(
      localMediaPath,
      'posts/$shopId/${postRef.id}',
    );
    final now = DateTime.now();

    await postRef.set({
      'shopId': shopId,
      'productId': productId,
      'category': product.category.firestoreValue,
      'subCategory': product.subCategory,
      'type': type.firestoreValue,
      'title': title.trim(),
      'caption': caption.trim(),
      'offerBadge': offerBadge.trim(),
      'cropTag': product.subCategory,
      'likes': 0,
      'mediaUrl': mediaUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return ReelPost(
      id: postRef.id,
      shopId: shopId,
      productId: productId,
      category: product.category,
      subCategory: product.subCategory,
      type: type,
      title: title.trim(),
      caption: caption.trim(),
      offerBadge: offerBadge.trim(),
      cropTag: product.subCategory,
      createdAt: now,
      likes: 0,
      localMediaPath: mediaUrl,
    );
  }

  @override
  Future<void> submitSellerVerification({
    required String shopId,
    required String shopName,
    required String ownerName,
    required String village,
    required String timingsLabel,
    required String licenseNo,
    required String gstNo,
    String? licenseDocPath,
    String? gstDocPath,
  }) async {
    final licenseUrl = await _uploadLocalFileIfExists(
      licenseDocPath,
      'verification/$shopId/license.jpg',
    );
    final gstUrl = await _uploadLocalFileIfExists(
      gstDocPath,
      'verification/$shopId/gst.jpg',
    );

    await _db.collection(FirestoreSchema.shops).doc(shopId).set({
      'name': shopName.trim(),
      'ownerName': ownerName.trim(),
      'village': village.trim(),
      'timings': timingsLabel.trim(),
      'licenseNo': licenseNo.trim(),
      'gstNo': gstNo.trim(),
      if (licenseUrl != null) 'licenseDocPath': licenseUrl,
      if (gstUrl != null) 'gstDocPath': gstUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> setShopVerifiedFlag({
    required String shopId,
    required bool verified,
  }) async {
    await _db.collection(FirestoreSchema.shops).doc(shopId).set({
      'verified': verified,
    }, SetOptions(merge: true));
  }

  @override
  Future<void> seedStarterCatalogForShop(String shopId) async {
    final batch = _db.batch();
    final starterProducts = MockSeedData.buildProducts();
    for (final p in starterProducts) {
      final prodRef = _db.collection(FirestoreSchema.products).doc(p.id);
      batch.set(prodRef, {
        'name': p.name,
        'brand': p.brand,
        'category': p.category.firestoreValue,
        'subCategory': p.subCategory,
        'packSize': p.packSize,
        'unit': p.unit,
        'barcode': p.barcode,
        'description': p.description,
        'usageTip': p.usageTip,
        'imageAssetTag': p.imageAssetTag,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    final starterPrices = <String, double>{
      // Seeds (10)
      'prod_soybean_js335': 2450,
      'prod_soybean_kds726': 2580,
      'prod_cotton_bt': 864,
      'prod_wheat_lokwan': 1920,
      'prod_onion_n53': 890,
      'prod_tomato_abhinav': 540,
      'prod_okra_radhika': 620,
      'prod_maize_p3396': 1480,
      'prod_tur_bsmr736': 760,
      'prod_groundnut_tg37a': 2650,
      // Fertilizers (10)
      'prod_urea': 266,
      'prod_dap': 1350,
      'prod_npk_191919': 1410,
      'prod_organic_prom': 610,
      'prod_zinc': 335,
      'prod_mop': 1650,
      'prod_npk_102626': 1470,
      'prod_ssp': 520,
      'prod_vermicompost': 480,
      'prod_boron': 410,
      // Pesticides (10)
      'prod_confidor': 315,
      'prod_amistar': 685,
      'prod_neem_oil': 430,
      'prod_gaucho': 485,
      'prod_ulala': 510,
      'prod_coragen': 780,
      'prod_saaf': 390,
      'prod_karate': 345,
      'prod_trichoderma': 280,
      'prod_sticker': 260,
      // Herbicides (10)
      'prod_stomp': 480,
      'prod_pursuit': 580,
      'prod_roundup': 410,
      'prod_targa': 745,
      'prod_24d': 240,
      'prod_atrazine': 295,
      'prod_oxygold': 490,
      'prod_gramoxone': 425,
      'prod_imazethapyr': 640,
      'prod_metribuzin': 310,
    };

    for (final entry in starterPrices.entries) {
      if (_findInventory(shopId, entry.key) != null) continue;
      final invRef = _db
          .collection(FirestoreSchema.inventory)
          .doc('${shopId}_${entry.key}');
      batch.set(invRef, {
        'shopId': shopId,
        'productId': entry.key,
        'stock': 25,
        'price': entry.value,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    final starterPosts = <Map<String, dynamic>>[
      {
        'id': 'post_seed_soybean_$shopId',
        'productId': 'prod_soybean_js335',
        'category': ProductCategory.seed.firestoreValue,
        'subCategory': 'Soybean',
        'type': FeedPostType.offer.firestoreValue,
        'title': 'JS-335 Soybean Certified Lot - ₹2,450/bag',
        'caption': 'High germination 25 kg bag ready for pickup. Hold online before rush.',
        'offerBadge': '88% Germination',
        'cropTag': 'Soybean',
      },
      {
        'id': 'post_seed_cotton_$shopId',
        'productId': 'prod_cotton_bt',
        'category': ProductCategory.seed.firestoreValue,
        'subCategory': 'Cotton',
        'type': FeedPostType.newArrival.firestoreValue,
        'title': 'Ajeet-155 Bt Cotton Fresh Stock - ₹864',
        'caption': 'Bollgard-II hybrid packets in live stock at verified rate.',
        'offerBadge': 'Top Hybrid',
        'cropTag': 'Cotton',
      },
      {
        'id': 'post_seed_maize_$shopId',
        'productId': 'prod_maize_p3396',
        'category': ProductCategory.seed.firestoreValue,
        'subCategory': 'Other',
        'type': FeedPostType.offer.firestoreValue,
        'title': 'Pioneer P-3396 Hybrid Maize - ₹1,480/bag',
        'caption': '5 kg high-yielding maize hybrid available with live stock reservation.',
        'offerBadge': '₹1,480 / bag',
        'cropTag': 'Maize & Other',
      },
      {
        'id': 'post_starter_$shopId',
        'productId': 'prod_urea',
        'category': ProductCategory.fertilizer.firestoreValue,
        'subCategory': 'Urea',
        'type': FeedPostType.newArrival.firestoreValue,
        'title': 'Fresh IFFCO Neem Urea Stock Available',
        'caption': 'Live stock at Govt MRP ₹266/bag. Reserve online before visiting.',
        'offerBadge': 'Govt MRP ₹266',
        'cropTag': 'All Crops',
      },
      {
        'id': 'post_pest_confidor_$shopId',
        'productId': 'prod_confidor',
        'category': ProductCategory.pesticide.firestoreValue,
        'subCategory': 'Insecticides',
        'type': FeedPostType.offer.firestoreValue,
        'title': 'Bayer Confidor 100 ml - ₹315/bottle',
        'caption': 'Systemic protection against aphids, jassids, and whitefly.',
        'offerBadge': 'QR Genuine',
        'cropTag': 'Cotton & Chilli',
      },
      {
        'id': 'post_herb_pursuit_$shopId',
        'productId': 'prod_pursuit',
        'category': ProductCategory.herbicide.firestoreValue,
        'subCategory': 'Post-Emergent',
        'type': FeedPostType.offer.firestoreValue,
        'title': 'BASF Pursuit Herbicide - ₹580/bottle',
        'caption': 'Clean soybean post-emergent weed control ready for hold.',
        'offerBadge': 'Soybean Safe',
        'cropTag': 'Soybean',
      },
    ];

    for (final p in starterPosts) {
      final postRef = _db
          .collection(FirestoreSchema.posts)
          .doc(p['id'] as String);
      batch.set(postRef, {
        'shopId': shopId,
        'productId': p['productId'],
        'category': p['category'],
        'subCategory': p['subCategory'],
        'type': p['type'],
        'title': p['title'],
        'caption': p['caption'],
        'offerBadge': p['offerBadge'],
        'cropTag': p['cropTag'],
        'likes': 1,
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }

    await batch.commit();
  }

  @override
  void expireStaleReservations() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;
    final now = DateTime.now();
    for (final res in _reservations.values) {
      if (res.status == ReservationStatus.active &&
          now.isAfter(res.validTill) &&
          !_expiringIds.contains(res.id)) {
        final shopOwnerMatch =
            _shops[res.shopId]?.id != null || _ownedShops[res.shopId]?.id != null;
        if (res.farmerId == uid || shopOwnerMatch) {
          _expiringIds.add(res.id);
          final batch = _db.batch();
          batch.update(
            _db.collection(FirestoreSchema.reservations).doc(res.id),
            {'status': ReservationStatus.expired.firestoreValue},
          );
          batch.update(
            _db.collection(FirestoreSchema.stockHolds).doc(res.id),
            {'status': ReservationStatus.expired.firestoreValue},
          );
          batch.commit().catchError((_) => _expiringIds.remove(res.id));
        }
      }
    }
  }

  Shop _shopFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    final geo = d['location'] as GeoPoint? ?? const GeoPoint(19.8633, 73.9977);
    return Shop(
      id: doc.id,
      name: (d['name'] as String?) ?? 'Agro Shop',
      ownerName: (d['ownerName'] as String?) ?? '',
      phone: (d['phone'] as String?) ?? '',
      address: (d['address'] as String?) ?? (d['village'] as String? ?? ''),
      village: (d['village'] as String?) ?? '',
      licenseNo: (d['licenseNo'] as String?) ?? '',
      gstNo: (d['gstNo'] as String?) ?? '',
      verified: (d['verified'] as bool?) ?? false,
      latitude: geo.latitude,
      longitude: geo.longitude,
      openHour: (d['openHour'] as num?)?.toInt() ?? 8,
      closeHour: (d['closeHour'] as num?)?.toInt() ?? 20,
      timingsLabel: (d['timings'] as String?) ?? '08:00 AM - 08:00 PM',
      licenseDocPath: d['licenseDocPath'] as String?,
      gstDocPath: d['gstDocPath'] as String?,
      fcmToken: d['fcmToken'] as String?,
    );
  }

  Product _productFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    final category = ProductCategory.fromString((d['category'] as String?) ?? '');
    final subCategory = (d['subCategory'] as String?) ?? '';
    final storedAsset = (d['imageAssetTag'] as String?) ?? '';
    return Product(
      id: doc.id,
      name: (d['name'] as String?) ?? '',
      brand: (d['brand'] as String?) ?? '',
      category: category,
      subCategory: subCategory,
      packSize: (d['packSize'] as String?) ?? '',
      unit: (d['unit'] as String?) ?? 'bag',
      barcode: (d['barcode'] as String?) ?? '',
      description: (d['description'] as String?) ?? '',
      usageTip: (d['usageTip'] as String?) ?? '',
      imageAssetTag: storedAsset.isNotEmpty
          ? storedAsset
          : ProductMediaHelper.assetForCategoryAndSub(category, subCategory),
    );
  }

  InventoryItem _inventoryFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return InventoryItem(
      id: doc.id,
      shopId: (d['shopId'] as String?) ?? '',
      productId: (d['productId'] as String?) ?? '',
      totalStock: (d['stock'] as num?)?.toInt() ?? 0,
      price: (d['price'] as num?)?.toDouble() ?? 0,
      updatedAt: (d['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Reservation _reservationFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    final now = DateTime.now();
    return Reservation(
      id: doc.id,
      farmerId: (d['farmerId'] as String?) ?? '',
      farmerName: (d['farmerName'] as String?) ?? '',
      farmerPhone: (d['farmerPhone'] as String?) ?? '',
      shopId: (d['shopId'] as String?) ?? '',
      productId: (d['productId'] as String?) ?? '',
      qty: (d['qty'] as num?)?.toInt() ?? 1,
      unitPrice: (d['unitPrice'] as num?)?.toDouble() ?? 0,
      code: (d['code'] as String?) ?? '0000',
      status: ReservationStatus.fromString((d['status'] as String?) ?? 'active'),
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? now,
      validTill:
          (d['validTill'] as Timestamp?)?.toDate() ??
          now.add(AppConstants.holdDuration),
    );
  }

  ReelPost _postFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? const {};
    return ReelPost(
      id: doc.id,
      shopId: (d['shopId'] as String?) ?? '',
      productId: (d['productId'] as String?) ?? '',
      category: ProductCategory.fromString((d['category'] as String?) ?? ''),
      subCategory: (d['subCategory'] as String?) ?? '',
      type: FeedPostType.fromString((d['type'] as String?) ?? 'offer'),
      title: (d['title'] as String?) ?? '',
      caption: (d['caption'] as String?) ?? '',
      offerBadge: (d['offerBadge'] as String?) ?? '',
      cropTag: (d['cropTag'] as String?) ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      likes: (d['likes'] as num?)?.toInt() ?? 0,
      isLiked: _likedPostIds.contains(doc.id),
      localMediaPath: d['mediaUrl'] as String?,
    );
  }
}

class _HoldEntry {
  const _HoldEntry({
    required this.shopId,
    required this.productId,
    required this.qty,
    required this.validTill,
  });

  final String shopId;
  final String productId;
  final int qty;
  final DateTime validTill;
}
