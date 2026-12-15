import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/constants/app_constants.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/l10n/locale_provider.dart';
import '../../core/widgets/krishistock_logo.dart';
import '../farmer/farmer_shell.dart';
import '../farmer/widgets/location_picker_sheet.dart';
import '../providers/app_providers.dart';
import '../seller/seller_shell.dart';
import 'widgets/auth_forms.dart';

class LoginLocationScreen extends ConsumerStatefulWidget {
  const LoginLocationScreen({super.key});

  @override
  ConsumerState<LoginLocationScreen> createState() =>
      _LoginLocationScreenState();
}

class _LoginLocationScreenState extends ConsumerState<LoginLocationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _trySilentGpsDetect();
    });
  }

  Future<void> _trySilentGpsDetect() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return;
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 4),
          ),
        );
        if (!mounted) return;
        ref.read(sessionProvider.notifier).updateLocation(
              name: ref.read(sessionProvider).locationName,
              latitude: pos.latitude,
              longitude: pos.longitude,
            );
      }
    } catch (_) {
      // Silently keep Sinnar default if GPS unavailable
    }
  }

  Future<void> _browseWithoutLogin() async {
    await ref.read(sessionProvider.notifier).browseAsGuest();
    if (!mounted) return;
    _navigateToHome(UserMode.farmer);
  }

  void _navigateToHome(UserMode mode) {
    final target =
        mode == UserMode.seller ? const SellerShell() : const FarmerShell();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => target),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Language Selector Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        KrishistockLogo(size: 40),
                        SizedBox(width: 9),
                        Flexible(
                          child: Text(
                            AppConstants.appName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _LanguagePills(
                    currentCode: currentLocale.languageCode,
                    onChanged: (code) => ref
                        .read(localeProvider.notifier)
                        .setLocale(Locale(code)),
                  ),
                ],
              ),

              const SizedBox(height: 18),
              Text(
                l10n.tagline,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 18),

              // Mode Selector: Farmer vs Shopkeeper
              Row(
                children: [
                  Expanded(
                    child: _ModeCard(
                      icon: Icons.agriculture_rounded,
                      label: l10n.iAmFarmer,
                      selected: session.selectedMode == UserMode.farmer,
                      onTap: () {
                        ref
                            .read(sessionProvider.notifier)
                            .selectMode(UserMode.farmer);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ModeCard(
                      icon: Icons.storefront_rounded,
                      label: l10n.iAmSeller,
                      selected: session.selectedMode == UserMode.seller,
                      onTap: () {
                        ref
                            .read(sessionProvider.notifier)
                            .selectMode(UserMode.seller);
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Location Card
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.primaryGreen.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.primaryGreen,
                      child: Icon(
                        Icons.location_on_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.yourLocation,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          Text(
                            session.locationName,
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.charcoal,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => LocationPickerSheet.show(context),
                      icon: const Icon(
                        Icons.edit_location_alt_outlined,
                        size: 18,
                      ),
                      label: Text(l10n.changeLocation),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Farmer vs Shopkeeper Login Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: session.selectedMode == UserMode.seller
                      ? ShopkeeperAuthForm(
                          onAuthenticated: () =>
                              _navigateToHome(UserMode.seller),
                        )
                      : FarmerAuthForm(
                          onAuthenticated: () =>
                              _navigateToHome(UserMode.farmer),
                        ),
                ),
              ),

              if (session.selectedMode == UserMode.farmer) ...[
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _browseWithoutLogin,
                  icon: const Icon(Icons.explore_outlined),
                  label: Text(l10n.browseWithoutLogin),
                ),
              ],
              const SizedBox(height: 18),
              const KrishistockCopyrightFooter(compact: true),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryGreen : AppColors.cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primaryGreen : AppColors.divider,
              width: 1.5,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 28,
                color: selected ? Colors.white : AppColors.primaryGreen,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.charcoal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguagePills extends StatelessWidget {
  const _LanguagePills({
    required this.currentCode,
    required this.onChanged,
  });

  final String currentCode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    const langs = [
      ('en', 'EN'),
      ('hi', 'हिं'),
      ('mr', 'मर'),
    ];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.lightGreen,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: langs.map((item) {
          final isSel = currentCode == item.$1;
          return GestureDetector(
            onTap: () => onChanged(item.$1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isSel ? AppColors.primaryGreen : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                item.$2,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: isSel ? Colors.white : AppColors.darkGreen,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
