import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../tracking/presentation/tracking_widgets.dart' show openExternal;
import '../domain/app_user.dart';
import 'profile_providers.dart';

/// Case « J'accepte les Conditions d'utilisation et la Politique de
/// confidentialité », avec les deux liens. Obligatoire.
class TermsCheckbox extends StatefulWidget {
  const TermsCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.showError = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final bool showError;

  @override
  State<TermsCheckbox> createState() => _TermsCheckboxState();
}

class _TermsCheckboxState extends State<TermsCheckbox> {
  late final _conditions = TapGestureRecognizer()
    ..onTap = () => openExternal(context, Terms.conditionsUri);
  late final _privacy = TapGestureRecognizer()
    ..onTap = () => openExternal(context, Terms.privacyUri);

  @override
  void dispose() {
    _conditions.dispose();
    _privacy.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final link = TextStyle(
      color: colors.primary,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              key: const Key('terms-checkbox'),
              value: widget.value,
              onChanged: (v) => widget.onChanged(v ?? false),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text.rich(
                  TextSpan(
                    style: text.bodyMedium,
                    children: [
                      TextSpan(text: l10n.termsAcceptPrefix),
                      TextSpan(
                        text: l10n.termsConditions,
                        style: link,
                        recognizer: _conditions,
                      ),
                      TextSpan(text: l10n.termsAnd),
                      TextSpan(
                        text: l10n.termsPrivacy,
                        style: link,
                        recognizer: _privacy,
                      ),
                      TextSpan(text: l10n.termsDataConsent),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (widget.showError)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, top: 4),
            child: Text(
              l10n.termsRequired,
              style: text.bodySmall?.copyWith(color: colors.error),
            ),
          ),
      ],
    );
  }
}

/// Comptes créés avant l'acceptation obligatoire (ou nouvelle version des
/// conditions) : acceptation avant de continuer.
class TermsScreen extends ConsumerStatefulWidget {
  const TermsScreen({super.key});

  @override
  ConsumerState<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends ConsumerState<TermsScreen> {
  bool _accepted = false;
  bool _showError = false;
  bool _busy = false;

  Future<void> _accept() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!_accepted) {
      setState(() => _showError = true);
      return;
    }
    final uid = ref.read(authRepositoryProvider).currentUid;
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      await ref.read(userRepositoryProvider).acceptTerms(uid);
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.termsTitle),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.termsIntro, style: text.bodyLarge),
              const SizedBox(height: 16),
              TermsCheckbox(
                value: _accepted,
                showError: _showError,
                onChanged: (v) => setState(() {
                  _accepted = v;
                  _showError = false;
                }),
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('accept-terms'),
                onPressed: _busy ? null : _accept,
                child: _busy
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.termsAcceptButton),
              ),
              const SizedBox(height: 8),
              TextButton(
                key: const Key('terms-sign-out'),
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
                child: Text(l10n.signOut),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
