import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../utils/product_media_helper.dart';

/// Displays real studio product imagery (with crisp local asset & optional
/// dealer photo support) using pure leaf-green, cream, and warm-amber styling
/// and a safe vector fallback.
class AgroProductArt extends StatelessWidget {
  const AgroProductArt({
    super.key,
    required this.category,
    required this.brand,
    required this.packSize,
    this.imageAsset,
    this.subCategory = '',
    this.localMediaPath,
    this.badgeText,
    this.height = 180,
    this.compact = false,
  });

  final ProductCategory category;
  final String brand;
  final String packSize;
  final String? imageAsset;
  final String subCategory;
  final String? localMediaPath;
  final String? badgeText;
  final double height;
  final bool compact;

  IconData get _categoryIcon {
    switch (category) {
      case ProductCategory.seed:
        return Icons.eco_rounded;
      case ProductCategory.fertilizer:
        return Icons.grass_rounded;
      case ProductCategory.pesticide:
        return Icons.bug_report_rounded;
      case ProductCategory.herbicide:
        return Icons.yard_rounded;
    }
  }

  Color get _accentBg {
    switch (category) {
      case ProductCategory.seed:
        return const Color(0xFFE8F5E9);
      case ProductCategory.fertilizer:
        return const Color(0xFFF1F8E9);
      case ProductCategory.pesticide:
        return const Color(0xFFFFF8E1);
      case ProductCategory.herbicide:
        return const Color(0xFFEDF7ED);
    }
  }

  Color get _bagColor {
    switch (category) {
      case ProductCategory.seed:
        return AppColors.primaryGreen;
      case ProductCategory.fertilizer:
        return const Color(0xFF33691E);
      case ProductCategory.pesticide:
        return AppColors.amberDark;
      case ProductCategory.herbicide:
        return AppColors.darkGreen;
    }
  }

  Widget _buildPhotoOrFallback(Widget fallback) {
    final media = localMediaPath?.trim() ?? '';
    if (media.startsWith('http://') || media.startsWith('https://')) {
      return Image.network(
        media,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _buildBundledAsset(fallback),
      );
    }
    if (media.isNotEmpty && !media.startsWith('assets/') && !kIsWeb) {
      final file = File(media);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (_, __, ___) => _buildBundledAsset(fallback),
        );
      }
    }
    return _buildBundledAsset(fallback);
  }

  Widget _buildBundledAsset(Widget fallback) {
    final resolvedAsset = (imageAsset != null && imageAsset!.startsWith('assets/'))
        ? imageAsset!
        : ProductMediaHelper.assetForCategoryAndSub(category, subCategory);

    return Image.asset(
      resolvedAsset,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (compact) {
      final fallback = Stack(
        alignment: Alignment.center,
        children: [
          Icon(_categoryIcon, size: 30, color: _bagColor),
        ],
      );
      return Container(
        width: 68,
        height: 68,
        decoration: BoxDecoration(
          color: _accentBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildPhotoOrFallback(fallback),
              Positioned(
                left: 3,
                right: 3,
                bottom: 3,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    packSize,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: _bagColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final vectorFallback = _VectorFallbackArt(
      accentBg: _accentBg,
      bagColor: _bagColor,
      categoryIcon: _categoryIcon,
      brand: brand,
      packSize: packSize,
    );

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: _accentBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildPhotoOrFallback(vectorFallback),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      AppColors.charcoal.withValues(alpha: 0.05),
                      AppColors.charcoal.withValues(alpha: 0.45),
                    ],
                  ),
                ),
              ),
            ),
            if (badgeText != null && badgeText!.isNotEmpty)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    badgeText!,
                    style: const TextStyle(
                      color: AppColors.charcoal,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: AppColors.cardBg.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      brand.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _bagColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      packSize,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VectorFallbackArt extends StatelessWidget {
  const _VectorFallbackArt({
    required this.accentBg,
    required this.bagColor,
    required this.categoryIcon,
    required this.brand,
    required this.packSize,
  });

  final Color accentBg;
  final Color bagColor;
  final IconData categoryIcon;
  final String brand;
  final String packSize;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          right: -18,
          bottom: -18,
          child: Icon(
            categoryIcon,
            size: 130,
            color: bagColor.withValues(alpha: 0.08),
          ),
        ),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: bagColor.withValues(alpha: 0.3), width: 2),
                ),
                child: Icon(categoryIcon, size: 36, color: bagColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
