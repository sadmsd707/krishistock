import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../core/utils/product_media_helper.dart';
import '../../../core/widgets/agro_product_art.dart';
import '../../../domain/repositories/krishistock_repository.dart';

/// Amazon / Flipkart-style product card displaying studio imagery, live price,
/// live stock, verified shop name, full shop address, distance, and Reserve CTA.
class CatalogProductCard extends StatelessWidget {
  const CatalogProductCard({
    super.key,
    required this.entry,
    required this.onProductTap,
    required this.onReserveTap,
    this.isGrid = false,
  });

  final FeedEntry entry;
  final VoidCallback onProductTap;
  final VoidCallback onReserveTap;
  final bool isGrid;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final product = entry.product;
    final shop = entry.shop;
    final price = entry.inventory?.price;
    final addressText = _formatShopAddress(shop.address, shop.village);
    final badgeText = entry.post.offerBadge.isNotEmpty
        ? entry.post.offerBadge
        : l10n.subCategoryLabel(product.subCategory);

    if (isGrid) {
      return _buildGridCard(
        context: context,
        l10n: l10n,
        price: price,
        addressText: addressText,
        badgeText: badgeText,
      );
    }

    return _buildAmazonListCard(
      context: context,
      l10n: l10n,
      price: price,
      addressText: addressText,
      badgeText: badgeText,
    );
  }

  String _formatShopAddress(String address, String village) {
    final a = address.trim();
    final v = village.trim();
    if (a.isEmpty) return v;
    if (v.isEmpty || a.toLowerCase().contains(v.toLowerCase())) return a;
    return '$a, $v';
  }

  Widget _buildAmazonListCard({
    required BuildContext context,
    required AppLocalizations l10n,
    required double? price,
    required String addressText,
    required String badgeText,
  }) {
    final product = entry.product;
    final shop = entry.shop;
    final inStock = entry.liveStock > 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onProductTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Framed Studio Product Image (Amazon/Flipkart style)
              SizedBox(
                width: 118,
                child: AgroProductArt(
                  category: product.category,
                  brand: product.brand,
                  packSize: product.packSize,
                  imageAsset: ProductMediaHelper.assetForProduct(product),
                  subCategory: product.subCategory,
                  localMediaPath: entry.post.localMediaPath,
                  badgeText: badgeText,
                  height: 170,
                ),
              ),
              const SizedBox(width: 12),

              // Right: Title, Price, Stock, Verified Shop, Full Address, Reserve CTA
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2.5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lightGreen,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              l10n.subCategoryLabel(product.subCategory),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          DistanceUtils.formatKm(entry.distanceKm),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      product.displayTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.charcoal,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Price & Live Stock Row
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (price != null)
                          Text(
                            '₹${price.toStringAsFixed(0)} / ${product.unit}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: inStock
                                ? AppColors.lightGreen
                                : AppColors.errorBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            inStock
                                ? l10n.bagsAvailable(
                                    entry.liveStock,
                                    l10n.unitLabel(
                                      product.unit,
                                      count: entry.liveStock,
                                    ),
                                  )
                                : l10n.outOfStock,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: inStock
                                  ? AppColors.darkGreen
                                  : AppColors.errorRed,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Shop Name + Verified Icon + Full Street Address
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warmCream,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: AppColors.primaryGreen,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  shop.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.charcoal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 1),
                                child: Icon(
                                  Icons.location_on_outlined,
                                  size: 13,
                                  color: AppColors.mutedText,
                                ),
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  addressText,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.mutedText,
                                    height: 1.25,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 9),

                    // Actions: Compare Shops + Amber Reserve CTA
                    Row(
                      children: [
                        Flexible(
                          flex: 0,
                          child: OutlinedButton(
                            onPressed: onProductTap,
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 8,
                              ),
                              textStyle: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            child: Text(
                              l10n.shopsShort,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: inStock ? onReserveTap : null,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 40),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                            ),
                            icon: const Icon(
                              Icons.bookmark_add_outlined,
                              size: 17,
                            ),
                            label: Text(
                              l10n.reserve,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGridCard({
    required BuildContext context,
    required AppLocalizations l10n,
    required double? price,
    required String addressText,
    required String badgeText,
  }) {
    final product = entry.product;
    final shop = entry.shop;
    final inStock = entry.liveStock > 0;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onProductTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AgroProductArt(
                category: product.category,
                brand: product.brand,
                packSize: product.packSize,
                imageAsset: ProductMediaHelper.assetForProduct(product),
                subCategory: product.subCategory,
                localMediaPath: entry.post.localMediaPath,
                badgeText: badgeText,
                height: 118,
              ),
              const SizedBox(height: 8),
              Text(
                product.displayTitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.charcoal,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: price != null
                        ? Text(
                            '₹${price.toStringAsFixed(0)} / ${product.unit}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryGreen,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  Text(
                    DistanceUtils.formatKm(entry.distanceKm),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                inStock
                    ? l10n.bagsAvailable(
                        entry.liveStock,
                        l10n.unitLabel(product.unit, count: entry.liveStock),
                      )
                    : l10n.outOfStock,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: inStock ? AppColors.darkGreen : AppColors.errorRed,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    size: 13,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(
                      shop.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.charcoal,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                addressText,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.mutedText,
                  height: 1.2,
                ),
              ),
              const Spacer(),
              const SizedBox(height: 6),
              FilledButton(
                onPressed: inStock ? onReserveTap : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: Text(l10n.reserve),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
