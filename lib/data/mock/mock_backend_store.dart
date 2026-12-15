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
import 'mock_seed_data.dart';

/// Reactive, atomic in-memory data store that powers both Farmer and Seller
/// apps before Firebase is connected. Changes made in Seller mode reflect
/// immediately in Farmer mode and vice versa.
class MockBackendStore extends KrishistockRepository {
  MockBackendStore() {
    final now = DateTime.now();
    for (final s in MockSeedData.buildShops()) {
      _shops[s.id] = s;
    }
    for (final p in MockSeedData.buildProducts()) {
      _products[p.id] = p;
    }
    for (final i in MockSeedData.buildInventory(now)) {
      _inventory[i.id] = i;
    }
    for (final r in MockSeedData.buildReservations(now)) {
      _reservations[r.id] = r;
    }
    _posts.addAll(MockSeedData.buildPosts(now));
    final loc = AppConstants.presetLocations.first;
    _farmerAccounts['suresh'] = _MockFarmerAccount(
      user: AppUser(
        id: 'farmer_demo',
        username: 'suresh',
        name: 'Suresh Deshpande',
        phone: '9876543210',
        village: loc.name,
        latitude: loc.latitude,
        longitude: loc.longitude,
        mode: UserMode.farmer,
      ),
      password: r'farmer123',
    );
  }

  final Map<String, _MockFarmerAccount> _farmerAccounts = {};
  final Map<String, Shop> _shops = {};
  final Map<String, Product> _products = {};
  final Map<String, InventoryItem> _inventory = {};
  final Map<String, Reservation> _reservations = {};
  final List<ReelPost> _posts = [];
  final List<String> _sellerNotificationLog = [];

  int _idCounter = 100;
  String _nextId(String prefix) => '${prefix}_${++_idCounter}';

  List<String> get sellerNotificationLog =>
      List.unmodifiable(_sellerNotificationLog);

