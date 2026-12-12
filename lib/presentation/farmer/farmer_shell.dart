import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_localizations.dart';
import '../providers/app_providers.dart';
import 'tabs/category_feed_tab.dart';
import 'tabs/nearby_shops_tab.dart';
import 'widgets/farmer_top_bar.dart';

class FarmerShell extends ConsumerWidget {
  const FarmerShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currentIndex = ref.watch(farmerTabProvider);

    final pages = const [
      CategoryFeedTab(category: ProductCategory.seed),
      CategoryFeedTab(category: ProductCategory.fertilizer),
      CategoryFeedTab(category: ProductCategory.pesticide),
      CategoryFeedTab(category: ProductCategory.herbicide),
      NearbyShopsTab(),
    ];

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const FarmerTopBar(),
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
            ref.read(farmerTabProvider.notifier).state = idx;
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.eco_outlined),
              selectedIcon: const Icon(Icons.eco_rounded),
              label: l10n.tabSeeds,
            ),
            NavigationDestination(
              icon: const Icon(Icons.grass_outlined),
              selectedIcon: const Icon(Icons.grass_rounded),
              label: l10n.tabFertilizers,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bug_report_outlined),
              selectedIcon: const Icon(Icons.bug_report_rounded),
              label: l10n.tabPesticides,
            ),
            NavigationDestination(
              icon: const Icon(Icons.yard_outlined),
              selectedIcon: const Icon(Icons.yard_rounded),
              label: l10n.tabHerbicides,
            ),
            NavigationDestination(
              icon: const Icon(Icons.storefront_outlined),
              selectedIcon: const Icon(Icons.storefront_rounded),
              label: l10n.tabNearbyShops,
            ),
          ],
        ),
      ),
    );
  }
}
