import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../core/utils/product_media_helper.dart';
import '../../../core/utils/time_utils.dart';
import '../../../core/widgets/agro_product_art.dart';
import '../../../core/widgets/stock_status_chip.dart';
import '../../../core/widgets/verified_badge.dart';
import '../../../domain/repositories/krishistock_repository.dart';

class FeedPostCard extends StatelessWidget {
  const FeedPostCard({
    super.key,
    required this.entry,
    required this.onProductTap,
    required this.onReserveTap,
    required this.onLikeTap,
  });

  final FeedEntry entry;
  final VoidCallback onProductTap;
  final VoidCallback onReserveTap;
  final VoidCallback onLikeTap;

  String _postTypeLabel(AppLocalizations l10n, FeedPostType type) {
    switch (type) {
      case FeedPostType.offer:
        return l10n.shopOffer;
      case FeedPostType.newArrival:
        return l10n.newArrival;
      case FeedPostType.farmingTip:
        return l10n.farmingTip;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final post = entry.post;
    final shop = entry.shop;
    final product = entry.product;
    final price = entry.inventory?.price;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Shop Avatar + Shop Name + Verified Dealer Badge + Distance
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.lightGreen,
                  child: Text(
                    shop.name[0].toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        shop.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.charcoal,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const VerifiedBadge(compact: true),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.near_me_outlined,
                                size: 13,
                                color: AppColors.mutedText,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                DistanceUtils.formatKm(entry.distanceKm),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            entry.inventory != null
                                ? TimeUtils.formatUpdatedAgo(
                                    entry.inventory!.updatedAt,
                                    l10n,
                                  )
                                : TimeUtils.formatUpdatedAgo(
                                    post.createdAt,
                                    l10n,
                                  ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.mutedText,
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

          // Visual Media (tapping opens Product & Shops List)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: InkWell(
              onTap: onProductTap,
              borderRadius: BorderRadius.circular(16),
              child: AgroProductArt(
                category: product.category,
                brand: product.brand,
                packSize: product.packSize,
                imageAsset: ProductMediaHelper.assetForProduct(product),
                subCategory: product.subCategory,
                localMediaPath: post.localMediaPath,
                badgeText: post.offerBadge.isNotEmpty
                    ? post.offerBadge
                    : _postTypeLabel(l10n, post.type),
                height: 184,
              ),
            ),
          ),

          // Body + Price + Stock + Reserve CTA
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: post.type == FeedPostType.offer
                            ? AppColors.amberLight
                            : AppColors.lightGreen,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _postTypeLabel(l10n, post.type),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: post.type == FeedPostType.offer
                              ? AppColors.amberDark
                              : AppColors.primaryGreen,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        post.cropTag,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.mutedText,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: onLikeTap,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              post.isLiked
                                  ? Icons.thumb_up_alt_rounded
                                  : Icons.thumb_up_off_alt_rounded,
                              size: 18,
                              color: post.isLiked
                                  ? AppColors.amberDark
                                  : AppColors.mutedText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${post.likes}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.mutedText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: onProductTap,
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
                        post.caption,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.mutedText,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                StockStatusChip(
                  liveStock: entry.liveStock,
                  unit: product.unit,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: price != null
                          ? Text(
                              '₹${price.toStringAsFixed(0)} / ${product.unit}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryGreen,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: entry.liveStock > 0 ? onReserveTap : null,
                      icon: const Icon(Icons.bookmark_add_outlined, size: 19),
                      label: Text(l10n.reserve),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