  @override
  void expireStaleReservations() {
    final now = DateTime.now();
    var changed = false;
    for (final entry in _reservations.entries.toList()) {
      final res = entry.value;
      if (res.status == ReservationStatus.active && now.isAfter(res.validTill)) {
        _reservations[entry.key] = res.copyWith(status: ReservationStatus.expired);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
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
    final account = _farmerAccounts[clean];
    if (account == null || account.password != password) {
      throw StateError('Incorrect username or password.');
    }
    final updated = account.user.copyWith(
      village: village ?? account.user.village,
      latitude: latitude ?? account.user.latitude,
      longitude: longitude ?? account.user.longitude,
    );
    _farmerAccounts[clean] = _MockFarmerAccount(
      user: updated,
      password: account.password,
    );
    return updated;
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
    if (_farmerAccounts.containsKey(clean)) {
      throw StateError('This username is already taken. Please login instead.');
    }

    final user = AppUser(
      id: 'farmer_$clean',
      username: clean,
      name: name.trim(),
      phone: cleanPhone,
      village: village.trim(),
      latitude: latitude,
      longitude: longitude,
      mode: UserMode.farmer,
      isGuest: false,
    );
    _farmerAccounts[clean] = _MockFarmerAccount(user: user, password: password);
    return user;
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
    const shopId = 'shop_raut';
    final shop = _shops[shopId]!;
    return AppUser(
      id: 'seller_shivshambhu',
      username: 'shivshambhu',
      name: AppConstants.shopkeeperUsername,
      phone: shop.phone,
      village: village ?? shop.village,
      latitude: latitude ?? shop.latitude,
      longitude: longitude ?? shop.longitude,
      mode: UserMode.seller,
      isGuest: false,
      ownedShopId: shopId,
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
    notifyListeners();
  }

  @override
  Future<void> logout() async {
    notifyListeners();
  }

  /// Only verified shops are visible to farmers.
  @override
  List<Shop> getVerifiedShops() {
    return _shops.values.where((s) => s.verified).toList(growable: false);
  }

  @override
  Shop? getShopById(String shopId) => _shops[shopId];

  @override
  List<Product> getAllProducts() => _products.values.toList(growable: false);

  @override
  Product? getProductById(String productId) => _products[productId];

  @override
  Product? findProductByBarcode(String barcode) {
    final trimmed = barcode.trim();
    return _products.values.where((p) => p.barcode == trimmed).firstOrNull;
  }

  int _activeHeldQty(String shopId, String productId) {
    final now = DateTime.now();
    var held = 0;
    for (final res in _reservations.values) {
      if (res.shopId == shopId &&
          res.productId == productId &&
          res.effectiveStatus(now) == ReservationStatus.active) {
        held += res.qty;
      }
    }
    return held;
  }

  @override
  int getLiveStock(String shopId, String productId) {
    final item = _inventory.values
        .where((i) => i.shopId == shopId && i.productId == productId)
        .firstOrNull;
    if (item == null) return 0;
    final held = _activeHeldQty(shopId, productId);
    return (item.totalStock - held).clamp(0, 999999);
  }

  InventoryItem? _findInventory(String shopId, String productId) {
    return _inventory.values
        .where((i) => i.shopId == shopId && i.productId == productId)
        .firstOrNull;
  }

  @override
  List<ProductShopOffer> getOffersForProduct({
    required String productId,
    required double farmerLat,
    required double farmerLng,
  }) {
    final product = _products[productId];
    if (product == null) return const [];

    final offers = <ProductShopOffer>[];
    for (final inv in _inventory.values) {
      if (inv.productId != productId) continue;
      final shop = _shops[inv.shopId];
      // Business rule: only verified shops are shown to farmers
      if (shop == null || !shop.verified) continue;

      final distKm = DistanceUtils.calculateKm(
        fromLat: farmerLat,
        fromLng: farmerLng,
        toLat: shop.latitude,
        toLng: shop.longitude,
      );
      final live = getLiveStock(shop.id, productId);
      offers.add(
        ProductShopOffer(
          shop: shop,
          product: product,
          inventory: inv,
          liveStock: live,
          distanceKm: distKm,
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
    final shop = _shops[shopId];
    if (shop == null) return const [];
    final distKm = DistanceUtils.calculateKm(
      fromLat: farmerLat,
      fromLng: farmerLng,
      toLat: shop.latitude,
      toLng: shop.longitude,
    );

    final list = <ProductShopOffer>[];
    for (final inv in _inventory.values) {
      if (inv.shopId != shopId) continue;
      final product = _products[inv.productId];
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
      posts: _posts,
      inventory: _inventory.values,
      getShop: (id) => _shops[id],
      getProduct: (id) => _products[id],
      findInventory: _findInventory,
      getLiveStock: getLiveStock,
    );
  }

  @override
  List<Product> searchProducts(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return getAllProducts();
    return _products.values.where((p) {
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
    expireStaleReservations();
    if (qty <= 0) {
      throw StateError('Quantity must be at least 1.');
    }

    final shop = _shops[shopId];
    if (shop == null || !shop.verified) {
      throw StateError('Selected shop is not verified or unavailable.');
    }

    final inv = _findInventory(shopId, productId);
    final product = _products[productId];
    if (inv == null || product == null) {
      throw StateError('Product is not stocked at this shop.');
    }

    // Atomic check in single-threaded Dart isolate before write
    final currentLive = getLiveStock(shopId, productId);
    if (qty > currentLive) {
      throw StateError(
        'Only $currentLive ${product.unit} available in live stock.',
      );
    }

    final now = DateTime.now();
    final validTill = now.add(AppConstants.holdDuration);
    final code = CodeGenerator.generate4DigitCode();

    final reservation = Reservation(
      id: _nextId('res'),
      farmerId: farmer.id,
      farmerName: farmer.name,
      farmerPhone: farmer.phone,
      shopId: shopId,
      productId: productId,
      qty: qty,
      unitPrice: inv.price,
      code: code,
      status: ReservationStatus.active,
      createdAt: now,
      validTill: validTill,
    );

    _reservations[reservation.id] = reservation;
    final alertMsg =
        'SMS/Push sent to ${shop.name} (${shop.phone}): ${farmer.name} reserved $qty ${product.unit} of ${product.name}. Code: $code';
    _sellerNotificationLog.insert(0, alertMsg);
    notifyListeners();

    return ReservationResult(
      reservation: reservation,
      notificationMessage: alertMsg,
    );
  }

  @override
  Future<void> cancelReservation(String reservationId) async {
    final res = _reservations[reservationId];
    if (res == null) return;
    if (res.status != ReservationStatus.active) return;
    _reservations[reservationId] = res.copyWith(
      status: ReservationStatus.cancelled,
    );
    notifyListeners();
  }

  @override
  Future<void> handoverReservation({
    required String reservationId,
    required String enteredCode,
  }) async {
    expireStaleReservations();
    final res = _reservations[reservationId];
    if (res == null) {
      throw StateError('Reservation not found.');
    }
    if (res.status != ReservationStatus.active) {
      throw StateError('Reservation is no longer active.');
    }
    if (res.code != enteredCode.trim()) {
      throw ArgumentError('Invalid booking code');
    }

    // Mark completed and permanently deduct handed-over bags from totalStock.
    // Because active holds drop by res.qty and totalStock drops by res.qty,
    // liveStock = totalStock - activeHolds remains exact!
    final inv = _findInventory(res.shopId, res.productId);
    if (inv != null) {
      final newTotal = (inv.totalStock - res.qty).clamp(0, 999999);
      _inventory[inv.id] = inv.copyWith(
        totalStock: newTotal,
        updatedAt: DateTime.now(),
      );
    }
    _reservations[reservationId] = res.copyWith(
      status: ReservationStatus.completed,
    );
    notifyListeners();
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
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx == -1) return;
    final post = _posts[idx];
    final nextLiked = !post.isLiked;
    _posts[idx] = post.copyWith(
      isLiked: nextLiked,
      likes: nextLiked ? post.likes + 1 : (post.likes - 1).clamp(0, 999999),
    );
    notifyListeners();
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
    // Keep totalStock >= active held stock so active farmer reservations stay intact.
    final nextTotal = (inv.totalStock + delta).clamp(held, 999999);
    _inventory[inv.id] = inv.copyWith(
      totalStock: nextTotal,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  @override
  Future<void> updatePrice({
    required String shopId,
    required String productId,
    required double newPrice,
  }) async {
    final inv = _findInventory(shopId, productId);
    if (inv == null || newPrice <= 0) return;
    _inventory[inv.id] = inv.copyWith(
      price: newPrice,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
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
    final product = existing ??
        Product(
          id: _nextId('prod'),
          name: name.trim(),
          brand: brand.trim().isEmpty ? 'KrishiBrand' : brand.trim(),
          category: category,
          subCategory: subCategory,
          packSize: packSize.trim().isEmpty ? '1 unit' : packSize.trim(),
          unit: unit.trim().isEmpty ? 'bag' : unit.trim(),
          barcode: barcode.trim().isEmpty
              ? '89012345${10000 + _idCounter}'
              : barcode.trim(),
          description: description.trim().isEmpty
              ? 'Quality agro input stocked at verified dealer.'
              : description.trim(),
          usageTip: 'Follow label dosage and crop advisor recommendations.',
          imageAssetTag: ProductMediaHelper.assetForCategoryAndSub(
            category,
            subCategory,
          ),
        );

    _products[product.id] = product;
    final invExisting = _findInventory(shopId, product.id);
    if (invExisting != null) {
      _inventory[invExisting.id] = invExisting.copyWith(
        totalStock: invExisting.totalStock + initialStock,
        price: price,
        updatedAt: DateTime.now(),
      );
    } else {
      final invId = _nextId('inv');
      _inventory[invId] = InventoryItem(
        id: invId,
        shopId: shopId,
        productId: product.id,
        totalStock: initialStock,
        price: price,
        updatedAt: DateTime.now(),
      );
    }
    notifyListeners();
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
    final inv = _findInventory(shopId, product.id);
    if (inv != null) {
      _inventory[inv.id] = inv.copyWith(
        totalStock: inv.totalStock + addedQty,
        updatedAt: DateTime.now(),
      );
    } else {
      final invId = _nextId('inv');
      _inventory[invId] = InventoryItem(
        id: invId,
        shopId: shopId,
        productId: product.id,
        totalStock: addedQty,
        price: 350,
        updatedAt: DateTime.now(),
      );
    }
    notifyListeners();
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
    if (product == null) {
      throw StateError('Selected product not found.');
    }
    final post = ReelPost(
      id: _nextId('post'),
      shopId: shopId,
      productId: productId,
      category: product.category,
      subCategory: product.subCategory,
      type: type,
      title: title.trim(),
      caption: caption.trim(),
      offerBadge: offerBadge.trim().isEmpty ? 'Dealer Post' : offerBadge.trim(),
      cropTag: product.subCategory,
      createdAt: DateTime.now(),
      likes: 1,
      localMediaPath: localMediaPath,
      videoScriptSteps: [
        title.trim(),
        caption.trim(),
        'Tap View shop to reserve stock before visiting!',
      ],
    );
    _posts.insert(0, post);
    notifyListeners();
    return post;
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
    final existing = _shops[shopId];
    if (existing == null) return;
    _shops[shopId] = existing.copyWith(
      name: shopName.trim(),
      ownerName: ownerName.trim(),
      village: village.trim(),
      timingsLabel: timingsLabel.trim(),
      licenseNo: licenseNo.trim(),
      gstNo: gstNo.trim(),
      licenseDocPath: licenseDocPath ?? existing.licenseDocPath,
      gstDocPath: gstDocPath ?? existing.gstDocPath,
    );
    notifyListeners();
  }

  @override
  Future<void> setShopVerifiedFlag({
    required String shopId,
    required bool verified,
  }) async {
    final existing = _shops[shopId];
    if (existing == null) return;
    _shops[shopId] = existing.copyWith(verified: verified);
    notifyListeners();
  }

  @override
  Future<void> seedStarterCatalogForShop(String shopId) async {
    // Mock store already starts pre-populated with realistic seed data.
  }
}

class _MockFarmerAccount {
  const _MockFarmerAccount({required this.user, required this.password});

  final AppUser user;
  final String password;
}
