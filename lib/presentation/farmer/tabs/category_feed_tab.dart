import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../screens/product_shops_screen.dart';
import '../screens/shop_detail_hold_screen.dart';
import '../widgets/feed_post_card.dart';
import '../widgets/story_subcategory_row.dart';

class CategoryFeedTab extends ConsumerWidget {
  const CategoryFeedTab({super.key, required this.category});

  final ProductCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final session = ref.watch(sessionProvider);
    final selectedSub = ref.watch(selectedSubCategoryProvider(category));

    final feedEntries = repo.getFeedForCategory(
      category: category,
      subCategory: selectedSub,
      farmerLat: session.latitude,
      farmerLng: session.longitude,
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: StorySubcategoryRow(
            category: category,
            selectedSubCategory: selectedSub,
            onSelected: (sub) {
              ref.read(selectedSubCategoryProvider(category).notifier).state =
                  sub;
            },
          ),
        ),
        const SliverToBoxAdapter(
          child: Divider(height: 1, color: AppColors.divider),
        ),
        if (feedEntries.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.eco_outlined,
                      size: 48,
                      color: AppColors.primaryGreen,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${l10n.categoryLabel(category)} • ${l10n.subCategoryLabel(selectedSub)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        ref
                                .read(
                                  selectedSubCategoryProvider(category)
                                      .notifier,
                                )
                                .state =
                            'all';
                      },
                      child: Text(l10n.all),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
            sliver: SliverList.separated(
              itemCount: feedEntries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final entry = feedEntries[index];
                return FeedPostCard(
                  entry: entry,
                  onLikeTap: () => repo.toggleLikePost(entry.post.id),
                  onProductTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ProductShopsScreen(productId: entry.product.id),
                      ),
                    );
                  },
                  onReserveTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ShopDetailHoldScreen(
                          shopId: entry.shop.id,
                          initialProductId: entry.product.id,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}
