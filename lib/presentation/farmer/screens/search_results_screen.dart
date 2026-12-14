import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/product_media_helper.dart';
import '../../../core/widgets/agro_product_art.dart';
import '../../providers/app_providers.dart';
import 'product_shops_screen.dart';

class SearchResultsScreen extends ConsumerStatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  ConsumerState<SearchResultsScreen> createState() =>
      _SearchResultsScreenState();
}

class _SearchResultsScreenState extends ConsumerState<SearchResultsScreen> {
  final TextEditingController _queryCtrl = TextEditingController();
  String _query = '';

  static const _quickTags = [
    'Urea',
    'Confidor',
    'DAP',
    'Soybean',
    'Roundup',
    'Cotton',
    'Amistar',
  ];

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final session = ref.watch(sessionProvider);

    final results = repo.searchProducts(_query);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 14),
          child: TextField(
            controller: _queryCtrl,
            autofocus: true,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: l10n.searchByNeed,
              filled: true,
              fillColor: AppColors.scaffoldBg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.primaryGreen,
              ),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _queryCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: AppColors.cardBg,
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _quickTags.map((tag) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      backgroundColor: AppColors.lightGreen,
                      label: Text(tag),
                      onPressed: () {
                        _queryCtrl.text = tag;
                        setState(() => _query = tag);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
              itemCount: results.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final product = results[index];
                final offers = repo.getOffersForProduct(
                  productId: product.id,
                  farmerLat: session.latitude,
                  farmerLng: session.longitude,
                );
                final inStockShops = offers.where((o) => o.liveStock > 0).length;
                final lowestPrice = offers.isEmpty
                    ? null
                    : offers
                          .map((o) => o.inventory.price)
                          .reduce((a, b) => a < b ? a : b);

                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: AgroProductArt(
                      category: product.category,
                      brand: product.brand,
                      packSize: product.packSize,
                      imageAsset: ProductMediaHelper.assetForProduct(product),
                      subCategory: product.subCategory,
                      compact: true,
                    ),
                    title: Text(
                      product.displayTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.charcoal,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 3),
                        Text(
                          '${l10n.categoryLabel(product.category)} • ${l10n.subCategoryLabel(product.subCategory)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.mutedText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          lowestPrice != null
                              ? 'From ₹${lowestPrice.toStringAsFixed(0)}/${product.unit} • $inStockShops verified shops'
                              : '$inStockShops verified shops',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ],
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 16,
                      color: AppColors.primaryGreen,
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ProductShopsScreen(productId: product.id),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
