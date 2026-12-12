import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/time_utils.dart';
import '../../providers/app_providers.dart';
import 'shop_detail_hold_screen.dart';

class MyHoldsScreen extends ConsumerStatefulWidget {
  const MyHoldsScreen({super.key});

  @override
  ConsumerState<MyHoldsScreen> createState() => _MyHoldsScreenState();
}

class _MyHoldsScreenState extends ConsumerState<MyHoldsScreen> {
  int _selectedFilter = 0; // 0 = Active, 1 = Completed, 2 = Expired/Cancelled

  Future<void> _confirmCancel(String reservationId) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cancelHold),
        content: Text(l10n.cancelHoldConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.cancelHold),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(repositoryProvider).cancelReservation(reservationId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final session = ref.watch(sessionProvider);
    final now = ref.watch(clockTickerProvider).valueOrNull ?? DateTime.now();

    final farmerId = session.user?.id ?? 'guest_farmer';
    final allHolds = repo.getReservationsForFarmer(farmerId);

    final filtered = allHolds.where((r) {
      final st = r.effectiveStatus(now);
      if (_selectedFilter == 0) return st == ReservationStatus.active;
      if (_selectedFilter == 1) return st == ReservationStatus.completed;
      return st == ReservationStatus.expired ||
          st == ReservationStatus.cancelled;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(title: Text(l10n.myHolds)),
      body: Column(
        children: [
          Container(
            color: AppColors.cardBg,
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Center(child: Text(l10n.activeHolds)),
                    selected: _selectedFilter == 0,
                    onSelected: (_) => setState(() => _selectedFilter = 0),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Center(child: Text(l10n.completedHolds)),
                    selected: _selectedFilter == 1,
                    onSelected: (_) => setState(() => _selectedFilter = 1),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Center(child: Text(l10n.expiredHolds)),
                    selected: _selectedFilter == 2,
                    onSelected: (_) => setState(() => _selectedFilter = 2),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.bookmark_border_rounded,
                            size: 54,
                            color: AppColors.mutedText,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l10n.noHoldsHere,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final res = filtered[index];
                      final status = res.effectiveStatus(now);
                      final shop = repo.getShopById(res.shopId);
                      final product = repo.getProductById(res.productId);
                      final remaining = res.remainingTime(now);

                      final Color statusBg;
                      final Color statusFg;
                      final String statusText;

                      switch (status) {
                        case ReservationStatus.active:
                          statusBg = AppColors.amberLight;
                          statusFg = AppColors.amberDark;
                          statusText = l10n.activeHolds;
                          break;
                        case ReservationStatus.completed:
                          statusBg = AppColors.lightGreen;
                          statusFg = AppColors.primaryGreen;
                          statusText = l10n.completedHolds;
                          break;
                        case ReservationStatus.expired:
                          statusBg = AppColors.errorBg;
                          statusFg = AppColors.errorRed;
                          statusText = l10n.expiredHolds;
                          break;
                        case ReservationStatus.cancelled:
                          statusBg = AppColors.warmCream;
                          statusFg = AppColors.mutedText;
                          statusText = l10n.cancelledHolds;
                          break;
                      }

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      product?.displayTitle ?? res.productId,
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.charcoal,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: statusBg,
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      statusText,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: statusFg,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${shop?.name ?? res.shopId} • ${res.qty} ${l10n.unitLabel(product?.unit ?? 'bag', count: res.qty)} • ₹${res.totalAmount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.mutedText,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.lightGreen,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              '${l10n.bookingCode}: ',
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.darkGreen,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            res.code,
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 2,
                                              color: AppColors.primaryGreen,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (status == ReservationStatus.active)
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          l10n.timeLeft,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.mutedText,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          TimeUtils.formatCountdown(remaining),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.amberDark,
                                          ),
                                        ),
                                      ],
                                    )
                                  else
                                    Text(
                                      TimeUtils.formatShortDateTime(
                                        res.validTill,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.mutedText,
                                      ),
                                    ),
                                ],
                              ),
                              if (status == ReservationStatus.active) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () =>
                                            _confirmCancel(res.id),
                                        child: Text(l10n.cancelHold),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  ShopDetailHoldScreen(
                                                shopId: res.shopId,
                                                initialProductId: res.productId,
                                              ),
                                            ),
                                          );
                                        },
                                        child: Text(l10n.viewShop),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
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
