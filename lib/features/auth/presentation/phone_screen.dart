import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../profile/domain/app_user.dart';
import '../../profile/presentation/profile_providers.dart';

import '../../../core/config/build_flags.dart';
import '../../../core/router/session_redirect.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/language_sheet.dart';
import '../domain/phone_number.dart';
import 'auth_error_detail.dart';
import 'auth_error_text.dart';
import 'auth_providers.dart';
import 'google_button.dart';

/// Inscription / connexion : saisie du numéro de mobile.
class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  final _controller = TextEditingController();
  bool _showInvalid = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final phone = MoroccanPhone.normalize(_controller.text);
    if (phone == null) {
      setState(() => _showInvalid = true);
      return;
    }
    setState(() => _showInvalid = false);
    FocusScope.of(context).unfocus();
    final needsCode = await ref
        .read(phoneAuthControllerProvider.notifier)
        .sendCode(phone);
    if (needsCode && mounted) context.push(AppRoutes.loginCode);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final auth = ref.watch(phoneAuthControllerProvider);
    final reset = ref.watch(passwordResetProvider);

    final errorText = _showInvalid
        ? l10n.phoneInvalid
        : auth.error?.message(l10n);

    return Scaffold(
      appBar: AppBar(actions: const [LanguageButton(), SizedBox(width: 4)]),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppLogo(),
            ),
            const SizedBox(height: 20),
            Text(l10n.appName, style: text.displaySmall),
            const SizedBox(height: 6),
            Text(
              l10n.tagline,
              style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
            ),
            if (BuildFlags.testAuth) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: colors.error.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Mode test : numéro 600000001, code 123456',
                  textDirection: TextDirection.ltr,
                  style: text.bodySmall?.copyWith(color: colors.error),
                ),
              ),
            ],
            if (ref.watch(passwordResetProvider)) ...[
              const SizedBox(height: 16),
              Text(
                l10n.resetPasswordHint,
                key: const Key('reset-hint'),
                style: text.bodyMedium?.copyWith(color: colors.primary),
              ),
            ] else if (ref.watch(pendingRoleProvider) case final role?) ...[
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Chip(
                  key: const Key('signup-role'),
                  avatar: Icon(
                    role == UserRole.artisan
                        ? Icons.construction
                        : Icons.home_repair_service_outlined,
                    size: 18,
                  ),
                  label: Text(
                    role == UserRole.artisan
                        ? l10n.signUpAsArtisan
                        : l10n.signUpAsClient,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
            // Première méthode : Google (la plus simple). « Mot de passe
            // oublié » passe forcément par le numéro (SMS).
            if (!reset) ...[
              Text(l10n.methodGoogle, style: text.titleLarge),
              const SizedBox(height: 12),
              const GoogleSignInButton(),
              const SizedBox(height: 24),
              OrDivider(label: l10n.orWord),
              const SizedBox(height: 24),
            ],
            Text(
              reset ? l10n.phoneTitle : l10n.methodPhone,
              style: text.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              l10n.phoneSubtitle,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            // Un numéro de téléphone se lit toujours de gauche à droite,
            // même quand l'application est en arabe.
            Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                key: const Key('phone-field'),
                controller: _controller,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumberNational],
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')),
                  LengthLimitingTextInputFormatter(17),
                ],
                style: text.titleMedium?.copyWith(letterSpacing: 1),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                onChanged: (_) {
                  if (_showInvalid) setState(() => _showInvalid = false);
                },
                decoration: InputDecoration(
                  labelText: l10n.phoneLabel,
                  hintText: l10n.phoneHint,
                  errorText: errorText,
                  errorMaxLines: 2,
                  prefixIcon: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: 16,
                      end: 8,
                    ),
                    child: Text(
                      MoroccanPhone.countryCode,
                      style: text.titleMedium,
                    ),
                  ),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 0,
                    minHeight: 0,
                  ),
                ),
              ),
            ),
            if (!_showInvalid) AuthErrorDetail(auth.errorDetail),
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('send-code'),
              onPressed: auth.busy ? null : _submit,
              child: auth.busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.sendCode),
            ),
          ],
        ),
      ),
    );
  }
}
