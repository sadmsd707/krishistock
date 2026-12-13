// Copyright (c) 2026 Shivshambhu Enterprises. All Rights Reserved.

import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../entities/app_user.dart';
import '../entities/inventory_item.dart';
import '../entities/product.dart';
import '../entities/reel_post.dart';
import '../entities/reservation.dart';
import '../entities/shop.dart';

class ProductShopOffer {
  const ProductShopOffer({
    required this.shop,
    required this.product,
    required this.inventory,
    required this.liveStock,
    required this.distanceKm,
  });

  final Shop shop;
  final Product product;
  final InventoryItem inventory;
  final int liveStock;
  final double distanceKm;
}

class FeedEntry {
  const FeedEntry({
    required this.post,
    required this.shop,
    required this.product,
    required this.inventory,
    required this.liveStock,
    required this.distanceKm,
  });

  final ReelPost post;
  final Shop shop;
  final Product product;
  final InventoryItem? inventory;
  final int liveStock;
  final double distanceKm;
}

class ReservationResult {
  const ReservationResult({
    required this.reservation,
    required this.notificationMessage,
  });

  final Reservation reservation;
  final String notificationMessage;
}

class OtpDispatchResult {
  const OtpDispatchResult({
    this.verificationId,
    this.autoVerified = false,
    this.autoOtpCode,
  });

  final String? verificationId;
  final bool autoVerified;
  final String? autoOtpCode;
}

abstract class KrishistockRepository extends ChangeNotifier {
  Future<OtpDispatchResult> sendPhoneOtp({required String phone});

  Future<AppUser> verifyPhoneOtp({
    required String phone,
    required String otpCode,
    String? verificationId,
    required UserMode mode,
    String? name,
    String? village,
    double? latitude,
    double? longitude,
  });

  Future<AppUser> signInWithPhone({
    required String phone,
    required UserMode mode,
    String? name,
    String? village,
    double? latitude,
    double? longitude,
  });

  Future<AppUser> continueAsGuest({
    required double latitude,
    required double longitude,
    required String village,
  });

  Future<void> updateUserProfile(AppUser user);

  Future<void> logout();

  List<Shop> getVerifiedShops();

  Shop? getShopById(String shopId);

  List<Product> getAllProducts();

  Product? getProductById(String productId);

  Product? findProductByBarcode(String barcode);

  List<ProductShopOffer> getOffersForProduct({
    required String productId,
    required double farmerLat,
    required double farmerLng,
  });

  List<ProductShopOffer> getInventoryForShop({
    required String shopId,
    required double farmerLat,
    required double farmerLng,
  });

  List<FeedEntry> getFeedForCategory({
    required ProductCategory category,
    required String subCategory,
    required double farmerLat,
    required double farmerLng,
  });

  List<FeedEntry> getAllReels({
    required double farmerLat,
    required double farmerLng,
  });

  List<Product> searchProducts(String query);

  int getLiveStock(String shopId, String productId);

  Future<ReservationResult> createReservation({
    required AppUser farmer,
    required String shopId,
    required String productId,
    required int qty,
  });

  Future<void> cancelReservation(String reservationId);

  Future<void> handoverReservation({
    required String reservationId,
    required String enteredCode,
  });

  List<Reservation> getReservationsForFarmer(String farmerId);

  List<Reservation> getReservationsForShop(String shopId);

  void toggleLikePost(String postId);

  // Seller operations
  Future<void> updateStockDelta({
    required String shopId,
    required String productId,
    required int delta,
  });

  Future<void> updatePrice({
    required String shopId,
    required String productId,
    required double newPrice,
  });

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
  });

  Future<void> addStockByBarcode({
    required String shopId,
    required String barcode,
    required int addedQty,
  });

  Future<ReelPost> createShopPost({
    required String shopId,
    required String productId,
    required FeedPostType type,
    required String title,
    required String caption,
    required String offerBadge,
    String? localMediaPath,
  });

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
  });

  Future<void> setShopVerifiedFlag({
    required String shopId,
    required bool verified,
  });

  Future<void> seedStarterCatalogForShop(String shopId);

  void expireStaleReservations();
}
