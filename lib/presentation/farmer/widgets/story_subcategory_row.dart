import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';

class StorySubcategoryRow extends StatelessWidget {
  const StorySubcategoryRow({
    super.key,
    required this.category,
    required this.selectedSubCategory,
    required this.onSelected,
  });

  final ProductCategory category;
  final String selectedSubCategory;
  final ValueChanged<String> onSelected;

  IconData _iconForSub(String sub) {
    switch (sub) {
      case 'all':
        return Icons.apps_rounded;
      case 'Urea':
        return Icons.grain_rounded;
      case 'DAP':
        return Icons.scatter_plot_rounded;
      case 'NPK':
        return Icons.water_drop_outlined;
      case 'Organic':
        return Icons.compost_rounded;
      case 'Micronutrients':
        return Icons.science_outlined;
      case 'Soybean':
        return Icons.spa_rounded;
      case 'Cotton':
        return Icons.cloud_outlined;
      case 'Wheat':
        return Icons.grass_rounded;
      case 'Onion':
        return Icons.circle_outlined;
      case 'Vegetables':
        return Icons.eco_rounded;
      case 'Insecticides':
        return Icons.bug_report_rounded;
      case 'Fungicides':
        return Icons.shield_outlined;
      case 'Bio-Control':
        return Icons.energy_savings_leaf_outlined;
      case 'Seed Treat':
        return Icons.health_and_safety_outlined;
      case 'Sucking Pest':
        return Icons.pest_control_rounded;
      case 'Pre-Emergent':
        return Icons.timelapse_rounded;
      case 'Post-Emergent':
        return Icons.spa_outlined;
      case 'Glyphosate':
        return Icons.cleaning_services_outlined;
      case 'Selective':
        return Icons.filter_center_focus_rounded;
      case 'Broadleaf':
        return Icons.eco_outlined;
      case 'Other':
        return Icons.category_rounded;
      default:
        return Icons.yard_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subs = AppConstants.subCategoriesByCategory[category] ?? const ['all'];

    return Container(
      color: AppColors.cardBg,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SizedBox(
        height: 98,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemCount: subs.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (context, index) {
            final sub = subs[index];
            final selected = selectedSubCategory == sub;
            return GestureDetector(
              onTap: () => onSelected(sub),
              child: SizedBox(
                width: 74,
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? AppColors.amber
                              : AppColors.primaryGreen.withValues(alpha: 0.45),
                          width: selected ? 3 : 1.8,
                        ),
                      ),
                      child: CircleAvatar(
                        backgroundColor: selected
                            ? AppColors.primaryGreen
                            : AppColors.lightGreen,
                        child: Icon(
                          _iconForSub(sub),
                          size: 26,
                          color: selected
                              ? Colors.white
                              : AppColors.primaryGreen,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.subCategoryLabel(sub),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: selected
                            ? AppColors.primaryGreen
                            : AppColors.charcoal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
