import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../core/utils/product_media_helper.dart';
import '../../../core/utils/time_utils.dart';
import '../../../core/widgets/agro_product_art.dart';
import '../../../core/widgets/stock_status_chip.dart';
import '../../../core/widgets/verified_badge.dart';
import '../../providers/app_providers.dart';
import 'shop_detail_hold_screen.dart';

enum _ShopSortFilter { nearest, lowestPrice }

class ProductShopsScreen extends ConsumerStatefulWidget {
  const ProductShopsScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductShopsScreen> createState() => _ProductShopsScreenState();
}

class _ProductShopsScreenState extends ConsumerState<ProductShopsScreen> {
  _ShopSortFilter _sort = _ShopSortFilter.nearest;
  bool _inStockOnly = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final session = ref.watch(sessionProvider);

    final product = repo.getProductById(widget.productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Product not found')),
      );
    }

    var offers = repo.getOffersForProduct(
      productId: product.id,
      farmerLat: session.latitude,
      farmerLng: session.longitude,
    );

    if (_inStockOnly) {
      offers = offers.where((o) => o.liveStock > 0).toList();
    }

    offers = [...offers];
    if (_sort == _ShopSortFilter.lowestPrice) {
      offers.sort((a, b) => a.inventory.price.compareTo(b.inventory.price));
    } else {
      offers.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text(product.name),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
        children: [
          // Product Overview Banner
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  AgroProductArt(
                    category: product.category,
                    brand: product.brand,
                    packSize: product.packSize,
                    imageAsset: ProductMediaHelper.assetForProduct(product),
                    subCategory: product.subCategory,
                    compact: true,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.displayTitle,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.charcoal,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          product.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.mutedText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            product.usageTip,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Filters: Nearest | Lowest Price | In-Stock Only
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: Text(l10n.filterNearest),
                  selected: _sort == _ShopSortFilter.nearest,
                  onSelected: (_) =>
                      setState(() => _sort = _ShopSortFilter.nearest),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(l10n.filterLowestPrice),
                  selected: _sort == _ShopSortFilter.lowestPrice,
                  onSelected: (_) =>
                      setState(() => _sort = _ShopSortFilter.lowestPrice),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text(l10n.filterInStockOnly),
                  selected: _inStockOnly,
                  onSelected: (val) => setState(() => _inStockOnly = val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),
          Text(
            '${l10n.shopsSellingThis} (${offers.length})',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 10),

          if (offers.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 40,
                      color: AppColors.mutedText,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.outOfStock,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            )
          else
            ...offers.map((offer) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    offer.shop.name,
                                    style: const TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.charcoal,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  const VerifiedBadge(
                                    isLicenseLabel: true,
                                    compact: true,
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '₹${offer.inventory.price.toStringAsFixed(0)}/${product.unit}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primaryGreen,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DistanceUtils.formatKm(offer.distanceKm),
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.amberDark,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            StockStatusChip(
                              liveStock: offer.liveStock,
                              unit: product.unit,
                            ),
                            Text(
                              TimeUtils.formatUpdatedAgo(
                                offer.inventory.updatedAt,
                                l10n,
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: offer.liveStock > 0
                                ? () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ShopDetailHoldScreen(
                                          shopId: offer.shop.id,
                                          initialProductId: product.id,
                                        ),
                                      ),
                                    );
                                  }
                                : null,
                            icon: const Icon(Icons.bookmark_add_outlined),
                            label: Text(
                              offer.liveStock > 0
                                  ? l10n.reserveNow
                                  : l10n.outOfStock,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
