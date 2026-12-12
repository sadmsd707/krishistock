import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/time_utils.dart';
import '../../../domain/entities/reservation.dart';
import '../../providers/app_providers.dart';

class SellerReservationsScreen extends ConsumerStatefulWidget {
  const SellerReservationsScreen({super.key, required this.shopId});

  final String shopId;

  @override
  ConsumerState<SellerReservationsScreen> createState() =>
      _SellerReservationsScreenState();
}

class _SellerReservationsScreenState
    extends ConsumerState<SellerReservationsScreen> {
  int _filter = 0; // 0 = Active Incoming, 1 = Completed, 2 = Expired

  Future<void> _showHandoverDialog(Reservation res) async {
    final l10n = AppLocalizations.of(context);
    final codeCtrl = TextEditingController();
    String? errorMsg;

    final completed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.handedOver),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${res.farmerName} • ${res.qty} units',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: AppColors.charcoal,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.verifyCodeToHandover,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: codeCtrl,
                keyboardType: TextInputType.number,
                maxLength: 4,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.bookingCode,
                  hintText: 'e.g. ${res.code}',
                  counterText: '',
                  errorText: errorMsg,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  await ref.read(repositoryProvider).handoverReservation(
                        reservationId: res.id,
                        enteredCode: codeCtrl.text,
                      );
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                } catch (_) {
                  setDialogState(() {
                    errorMsg = l10n.invalidBookingCode;
                  });
                }
              },
              child: Text(l10n.handedOver),
            ),
          ],
        ),
      ),
    );
    codeCtrl.dispose();

    if (completed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.primaryGreen,
          content: Text(l10n.handoverSuccess),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final now = ref.watch(clockTickerProvider).valueOrNull ?? DateTime.now();

    final reservations = repo.getReservationsForShop(widget.shopId);
    final filtered = reservations.where((r) {
      final st = r.effectiveStatus(now);
      if (_filter == 0) return st == ReservationStatus.active;
      if (_filter == 1) return st == ReservationStatus.completed;
      return st == ReservationStatus.expired ||
          st == ReservationStatus.cancelled;
    }).toList();

    return Column(
      children: [
        Container(
          color: AppColors.cardBg,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
          child: Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(l10n.activeHolds)),
                  selected: _filter == 0,
                  onSelected: (_) => setState(() => _filter = 0),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(l10n.completedHolds)),
                  selected: _filter == 1,
                  onSelected: (_) => setState(() => _filter = 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ChoiceChip(
                  label: Center(child: Text(l10n.expiredHolds)),
                  selected: _filter == 2,
                  onSelected: (_) => setState(() => _filter = 2),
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
                    child: Text(
                      l10n.noHoldsHere,
                      style: const TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.mutedText,
                      ),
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
                    final product = repo.getProductById(res.productId);
                    final remaining = res.remainingTime(now);

                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: AppColors.lightGreen,
                                  child: const Icon(
                                    Icons.person_rounded,
                                    color: AppColors.primaryGreen,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        res.farmerName,
                                        style: const TextStyle(
                                          fontSize: 16.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.charcoal,
                                        ),
                                      ),
                                      Text(
                                        res.farmerPhone.isNotEmpty
                                            ? '+91 ${res.farmerPhone}'
                                            : 'Verified Farmer',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.mutedText,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: status == ReservationStatus.active
                                          ? AppColors.amberLight
                                          : AppColors.lightGreen,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${l10n.bookingCode}: ${res.code}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        color:
                                            status == ReservationStatus.active
                                            ? AppColors.amberDark
                                            : AppColors.primaryGreen,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.scaffoldBg,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.divider),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${product?.displayTitle ?? res.productId}\n${res.qty} ${l10n.unitLabel(product?.unit ?? 'bag', count: res.qty)}  •  ₹${res.totalAmount.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.charcoal,
                                      ),
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Valid till ${TimeUtils.formatTimeOfDay(res.validTill)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.mutedText,
                                        ),
                                      ),
                                      if (status == ReservationStatus.active)
                                        Text(
                                          TimeUtils.formatCountdown(remaining),
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.amberDark,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            if (status == ReservationStatus.active) ...[
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () => _showHandoverDialog(res),
                                  icon: const Icon(Icons.check_circle_outline),
                                  label: Text(l10n.handedOver),
                                ),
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
    );
  }
}
