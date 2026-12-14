import '../core/constants/app_constants.dart';
import '../core/utils/distance_utils.dart';
import '../domain/entities/inventory_item.dart';
import '../domain/entities/product.dart';
import '../domain/entities/reel_post.dart';
import '../domain/entities/shop.dart';
import '../domain/repositories/krishistock_repository.dart';

/// Shared helper used by both Mock and Firestore repositories to assemble a
/// category feed from explicit dealer posts plus live verified shop stock.
class FeedEntryBuilder {
  FeedEntryBuilder._();

  static List<FeedEntry> buildCategoryFeed({
    required ProductCategory category,
    required String subCategory,
    required double farmerLat,
    required double farmerLng,
    required Iterable<ReelPost> posts,
    required Iterable<InventoryItem> inventory,
    required Shop? Function(String shopId) getShop,
    required Product? Function(String productId) getProduct,
    required InventoryItem? Function(String shopId, String productId) findInventory,
    required int Function(String shopId, String productId) getLiveStock,
  }) {
    final normalizedSub = subCategory.trim().toLowerCase();
    final explicitEntries = <FeedEntry>[];
    final coveredPairs = <String>{};

    for (final post in posts) {
      if (post.category != category) continue;
      if (subCategory != 'all' &&
          post.subCategory.trim().toLowerCase() != normalizedSub) {
        continue;
      }
      final shop = getShop(post.shopId);
      if (shop == null || !shop.verified) continue;
      final product = getProduct(post.productId);
      if (product == null) continue;

      final inv = findInventory(shop.id, product.id);
      coveredPairs.add('${shop.id}::${product.id}');
      explicitEntries.add(
        FeedEntry(
          post: post,
          shop: shop,
          product: product,
          inventory: inv,
          liveStock: inv == null ? 0 : getLiveStock(shop.id, product.id),
          distanceKm: DistanceUtils.calculateKm(
            fromLat: farmerLat,
            fromLng: farmerLng,
            toLat: shop.latitude,
            toLng: shop.longitude,
          ),
        ),
      );
    }

    explicitEntries.sort((a, b) => b.post.createdAt.compareTo(a.post.createdAt));

    // Automatically surface priced verified inventory items that don't yet have
    // a dedicated post so new products and starter catalog stock fill every tab.
    final stockEntries = <FeedEntry>[];
    for (final inv in inventory) {
      final shop = getShop(inv.shopId);
      if (shop == null || !shop.verified) continue;
      final product = getProduct(inv.productId);
      if (product == null || product.category != category) continue;
      if (subCategory != 'all' &&
          product.subCategory.trim().toLowerCase() != normalizedSub) {
        continue;
      }
      if (coveredPairs.contains('${shop.id}::${product.id}')) continue;

      final live = getLiveStock(shop.id, product.id);
      if (live <= 0) continue;

      final syntheticPost = ReelPost(
        id: 'stock_${shop.id}_${product.id}',
        shopId: shop.id,
        productId: product.id,
        category: product.category,
        subCategory: product.subCategory,
        type: FeedPostType.newArrival,
        title: product.displayTitle,
        caption: product.description.isNotEmpty
            ? product.description
            : '${product.brand} • ${product.packSize} available now.',
        offerBadge: '₹${inv.price.toStringAsFixed(0)} / ${product.unit}',
        cropTag: product.subCategory,
        createdAt: inv.updatedAt,
        likes: 0,
      );

      stockEntries.add(
        FeedEntry(
          post: syntheticPost,
          shop: shop,
          product: product,
          inventory: inv,
          liveStock: live,
          distanceKm: DistanceUtils.calculateKm(
            fromLat: farmerLat,
            fromLng: farmerLng,
            toLat: shop.latitude,
            toLng: shop.longitude,
          ),
        ),
      );
    }

    stockEntries.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return [...explicitEntries, ...stockEntries];
  }
}
