import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../core/widgets/verified_badge.dart';
import '../../../domain/entities/shop.dart';
import '../../providers/app_providers.dart';
import '../screens/shop_detail_hold_screen.dart';

class NearbyShopsTab extends ConsumerStatefulWidget {
  const NearbyShopsTab({super.key});

  @override
  ConsumerState<NearbyShopsTab> createState() => _NearbyShopsTabState();
}

class _NearbyShopsTabState extends ConsumerState<NearbyShopsTab> {
  String? _selectedShopId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final session = ref.watch(sessionProvider);

    // Only verified shops are shown to farmers, sorted by distance.
    final verifiedShops = repo.getVerifiedShops();
    final shopsWithDistance = verifiedShops
        .map(
          (s) => (
            shop: s,
            distKm: DistanceUtils.calculateKm(
              fromLat: session.latitude,
              fromLng: session.longitude,
              toLat: s.latitude,
              toLng: s.longitude,
            ),
          ),
        )
        .toList()
      ..sort((a, b) => a.distKm.compareTo(b.distKm));

    final selectedId = _selectedShopId ??
        (shopsWithDistance.isNotEmpty ? shopsWithDistance.first.shop.id : null);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      children: [
        // Interactive Agro Map View (strictly leaf green, cream, amber — zero blue/purple!)
        _NearbyAgroMapCard(
          farmerLat: session.latitude,
          farmerLng: session.longitude,
          farmerLabel: session.locationName,
          shops: shopsWithDistance,
          selectedShopId: selectedId,
          onSelectShop: (shopId) {
            setState(() => _selectedShopId = shopId);
          },
          onOpenShop: (shop) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ShopDetailHoldScreen(shopId: shop.id),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(
              Icons.verified_rounded,
              size: 20,
              color: AppColors.primaryGreen,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${l10n.shopsSellingThis} (${shopsWithDistance.length})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.charcoal,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ...shopsWithDistance.map((entry) {
          final shop = entry.shop;
          final isOpen = shop.isOpenNow();
          final isSelected = shop.id == selectedId;
          final stockCount = repo
              .getInventoryForShop(
                shopId: shop.id,
                farmerLat: session.latitude,
                farmerLng: session.longitude,
              )
              .where((o) => o.liveStock > 0)
              .length;

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primaryGreen
                      : AppColors.divider,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ShopDetailHoldScreen(shopId: shop.id),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.lightGreen,
                            child: const Icon(
                              Icons.storefront_rounded,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  shop.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.charcoal,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    const VerifiedBadge(compact: true),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isOpen
                                            ? AppColors.lightGreen
                                            : AppColors.errorBg,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        isOpen ? l10n.openNow : l10n.closedNow,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: isOpen
                                              ? AppColors.primaryGreen
                                              : AppColors.errorRed,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.amberLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              DistanceUtils.formatKm(entry.distKm),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.amberDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${shop.address} • ${shop.timingsLabel}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '$stockCount products in stock • ${shop.licenseNo}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: AppColors.primaryGreen,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _NearbyAgroMapCard extends StatelessWidget {
  const _NearbyAgroMapCard({
    required this.farmerLat,
    required this.farmerLng,
    required this.farmerLabel,
    required this.shops,
    required this.selectedShopId,
    required this.onSelectShop,
    required this.onOpenShop,
  });

  final double farmerLat;
  final double farmerLng;
  final String farmerLabel;
  final List<({Shop shop, double distKm})> shops;
  final String? selectedShopId;
  final ValueChanged<String> onSelectShop;
  final ValueChanged<Shop> onOpenShop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedEntry = shops
        .where((e) => e.shop.id == selectedShopId)
        .firstOrNull;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 225,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final h = constraints.maxHeight;
                final center = Offset(w * 0.5, h * 0.54);

                return Stack(
                  children: [
                    // Green & warm cream terrain map canvas (no blue water/lines)
                    CustomPaint(
                      size: Size(w, h),
                      painter: _AgroTerrainPainter(),
                    ),

                    // Farmer GPS center pin
                    Positioned(
                      left: center.dx - 18,
                      top: center.dy - 18,
                      child: Column(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.amber,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.warmShadow,
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.my_location_rounded,
                              size: 18,
                              color: AppColors.charcoal,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Shop pins plotted radially around farmer GPS using relative bearing & distance
                    ...shops.asMap().entries.map((item) {
                      final idx = item.key;
                      final entry = item.value;
                      final shop = entry.shop;
                      final dLat = shop.latitude - farmerLat;
                      final dLng = shop.longitude - farmerLng;
                      final baseAngle = math.atan2(-dLat, dLng);
                      final angle = baseAngle + (idx.isEven ? 0.25 : -0.32) * (idx * 0.6);
                      final maxR = math.min(w, h) * 0.40;
                      final radius = 34.0 +
                          (entry.distKm.clamp(0.8, 12.0) / 12.0) * (maxR - 34.0) +
                          (idx * 8.0);
                      final px = (center.dx + math.cos(angle) * radius)
                          .clamp(16.0, w - 92.0);
                      final py = (center.dy + math.sin(angle) * radius)
                          .clamp(18.0, h - 42.0);
                      final isSel = shop.id == selectedShopId;
                      final isOpen = shop.isOpenNow();

                      return Positioned(
                        left: px,
                        top: py,
                        child: GestureDetector(
                          onTap: () => onSelectShop(shop.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? AppColors.primaryGreen
                                  : AppColors.cardBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isOpen
                                    ? AppColors.primaryGreen
                                    : AppColors.errorRed,
                                width: isSel ? 2 : 1.4,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.warmShadow,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.storefront_rounded,
                                  size: 14,
                                  color: isSel
                                      ? Colors.white
                                      : (isOpen
                                            ? AppColors.primaryGreen
                                            : AppColors.errorRed),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  DistanceUtils.formatKm(entry.distKm),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: isSel
                                        ? Colors.white
                                        : AppColors.charcoal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),

                    // Top-left Legend Chip
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardBg.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.divider),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
                              size: 14,
                              color: AppColors.amberDark,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              farmerLabel,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.charcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          if (selectedEntry != null)
            Container(
              color: AppColors.lightGreen,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedEntry.shop.name,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.charcoal,
                          ),
                        ),
                        Text(
                          '${DistanceUtils.formatKm(selectedEntry.distKm)} • ${selectedEntry.shop.isOpenNow() ? l10n.openNow : l10n.closedNow}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: () => onOpenShop(selectedEntry.shop),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: Text(l10n.viewShop),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AgroTerrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFEAF3E6);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Subtle farmland plot shapes in soft sage green
    final fieldPaint = Paint()..color = const Color(0xFFDCECD5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(16, 22, size.width * 0.34, size.height * 0.32),
        const Radius.circular(14),
      ),
      fieldPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.56, 30, size.width * 0.36, size.height * 0.28),
        const Radius.circular(14),
      ),
      fieldPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.14, size.height * 0.65, size.width * 0.42, size.height * 0.25),
        const Radius.circular(14),
      ),
      fieldPaint,
    );

    // Warm cream roads (no blue!)
    final roadPaint = Paint()
      ..color = const Color(0xFFFAF6E8)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path1 = Path()
      ..moveTo(0, size.height * 0.56)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.44,
        size.width,
        size.height * 0.58,
      );
    canvas.drawPath(path1, roadPaint);

    final path2 = Path()
      ..moveTo(size.width * 0.48, 0)
      ..quadraticBezierTo(
        size.width * 0.53,
        size.height * 0.52,
        size.width * 0.45,
        size.height,
      );
    canvas.drawPath(path2, roadPaint);

    // Concentric distance rings
    final ringPaint = Paint()
      ..color = AppColors.primaryGreen.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final center = Offset(size.width * 0.5, size.height * 0.54);
    canvas.drawCircle(center, 55, ringPaint);
    canvas.drawCircle(center, 102, ringPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
