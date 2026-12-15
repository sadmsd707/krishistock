import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/widgets/krishistock_logo.dart';
import '../../onboarding/login_location_screen.dart';
import '../../onboarding/widgets/auth_forms.dart';
import '../../providers/app_providers.dart';
import '../../seller/seller_shell.dart';

class FarmerProfileScreen extends ConsumerStatefulWidget {
  const FarmerProfileScreen({super.key});

  @override
  ConsumerState<FarmerProfileScreen> createState() =>
      _FarmerProfileScreenState();
}

class _FarmerProfileScreenState extends ConsumerState<FarmerProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _villageCtrl;

  @override
  void initState() {
    super.initState();
    final session = ref.read(sessionProvider);
    _nameCtrl = TextEditingController(text: session.user?.name ?? '');
    _villageCtrl = TextEditingController(
      text: session.user?.village ?? session.locationName,
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _villageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(title: Text(l10n.profile)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppColors.lightGreen,
                    child: Text(
                      (session.user?.name.isNotEmpty == true)
                          ? session.user!.name[0].toUpperCase()
                          : 'F',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.isGuest
                              ? l10n.guestUser
                              : (session.user?.name ?? l10n.farmerMode),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.charcoal,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          session.isGuest
                              ? session.locationName
                              : [
                                  if (session.user?.username.isNotEmpty == true)
                                    '@${session.user!.username}',
                                  if (session.user?.phone.isNotEmpty == true)
                                    '+91 ${session.user!.phone}',
                                ].join(' • '),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Name & Village
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.farmerName,
                      prefixIcon: const Icon(
                        Icons.person_outline_rounded,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _villageCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.village,
                      prefixIcon: const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () async {
                      await ref
                          .read(sessionProvider.notifier)
                          .updateProfile(
                            name: _nameCtrl.text,
                            village: _villageCtrl.text,
                          );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.saveProfile)),
                        );
                      }
                    },
                    child: Text(l10n.saveProfile),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Language Selector: English | Hindi | Marathi
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.language,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _LangChoice(
                        label: 'English',
                        selected: currentLocale.languageCode == 'en',
                        onTap: () => ref
                            .read(localeProvider.notifier)
                            .setLocale(const Locale('en')),
                      ),
                      _LangChoice(
                        label: 'हिन्दी (Hindi)',
                        selected: currentLocale.languageCode == 'hi',
                        onTap: () => ref
                            .read(localeProvider.notifier)
                            .setLocale(const Locale('hi')),
                      ),
                      _LangChoice(
                        label: 'मराठी (Marathi)',
                        selected: currentLocale.languageCode == 'mr',
                        onTap: () => ref
                            .read(localeProvider.notifier)
                            .setLocale(const Locale('mr')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Switch to Seller App Mode (requires Shopkeeper login)
          OutlinedButton.icon(
            onPressed: () async {
              final authenticated = await showDialog<bool>(
                context: context,
                builder: (dialogCtx) => Dialog(
                  insetPadding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: SingleChildScrollView(
                      child: ShopkeeperAuthForm(
                        onAuthenticated: () =>
                            Navigator.of(dialogCtx).pop(true),
                      ),
                    ),
                  ),
                ),
              );
              if (authenticated != true || !context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const SellerShell()),
                (_) => false,
              );
            },
            icon: const Icon(Icons.storefront_rounded),
            label: Text(l10n.switchToSeller),
          ),
          const SizedBox(height: 12),

          // Logout / Login button
          FilledButton.icon(
            onPressed: () async {
              await ref.read(sessionProvider.notifier).logout();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginLocationScreen()),
                (_) => false,
              );
            },
            icon: Icon(
              session.isGuest ? Icons.login_rounded : Icons.logout_rounded,
            ),
            label: Text(session.isGuest ? l10n.loginNow : l10n.logout),
          ),
          const SizedBox(height: 16),
          const KrishistockCopyrightFooter(),
        ],
      ),
    );
  }
}

class _LangChoice extends StatelessWidget {
  const _LangChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
