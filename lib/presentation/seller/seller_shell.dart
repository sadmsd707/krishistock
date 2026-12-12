import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/widgets/verified_badge.dart';
import '../farmer/farmer_shell.dart';
import '../onboarding/login_location_screen.dart';
import '../providers/app_providers.dart';
import 'screens/seller_reservations_screen.dart';
import 'screens/seller_stock_dashboard_screen.dart';
import 'screens/seller_verification_screen.dart';

class SellerShell extends ConsumerWidget {
  const SellerShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentIndex = ref.watch(sellerTabProvider);
    final session = ref.watch(sessionProvider);
    final repo = ref.watch(repositoryProvider);
    ref.watch(clockTickerProvider);

    final shopId = session.user?.ownedShopId ?? 'shop_raut';
    final shop = repo.getShopById(shopId);
    final activeIncomingCount = repo
        .getReservationsForShop(shopId)
        .where((r) => r.effectiveStatus() == ReservationStatus.active)
        .length;

    final pages = [
      SellerStockDashboardScreen(shopId: shopId),
      SellerReservationsScreen(shopId: shopId),
      SellerVerificationScreen(shopId: shopId),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              shop?.name ?? AppConstants.appName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                Flexible(
                  child: VerifiedBadge(
                    verified: shop?.verified ?? false,
                    compact: true,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.sellerMode,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mutedText,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () async {
              await ref
                  .read(sessionProvider.notifier)
                  .switchMode(UserMode.farmer);
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const FarmerShell()),
              );
            },
            icon: const Icon(Icons.agriculture_rounded, size: 18),
            label: Text(l10n.farmerMode),
          ),
          IconButton(
            tooltip: l10n.logout,
            onPressed: () async {
              await ref.read(sessionProvider.notifier).logout();
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginLocationScreen()),
              );
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (idx) {
            ref.read(sellerTabProvider.notifier).state = idx;
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.inventory_2_outlined),
              selectedIcon: const Icon(Icons.inventory_2_rounded),
              label: l10n.tabStock,
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: activeIncomingCount > 0,
                backgroundColor: AppColors.amber,
                textColor: AppColors.charcoal,
                label: Text('$activeIncomingCount'),
                child: const Icon(Icons.receipt_long_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: activeIncomingCount > 0,
                backgroundColor: AppColors.amber,
                textColor: AppColors.charcoal,
                label: Text('$activeIncomingCount'),
                child: const Icon(Icons.receipt_long_rounded),
              ),
              label: l10n.tabReservations,
            ),
            NavigationDestination(
              icon: const Icon(Icons.verified_user_outlined),
              selectedIcon: const Icon(Icons.verified_user_rounded),
              label: l10n.tabVerification,
            ),
          ],
        ),
      ),
    );
  }
}
