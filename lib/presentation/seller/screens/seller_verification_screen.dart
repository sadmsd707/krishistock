import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/l10n/locale_provider.dart';
import '../../../core/widgets/krishistock_logo.dart';
import '../../../core/widgets/verified_badge.dart';
import '../../providers/app_providers.dart';

class SellerVerificationScreen extends ConsumerStatefulWidget {
  const SellerVerificationScreen({super.key, required this.shopId});

  final String shopId;

  @override
  ConsumerState<SellerVerificationScreen> createState() =>
      _SellerVerificationScreenState();
}

class _SellerVerificationScreenState
    extends ConsumerState<SellerVerificationScreen> {
  late final TextEditingController _shopNameCtrl;
  late final TextEditingController _ownerCtrl;
  late final TextEditingController _villageCtrl;
  late final TextEditingController _timingsCtrl;
  late final TextEditingController _licenseCtrl;
  late final TextEditingController _gstCtrl;

  String? _licenseDocPath;
  String? _gstDocPath;

  @override
  void initState() {
    super.initState();
    final shop = ref.read(repositoryProvider).getShopById(widget.shopId);
    _shopNameCtrl = TextEditingController(text: shop?.name ?? '');
    _ownerCtrl = TextEditingController(text: shop?.ownerName ?? '');
    _villageCtrl = TextEditingController(text: shop?.village ?? '');
    _timingsCtrl = TextEditingController(text: shop?.timingsLabel ?? '');
    _licenseCtrl = TextEditingController(text: shop?.licenseNo ?? '');
    _gstCtrl = TextEditingController(text: shop?.gstNo ?? '');
    _licenseDocPath = shop?.licenseDocPath;
    _gstDocPath = shop?.gstDocPath;
  }

  @override
  void dispose() {
    _shopNameCtrl.dispose();
    _ownerCtrl.dispose();
    _villageCtrl.dispose();
    _timingsCtrl.dispose();
    _licenseCtrl.dispose();
    _gstCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDocument(bool isLicense) async {
    String pickedName;
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(source: ImageSource.gallery);
      pickedName = xfile?.name ??
          (isLicense
              ? 'fertilizer_seed_license_scan.jpg'
              : 'shop_act_gst_certificate.jpg');
    } catch (_) {
      pickedName = isLicense
          ? 'fertilizer_seed_license_scan.jpg'
          : 'shop_act_gst_certificate.jpg';
    }
    if (!mounted) return;
    setState(() {
      if (isLicense) {
        _licenseDocPath = pickedName;
      } else {
        _gstDocPath = pickedName;
      }
    });
  }

  Future<void> _submit() async {
    await ref.read(repositoryProvider).submitSellerVerification(
          shopId: widget.shopId,
          shopName: _shopNameCtrl.text,
          ownerName: _ownerCtrl.text,
          village: _villageCtrl.text,
          timingsLabel: _timingsCtrl.text,
          licenseNo: _licenseCtrl.text,
          gstNo: _gstCtrl.text,
          licenseDocPath: _licenseDocPath,
          gstDocPath: _gstDocPath,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verification details & documents saved!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final currentLocale = ref.watch(localeProvider);
    final shop = repo.getShopById(widget.shopId);
    final isVerified = shop?.verified ?? false;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 30),
      children: [
        // Status Banner
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isVerified ? AppColors.lightGreen : AppColors.amberSoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isVerified ? AppColors.primaryGreen : AppColors.amber,
              width: 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(child: VerifiedBadge(verified: isVerified)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      isVerified
                          ? 'Visible to Farmers'
                          : 'Hidden until approved',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isVerified
                            ? AppColors.darkGreen
                            : AppColors.amberDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Admin Approval Flag (Firestore `verified`)',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
                subtitle: const Text(
                  'Demo toggle simulating Firestore admin approval',
                  style: TextStyle(fontSize: 12, color: AppColors.mutedText),
                ),
                value: isVerified,
                onChanged: (val) {
                  repo.setShopVerifiedFlag(
                    shopId: widget.shopId,
                    verified: val,
                  );
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Legal Documents Form
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.legalVerificationTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _shopNameCtrl,
                  decoration: const InputDecoration(labelText: 'Shop Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _ownerCtrl,
                  decoration: InputDecoration(labelText: l10n.owner),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _villageCtrl,
                        decoration: InputDecoration(labelText: l10n.village),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _timingsCtrl,
                        decoration: InputDecoration(labelText: l10n.timings),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // (a) Fertilizer / Seed License
                TextField(
                  controller: _licenseCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.fertilizerLicenseLabel,
                    prefixIcon: const Icon(
                      Icons.verified_user_outlined,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _DocUploadBox(
                  title: l10n.uploadDocumentPhoto,
                  fileName: _licenseDocPath,
                  onTap: () => _pickDocument(true),
                ),

                const SizedBox(height: 16),

                // (b) Shop Act / GST Registration
                TextField(
                  controller: _gstCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.gstOrShopActLabel,
                    prefixIcon: const Icon(
                      Icons.receipt_long_outlined,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _DocUploadBox(
                  title: l10n.uploadDocumentPhoto,
                  fileName: _gstDocPath,
                  onTap: () => _pickDocument(false),
                ),

                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.cloud_upload_outlined),
                  label: Text(l10n.submitForVerification),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // Seller Language Selector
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
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  children: [
                    ChoiceChip(
                      label: const Text('English'),
                      selected: currentLocale.languageCode == 'en',
                      onSelected: (_) => ref
                          .read(localeProvider.notifier)
                          .setLocale(const Locale('en')),
                    ),
                    ChoiceChip(
                      label: const Text('हिन्दी'),
                      selected: currentLocale.languageCode == 'hi',
                      onSelected: (_) => ref
                          .read(localeProvider.notifier)
                          .setLocale(const Locale('hi')),
                    ),
                    ChoiceChip(
                      label: const Text('मराठी'),
                      selected: currentLocale.languageCode == 'mr',
                      onSelected: (_) => ref
                          .read(localeProvider.notifier)
                          .setLocale(const Locale('mr')),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const KrishistockCopyrightFooter(),
      ],
    );
  }
}

class _DocUploadBox extends StatelessWidget {
  const _DocUploadBox({
    required this.title,
    required this.fileName,
    required this.onTap,
  });

  final String title;
  final String? fileName;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final uploaded = fileName != null && fileName!.isNotEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: uploaded ? AppColors.lightGreen : AppColors.scaffoldBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: uploaded ? AppColors.primaryGreen : AppColors.divider,
            width: 1.3,
          ),
        ),
        child: Row(
          children: [
            Icon(
              uploaded
                  ? Icons.check_circle_rounded
                  : Icons.add_a_photo_outlined,
              color: AppColors.primaryGreen,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                uploaded ? fileName! : title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: uploaded ? AppColors.darkGreen : AppColors.mutedText,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Pick',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppColors.primaryGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
