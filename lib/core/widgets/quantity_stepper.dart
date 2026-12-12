import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onDecrement,
    required this.onIncrement,
    this.min = 1,
    this.max = 9999,
    this.unitText,
    this.compact = false,
  });

  final int value;
  final int min;
  final int max;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final String? unitText;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final canDec = value > min && onDecrement != null;
    final canInc = value < max && onIncrement != null;
    final buttonSize = compact ? 40.0 : 48.0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.scaffoldBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider, width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepBtn(
            icon: Icons.remove_rounded,
            size: buttonSize,
            enabled: canDec,
            onTap: canDec ? onDecrement : null,
            isLeft: true,
          ),
          Container(
            constraints: BoxConstraints(minWidth: compact ? 46 : 64),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$value',
                  style: TextStyle(
                    fontSize: compact ? 16 : 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.charcoal,
                  ),
                ),
                if (unitText != null && unitText!.isNotEmpty)
                  Text(
                    unitText!,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedText,
                    ),
                  ),
              ],
            ),
          ),
          _StepBtn(
            icon: Icons.add_rounded,
            size: buttonSize,
            enabled: canInc,
            onTap: canInc ? onIncrement : null,
            isLeft: false,
          ),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({
    required this.icon,
    required this.size,
    required this.enabled,
    required this.onTap,
    required this.isLeft,
  });

  final IconData icon;
  final double size;
  final bool enabled;
  final VoidCallback? onTap;
  final bool isLeft;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled ? AppColors.lightGreen : AppColors.warmCream,
      borderRadius: BorderRadius.horizontal(
        left: isLeft ? const Radius.circular(13) : Radius.zero,
        right: !isLeft ? const Radius.circular(13) : Radius.zero,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.horizontal(
          left: isLeft ? const Radius.circular(13) : Radius.zero,
          right: !isLeft ? const Radius.circular(13) : Radius.zero,
        ),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: 22,
            color: enabled ? AppColors.primaryGreen : AppColors.subtleText,
          ),
        ),
      ),
    );
  }
}
