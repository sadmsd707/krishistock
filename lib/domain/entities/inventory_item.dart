import 'product.dart';

class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.shopId,
    required this.productId,
    required this.totalStock,
    required this.price,
    required this.updatedAt,
  });

  final String id;
  final String shopId;
  final String productId;

  /// Physical total stock in shop before subtracting active holds.
  final int totalStock;
  final double price;
  final DateTime updatedAt;

  InventoryItem copyWith({
    String? id,
    String? shopId,
    String? productId,
    int? totalStock,
    double? price,
    DateTime? updatedAt,
  }) {
    return InventoryItem(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      productId: productId ?? this.productId,
      totalStock: totalStock ?? this.totalStock,
      price: price ?? this.price,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ShopInventoryView {
  const ShopInventoryView({
    required this.inventory,
    required this.product,
    required this.activeHeldQty,
  });

  final InventoryItem inventory;
  final Product product;
  final int activeHeldQty;

  /// Business logic: Live stock = total stock minus sum of active holds.
  int get liveStock => (inventory.totalStock - activeHeldQty).clamp(0, 999999);
}
