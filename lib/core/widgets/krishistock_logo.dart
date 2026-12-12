// Copyright (c) 2026 Shivshambhu Enterprises. All Rights Reserved.

import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../l10n/app_localizations.dart';

/// Custom vector brand emblem for Krishistock:
/// Rounded leaf-green badge with sprouting twin leaves above a warm-amber
/// stock-hold badge and verification checkmark (zero blue or purple).
class KrishistockLogo extends StatelessWidget {
  const KrishistockLogo({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _KrishistockLogoPainter()),
    );
  }
}

class _KrishistockLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;

    // 1. Leaf-green rounded badge
    final bgRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, s, s),
      Radius.circular(s * 0.25),
    );
    canvas.drawRRect(bgRect, Paint()..color = AppColors.primaryGreen);

    // 2. Subtle inner light-green halo
    canvas.drawCircle(
      Offset(s * 0.5, s * 0.5),
      s * 0.36,
      Paint()..color = AppColors.lightGreen.withValues(alpha: 0.14),
    );

    // 3. Warm-amber stock / hold crate badge at lower half
    final bagRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(s * 0.27, s * 0.50, s * 0.46, s * 0.34),
      Radius.circular(s * 0.10),
    );
    canvas.drawRRect(bagRect, Paint()..color = AppColors.amber);

    // 4. Crisp dark-green verification checkmark inside amber stock badge
    final checkPaint = Paint()
      ..color = AppColors.darkGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = (s * 0.068).clamp(2.0, 12.0)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final checkPath = Path()
      ..moveTo(s * 0.37, s * 0.67)
      ..lineTo(s * 0.47, s * 0.76)
      ..lineTo(s * 0.64, s * 0.59);
    canvas.drawPath(checkPath, checkPaint);

    // 5. Twin sprouting agro leaves above amber stock badge
    final leftLeaf = Path()
      ..moveTo(s * 0.50, s * 0.48)
      ..cubicTo(s * 0.26, s * 0.45, s * 0.23, s * 0.22, s * 0.46, s * 0.20)
      ..cubicTo(s * 0.54, s * 0.28, s * 0.52, s * 0.40, s * 0.50, s * 0.48);
    canvas.drawPath(leftLeaf, Paint()..color = AppColors.scaffoldBg);

    final rightLeaf = Path()
      ..moveTo(s * 0.50, s * 0.48)
      ..cubicTo(s * 0.74, s * 0.45, s * 0.77, s * 0.24, s * 0.56, s * 0.22)
      ..cubicTo(s * 0.49, s * 0.30, s * 0.49, s * 0.41, s * 0.50, s * 0.48);
    canvas.drawPath(rightLeaf, Paint()..color = AppColors.lightGreen);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class KrishistockCopyrightFooter extends StatelessWidget {
  const KrishistockCopyrightFooter({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 14,
        vertical: compact ? 10 : 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          const KrishistockLogo(size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.copyrightNotice,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.licensedToOwner,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.mutedText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
