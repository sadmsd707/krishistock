import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../core/utils/product_media_helper.dart';
import '../../../core/utils/time_utils.dart';
import '../../../core/widgets/agro_product_art.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../../core/widgets/stock_status_chip.dart';
import '../../../core/widgets/verified_badge.dart';
import '../../../data/firebase/firebase_config.dart';
import '../../../domain/entities/reservation.dart';
import '../../providers/app_providers.dart';
import 'my_holds_screen.dart';

class ShopDetailHoldScreen extends ConsumerStatefulWidget {
  const ShopDetailHoldScreen({
    super.key,
    required this.shopId,
    this.initialProductId,
  });

  final String shopId;
  final String? initialProductId;

  @override
  ConsumerState<ShopDetailHoldScreen> createState() =>
      _ShopDetailHoldScreenState();
}

class _ShopDetailHoldScreenState extends ConsumerState<ShopDetailHoldScreen> {
  final ScrollController _scrollCtrl = ScrollController();
  String? _selectedProductId;
  int _qty = 1;
  bool _reserving = false;
  Reservation? _confirmedHold;
  String? _alertNote;

  @override
  void initState() {
    super.initState();
    _selectedProductId = widget.initialProductId;
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _openGoogleMaps(double lat, double lng) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng',
    );
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Directions: $lat, $lng')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Maps Coordinates: $lat, $lng')),
        );
      }
    }
  }

  Future<void> _handleReserve({
    required String productId,
    required int liveStock,
  }) async {
    final l10n = AppLocalizations.of(context);
    var session = ref.read(sessionProvider);

    if (session.user == null || session.isGuest) {
      final loggedIn = await _QuickPhoneLoginSheet.show(context, ref);
      if (!loggedIn) return;
      session = ref.read(sessionProvider);
    }

    final user = session.user;
    if (user == null) return;

    final boundedQty = _qty.clamp(1, liveStock);
    setState(() => _reserving = true);
    try {
      final result = await ref.read(repositoryProvider).createReservation(
            farmer: user,
            shopId: widget.shopId,
            productId: productId,
            qty: boundedQty,
          );
      if (!mounted) return;
      setState(() {
        _confirmedHold = result.reservation;
        _alertNote = l10n.shopAlertSent;
        _qty = 1;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.errorRed,
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _reserving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final session = ref.watch(sessionProvider);
    final tickAsync = ref.watch(clockTickerProvider);
    final now = tickAsync.valueOrNull ?? DateTime.now();

    final shop = repo.getShopById(widget.shopId);
    if (shop == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Shop not found')),
      );
    }

    final stockList = repo.getInventoryForShop(
      shopId: shop.id,
      farmerLat: session.latitude,
      farmerLng: session.longitude,
    );

    final selectedOffer = stockList
            .where((o) => o.product.id == _selectedProductId)
            .firstOrNull ??
        (stockList.isNotEmpty ? stockList.first : null);

    final distKm = DistanceUtils.calculateKm(
      fromLat: session.latitude,
      fromLng: session.longitude,
      toLat: shop.latitude,
      toLng: shop.longitude,
    );

    final activeConfirmed = _confirmedHold != null
        ? (repo
                .getReservationsForFarmer(session.user?.id ?? '')
                .where((r) => r.id == _confirmedHold!.id)
                .firstOrNull ??
            _confirmedHold)
        : null;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(title: Text(shop.name)),
      body: ListView(
        controller: _scrollCtrl,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 30),
        children: [
          if (activeConfirmed != null) ...[
            _HoldConfirmationCard(
              reservation: activeConfirmed,
              productName: repo
                      .getProductById(activeConfirmed.productId)
                      ?.displayTitle ??
                  '',
              unit: repo.getProductById(activeConfirmed.productId)?.unit ??
                  'bag',
              alertNote: _alertNote ?? l10n.shopAlertSent,
              now: now,
              onOpenMyHolds: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MyHoldsScreen()),
                );
              },
            ),
            const SizedBox(height: 14),
          ],

          // 1. Shop Information Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.lightGreen,
                        child: const Icon(
                          Icons.storefront_rounded,
                          color: AppColors.primaryGreen,
                          size: 28,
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
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: AppColors.charcoal,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                VerifiedBadge(
                                  isLicenseLabel: true,
                                  verified: shop.verified,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: shop.isOpenNow(now)
                                        ? AppColors.lightGreen
                                        : AppColors.errorBg,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    shop.isOpenNow(now)
                                        ? l10n.openNow
                                        : l10n.closedNow,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: shop.isOpenNow(now)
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
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  _InfoRow(
                    icon: Icons.person_outline_rounded,
                    label: l10n.owner,
                    value: shop.ownerName,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.verified_user_outlined,
                    label: l10n.licenseNo,
                    value: shop.licenseNo,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.schedule_rounded,
                    label: l10n.timings,
                    value: shop.timingsLabel,
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    label: l10n.distance,
                    value:
                        '${DistanceUtils.formatKm(distKm)} • ${shop.address}',
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _openGoogleMaps(shop.latitude, shop.longitude),
                      icon: const Icon(Icons.directions_rounded),
                      label: Text(l10n.googleMapsDirections),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // 2. Product Selector across Shop's Inventory
          if (stockList.length > 1) ...[
            Text(
              l10n.tabStock,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.charcoal,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: stockList.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final item = stockList[idx];
                  final isSel = selectedOffer?.product.id == item.product.id;
                  return ChoiceChip(
                    label: Text(
                      '${item.product.name} (₹${item.inventory.price.toStringAsFixed(0)})',
                    ),
                    selected: isSel,
                    onSelected: (_) {
                      setState(() {
                        _selectedProductId = item.product.id;
                        _qty = 1;
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 3. Reserve / Hold Stock Section
          if (selectedOffer != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.holdStockTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        AgroProductArt(
                          category: selectedOffer.product.category,
                          brand: selectedOffer.product.brand,
                          packSize: selectedOffer.product.packSize,
                          imageAsset: ProductMediaHelper.assetForProduct(
                            selectedOffer.product,
                          ),
                          subCategory: selectedOffer.product.subCategory,
                          compact: true,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                selectedOffer.product.displayTitle,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.charcoal,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '₹${selectedOffer.inventory.price.toStringAsFixed(0)} / ${selectedOffer.product.unit}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StockStatusChip(
                          liveStock: selectedOffer.liveStock,
                          unit: selectedOffer.product.unit,
                        ),
                        Text(
                          TimeUtils.formatUpdatedAgo(
                            selectedOffer.inventory.updatedAt,
                            l10n,
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.mutedText,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (selectedOffer.liveStock > 0) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.selectQuantity,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.charcoal,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${l10n.totalPayable}: ₹${(_qty.clamp(1, selectedOffer.liveStock) * selectedOffer.inventory.price).toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryGreen,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          QuantityStepper(
                            value: _qty.clamp(1, selectedOffer.liveStock),
                            min: 1,
                            max: selectedOffer.liveStock,
                            unitText: l10n.unitLabel(
                              selectedOffer.product.unit,
                              count: _qty.clamp(1, selectedOffer.liveStock),
                            ),
                            onDecrement: () {
                              if (_qty > 1) {
                                setState(() => _qty--);
                              }
                            },
                            onIncrement: () {
                              if (_qty < selectedOffer.liveStock) {
                                setState(() => _qty++);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _reserving
                            ? null
                            : () => _handleReserve(
                                  productId: selectedOffer.product.id,
                                  liveStock: selectedOffer.liveStock,
                                ),
                        icon: _reserving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: AppColors.charcoal,
                                ),
                              )
                            : const Icon(Icons.lock_clock_rounded),
                        label: Text(l10n.reserveNow),
                      ),
                    ] else
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.errorBg,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          l10n.outOfStock,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.errorRed,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.holdAutoExpireNote,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primaryGreen),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.mutedText,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
        ),
      ],
    );
  }
}

class _HoldConfirmationCard extends StatelessWidget {
  const _HoldConfirmationCard({
    required this.reservation,
    required this.productName,
    required this.unit,
    required this.alertNote,
    required this.now,
    required this.onOpenMyHolds,
  });

  final Reservation reservation;
  final String productName;
  final String unit;
  final String alertNote;
  final DateTime now;
  final VoidCallback onOpenMyHolds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final remaining = reservation.remainingTime(now);
    final validTimeStr = TimeUtils.formatTimeOfDay(reservation.validTill);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.amberSoft,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.amber, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primaryGreen,
                size: 26,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.reservedConfirmation(
                    reservation.qty,
                    l10n.unitLabel(unit, count: reservation.qty),
                    reservation.farmerName,
                    validTimeStr,
                  ),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
            ],
          ),
          if (productName.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              productName,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.mutedText,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.bookingCode,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        reservation.code,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.timeLeft,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.mutedText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        TimeUtils.formatCountdown(remaining),
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.amberDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications_active_outlined,
                  size: 17,
                  color: AppColors.primaryGreen,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    alertNote,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkGreen,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onOpenMyHolds,
              child: Text(l10n.myHolds),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickPhoneLoginSheet extends StatefulWidget {
  const _QuickPhoneLoginSheet({required this.ref});

  final WidgetRef ref;

  static Future<bool> show(BuildContext context, WidgetRef ref) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _QuickPhoneLoginSheet(ref: ref),
    );
    return result ?? false;
  }

  @override
  State<_QuickPhoneLoginSheet> createState() => _QuickPhoneLoginSheetState();
}

class _QuickPhoneLoginSheetState extends State<_QuickPhoneLoginSheet> {
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _otpCtrl = TextEditingController();
  bool _otpSent = false;
  String? _verificationId;
  bool _verifying = false;
  String? _error;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _nameCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtpOrQuickSignIn() async {
    final l10n = AppLocalizations.of(context);
    final digits = _phoneCtrl.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 10) {
      setState(() => _error = l10n.invalidMobile);
      return;
    }

    if (!FirebaseConfig.isFirebaseInitialized) {
      setState(() {
        _error = null;
        _verifying = true;
      });
      await Future<void>.delayed(const Duration(milliseconds: 250));
      await widget.ref.read(sessionProvider.notifier).loginWithPhone(
            phone: digits,
            mode: UserMode.farmer,
            name: _nameCtrl.text,
          );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
      return;
    }

    setState(() {
      _error = null;
      _verifying = true;
    });
    try {
      if (!_otpSent) {
        final dispatch = await widget.ref
            .read(sessionProvider.notifier)
            .sendPhoneOtp(phone: digits);
        if (!mounted) return;
        if (dispatch.autoVerified) {
          await widget.ref.read(sessionProvider.notifier).verifyPhoneOtp(
                phone: digits,
                otpCode: '',
                mode: UserMode.farmer,
                name: _nameCtrl.text,
              );
          if (mounted) Navigator.of(context).pop(true);
          return;
        }
        setState(() {
          _verificationId = dispatch.verificationId;
          _otpSent = true;
          _verifying = false;
        });
      } else {
        await widget.ref.read(sessionProvider.notifier).verifyPhoneOtp(
              phone: digits,
              otpCode: _otpCtrl.text,
              verificationId: _verificationId,
              mode: UserMode.farmer,
              name: _nameCtrl.text,
            );
        if (mounted) Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _verifying = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 18,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.loginRequiredToReserve,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: l10n.farmerName,
                hintText: 'Suresh Deshpande',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: InputDecoration(
                labelText: l10n.enterMobileHint,
                prefixText: '+91 ',
                counterText: '',
                errorText: _error,
                suffixIcon: FirebaseConfig.isFirebaseInitialized
                    ? null
                    : TextButton(
                        onPressed: () => _phoneCtrl.text = '9876543210',
                        child: const Text('Demo'),
                      ),
              ),
            ),
            if (_otpSent) ...[
              const SizedBox(height: 10),
              TextField(
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                decoration: InputDecoration(
                  labelText: l10n.enterOtpHint,
                  counterText: '',
                ),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _verifying ? null : _sendOtpOrQuickSignIn,
              child: _verifying
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.charcoal,
                      ),
                    )
                  : Text(
                      FirebaseConfig.isFirebaseInitialized && !_otpSent
                          ? l10n.sendOtp
                          : l10n.verifyAndContinue,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
