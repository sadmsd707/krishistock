import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/auth_validator.dart';
import '../../../data/firebase/firebase_config.dart';
import '../../farmer/widgets/location_picker_sheet.dart';
import '../../providers/app_providers.dart';

/// Shared Farmer Login + "Don't have an account? Create new" form used both on
/// onboarding and inside the guest-reservation prompt sheet.
class FarmerAuthForm extends ConsumerStatefulWidget {
  const FarmerAuthForm({
    super.key,
    required this.onAuthenticated,
    this.titleOverride,
  });

  final VoidCallback onAuthenticated;
  final String? titleOverride;

  @override
  ConsumerState<FarmerAuthForm> createState() => _FarmerAuthFormState();
}

class _FarmerAuthFormState extends ConsumerState<FarmerAuthForm> {
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  late final TextEditingController _villageCtrl;

  bool _isCreateAccount = false;
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _villageCtrl = TextEditingController(
      text: ref.read(sessionProvider).locationName,
    );
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _villageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickVillage() async {
    await LocationPickerSheet.show(context);
    if (!mounted) return;
    _villageCtrl.text = ref.read(sessionProvider).locationName;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _errorText = null;
      _submitting = true;
    });

    try {
      if (_isCreateAccount) {
        if (_nameCtrl.text.trim().isEmpty) {
          throw StateError(l10n.enterNameError);
        }
        final digits = AuthValidator.cleanPhoneDigits(_phoneCtrl.text);
        if (digits.length != 10) {
          throw StateError(l10n.invalidMobile);
        }
        final village = _villageCtrl.text.trim();
        if (village.isEmpty) {
          throw StateError(l10n.enterLocationError);
        }
        await ref.read(sessionProvider.notifier).registerFarmer(
              username: _usernameCtrl.text,
              password: _passwordCtrl.text,
              name: _nameCtrl.text,
              phone: digits,
              village: village,
            );
      } else {
        await ref.read(sessionProvider.notifier).loginFarmer(
              username: _usernameCtrl.text,
              password: _passwordCtrl.text,
            );
      }
      if (!mounted) return;
      setState(() => _submitting = false);
      widget.onAuthenticated();
    } catch (e) {
      if (!mounted) return;
      final msg = e is StateError ? e.message : e.toString();
      setState(() {
        _submitting = false;
        _errorText = msg;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.titleOverride ??
              (_isCreateAccount ? l10n.createAccountTitle : l10n.loginTitle),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 14),
        if (_isCreateAccount) ...[
          TextField(
            controller: _nameCtrl,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.fullNameLabel,
              hintText: 'Suresh Deshpande',
              prefixIcon: const Icon(
                Icons.person_outline_rounded,
                color: AppColors.primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            maxLength: 10,
            decoration: InputDecoration(
              labelText: l10n.enterMobileHint,
              prefixText: '+91  ',
              prefixStyle: const TextStyle(
                color: AppColors.charcoal,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
              counterText: '',
              prefixIcon: const Icon(
                Icons.phone_android_rounded,
                color: AppColors.primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _villageCtrl,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.locationVillageLabel,
              hintText: 'Sinnar, Nashik',
              prefixIcon: const Icon(
                Icons.location_on_outlined,
                color: AppColors.primaryGreen,
              ),
              suffixIcon: TextButton(
                onPressed: _pickVillage,
                child: Text(l10n.changeLocation),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        TextField(
          controller: _usernameCtrl,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.usernameLabel,
            hintText: _isCreateAccount ? 'e.g. suresh_patil' : 'suresh',
            prefixIcon: const Icon(
              Icons.alternate_email_rounded,
              color: AppColors.primaryGreen,
            ),
            suffixIcon: (!_isCreateAccount && !FirebaseConfig.isFirebaseInitialized)
                ? TextButton(
                    onPressed: () {
                      _usernameCtrl.text = 'suresh';
                      _passwordCtrl.text = r'farmer123';
                      setState(() => _errorText = null);
                    },
                    child: const Text('Demo'),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _passwordCtrl,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submitting ? null : _submit(),
          decoration: InputDecoration(
            labelText: l10n.passwordLabel,
            prefixIcon: const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.primaryGreen,
            ),
            suffixIcon: IconButton(
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppColors.mutedText,
              ),
            ),
          ),
        ),
        if (_errorText != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.errorBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.errorRed.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              _errorText!,
              style: const TextStyle(
                color: AppColors.errorRed,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        ElevatedButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  _isCreateAccount
                      ? l10n.createAccountButton
                      : l10n.loginButton,
                ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _submitting
              ? null
              : () {
                  setState(() {
                    _isCreateAccount = !_isCreateAccount;
                    _errorText = null;
                    if (_isCreateAccount && _villageCtrl.text.trim().isEmpty) {
                      _villageCtrl.text =
                          ref.read(sessionProvider).locationName;
                    }
                  });
                },
          child: Text(
            _isCreateAccount
                ? l10n.alreadyHaveAccountLogin
                : l10n.dontHaveAccountCreateNew,
          ),
        ),
      ],
    );
  }
}

/// Shared Shopkeeper login form verifying fixed Shivshambhu credentials.
class ShopkeeperAuthForm extends ConsumerStatefulWidget {
  const ShopkeeperAuthForm({
    super.key,
    required this.onAuthenticated,
  });

  final VoidCallback onAuthenticated;

  @override
  ConsumerState<ShopkeeperAuthForm> createState() => _ShopkeeperAuthFormState();
}

class _ShopkeeperAuthFormState extends ConsumerState<ShopkeeperAuthForm> {
  final TextEditingController _usernameCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _errorText = null;
      _submitting = true;
    });
    try {
      await ref.read(sessionProvider.notifier).loginShopkeeper(
            username: _usernameCtrl.text,
            password: _passwordCtrl.text,
          );
      if (!mounted) return;
      setState(() => _submitting = false);
      widget.onAuthenticated();
    } catch (e) {
      if (!mounted) return;
      final msg = e is StateError ? e.message : e.toString();
      setState(() {
        _submitting = false;
        _errorText = msg;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.sellerLoginTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _usernameCtrl,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: l10n.usernameLabel,
            hintText: AppConstants.shopkeeperUsername,
            prefixIcon: const Icon(
              Icons.storefront_outlined,
              color: AppColors.primaryGreen,
            ),
            suffixIcon: !FirebaseConfig.isFirebaseInitialized
                ? TextButton(
                    onPressed: () {
                      _usernameCtrl.text = AppConstants.shopkeeperUsername;
                      _passwordCtrl.text = AppConstants.shopkeeperPassword;
                      setState(() => _errorText = null);
                    },
                    child: const Text('Demo'),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _passwordCtrl,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submitting ? null : _submit(),
          decoration: InputDecoration(
            labelText: l10n.passwordLabel,
            prefixIcon: const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.primaryGreen,
            ),
            suffixIcon: IconButton(
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: AppColors.mutedText,
              ),
            ),
          ),
        ),
        if (_errorText != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.errorBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.errorRed.withValues(alpha: 0.4),
              ),
            ),
            child: Text(
              _errorText!,
              style: const TextStyle(
                color: AppColors.errorRed,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        ElevatedButton.icon(
          onPressed: _submitting ? null : _submit,
          icon: _submitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.login_rounded, size: 20),
          label: Text(l10n.loginAsShopkeeper),
        ),
      ],
    );
  }
}
