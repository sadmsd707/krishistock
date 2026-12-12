import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../l10n/app_localizations.dart';

class StockStatusChip extends StatelessWidget {
  const StockStatusChip({
    super.key,
    required this.liveStock,
    required this.unit,
  });

  final int liveStock;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isOut = liveStock <= 0;
    final isLow = liveStock > 0 && liveStock <= 5;

    final Color bg;
    final Color fg;
    final IconData icon;

    if (isOut) {
      bg = AppColors.errorBg;
      fg = AppColors.errorRed;
      icon = Icons.error_outline_rounded;
    } else if (isLow) {
      bg = AppColors.amberLight;
      fg = AppColors.amberDark;
      icon = Icons.inventory_2_outlined;
    } else {
      bg = AppColors.lightGreen;
      fg = AppColors.primaryGreen;
      icon = Icons.check_circle_outline_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              l10n.bagsAvailable(
                liveStock,
                l10n.unitLabel(unit, count: liveStock),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
