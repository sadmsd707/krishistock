import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../domain/repositories/krishistock_repository.dart';
import '../../providers/app_providers.dart';
import '../screens/product_shops_screen.dart';
import '../screens/shop_detail_hold_screen.dart';
import '../widgets/catalog_product_card.dart';
import '../widgets/story_subcategory_row.dart';

enum _CatalogSort { nearest, lowestPrice }

class CategoryFeedTab extends ConsumerStatefulWidget {
  const CategoryFeedTab({super.key, required this.category});

  final ProductCategory category;

  @override
  ConsumerState<CategoryFeedTab> createState() => _CategoryFeedTabState();
}

class _CategoryFeedTabState extends ConsumerState<CategoryFeedTab> {
  _CatalogSort _sort = _CatalogSort.nearest;
  bool _inStockOnly = false;
  bool _isGrid = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final session = ref.watch(sessionProvider);
    final selectedSub = ref.watch(selectedSubCategoryProvider(widget.category));

    var entries = repo.getFeedForCategory(
      category: widget.category,
      subCategory: selectedSub,
      farmerLat: session.latitude,
      farmerLng: session.longitude,
    );

    if (_inStockOnly) {
      entries = entries.where((e) => e.liveStock > 0).toList();
    } else {
      entries = entries.toList();
    }

    if (_sort == _CatalogSort.lowestPrice) {
      entries.sort((a, b) {
        final pa = a.inventory?.price ?? double.infinity;
        final pb = b.inventory?.price ?? double.infinity;
        final cmp = pa.compareTo(pb);
        return cmp != 0 ? cmp : a.distanceKm.compareTo(b.distanceKm);
      });
    } else {
      entries.sort((a, b) {
        final distCmp = a.distanceKm.compareTo(b.distanceKm);
        if (distCmp != 0) return distCmp;
        final ta = a.inventory?.updatedAt ?? a.post.createdAt;
        final tb = b.inventory?.updatedAt ?? b.post.createdAt;
        return tb.compareTo(ta);
      });
    }

    void openProductShops(FeedEntry entry) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProductShopsScreen(productId: entry.product.id),
        ),
      );
    }

    void openReserve(FeedEntry entry) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ShopDetailHoldScreen(
            shopId: entry.shop.id,
            initialProductId: entry.product.id,
          ),
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: StorySubcategoryRow(
            category: widget.category,
            selectedSubCategory: selectedSub,
            onSelected: (sub) {
              ref
                  .read(selectedSubCategoryProvider(widget.category).notifier)
                  .state = sub;
            },
          ),
        ),
        const SliverToBoxAdapter(
          child: Divider(height: 1, color: AppColors.divider),
        ),

        // Amazon / Flipkart Sort, Filter & List/Grid Switcher Bar
        SliverToBoxAdapter(
          child: Container(
            color: AppColors.cardBg,
            padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Text(
                          '${entries.length}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(l10n.filterNearest),
                          selected: _sort == _CatalogSort.nearest,
                          onSelected: (_) =>
                              setState(() => _sort = _CatalogSort.nearest),
                        ),
                        const SizedBox(width: 6),
                        ChoiceChip(
                          label: Text(l10n.filterLowestPrice),
                          selected: _sort == _CatalogSort.lowestPrice,
                          onSelected: (_) =>
                              setState(() => _sort = _CatalogSort.lowestPrice),
                        ),
                        const SizedBox(width: 6),
                        FilterChip(
                          label: Text(l10n.filterInStockOnly),
                          selected: _inStockOnly,
                          onSelected: (v) => setState(() => _inStockOnly = v),
                        ),
                      ],
                    ),
                  ),
                ),
                IconButton(
                  tooltip: _isGrid ? 'List View' : 'Grid View',
                  onPressed: () => setState(() => _isGrid = !_isGrid),
                  icon: Icon(
                    _isGrid
                        ? Icons.view_agenda_outlined
                        : Icons.grid_view_rounded,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: Divider(height: 1, color: AppColors.divider),
        ),

        if (entries.isEmpty)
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
                      '${l10n.categoryLabel(widget.category)} • ${l10n.subCategoryLabel(selectedSub)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        ref
                            .read(
                              selectedSubCategoryProvider(widget.category)
                                  .notifier,
                            )
                            .state = 'all';
                        if (_inStockOnly) {
                          setState(() => _inStockOnly = false);
                        }
                      },
                      child: Text(l10n.all),
                    ),
                  ],
                ),
              ),
            ),
          )
        else if (_isGrid)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                mainAxisExtent: 344,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final entry = entries[index];
                  return CatalogProductCard(
                    entry: entry,
                    isGrid: true,
                    onProductTap: () => openProductShops(entry),
                    onReserveTap: () => openReserve(entry),
                  );
                },
                childCount: entries.length,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
            sliver: SliverList.separated(
              itemCount: entries.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return CatalogProductCard(
                  entry: entry,
                  isGrid: false,
                  onProductTap: () => openProductShops(entry),
                  onReserveTap: () => openReserve(entry),
                );
              },
            ),
          ),
      ],
    );
  }
}
