import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// Rich, reliable product visual card artwork using pure leaf-green,
/// light-green, cream, and warm-amber styling (zero blue/purple, zero broken URLs).
class AgroProductArt extends StatelessWidget {
  const AgroProductArt({
    super.key,
    required this.category,
    required this.brand,
    required this.packSize,
    this.badgeText,
    this.height = 180,
    this.compact = false,
  });

  final ProductCategory category;
  final String brand;
  final String packSize;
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

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: _accentBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(_categoryIcon, size: 30, color: _bagColor),
            Positioned(
              bottom: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  packSize,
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
      );
    }

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: _accentBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            bottom: -18,
            child: Icon(
              _categoryIcon,
              size: 130,
              color: _bagColor.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            left: -14,
            top: -14,
            child: Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.amber.withValues(alpha: 0.14),
              ),
            ),
          ),
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 92,
                  height: 112,
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _bagColor.withValues(alpha: 0.35), width: 2),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.warmShadow,
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: _accentBg,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(_categoryIcon, size: 32, color: _bagColor),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _bagColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          packSize,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.cardBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Text(
                          brand.toUpperCase(),
                          style: TextStyle(
                            color: _bagColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        packSize,
                        style: const TextStyle(
                          color: AppColors.charcoal,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Sealed Agro Pack',
                        style: TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (badgeText != null && badgeText!.isNotEmpty)
            Positioned(
              top: 12,
              left: 12,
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
        ],
      ),
    );
  }
}
