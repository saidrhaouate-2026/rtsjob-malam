import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/session_redirect.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/app_logo.dart';
import '../../../shared/widgets/language_sheet.dart';
import '../../profile/presentation/profile_providers.dart';
import '../data/auth_repository.dart';
import '../domain/phone_number.dart';
import 'auth_error_detail.dart';
import 'auth_error_text.dart';
import 'auth_providers.dart';
import 'google_button.dart';

/// Champ mot de passe avec le bouton « afficher / masquer ».
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.onSubmitted,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction textInputAction;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: widget.textInputAction,
      inputFormatters: [
        LengthLimitingTextInputFormatter(PhonePassword.maxLength),
      ],
      onFieldSubmitted: widget.onSubmitted,
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.label,
        errorMaxLines: 2,
        suffixIcon: IconButton(
          tooltip: _hidden ? l10n.showPassword : l10n.hidePassword,
          icon: Icon(
            _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
    );
  }
}

/// Règles communes : longueur et confirmation.
String? validatePassword(AppLocalizations l10n, String? v) =>
    PhonePassword.isValid(v ?? '') ? null : l10n.passwordTooShort;

/// Connexion : numéro + mot de passe (pas de SMS).
class PasswordLoginScreen extends ConsumerStatefulWidget {
  const PasswordLoginScreen({super.key});

  @override
  ConsumerState<PasswordLoginScreen> createState() =>
      _PasswordLoginScreenState();
}

class _PasswordLoginScreenState extends ConsumerState<PasswordLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  AuthException? _error;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .signInWithPassword(
            MoroccanPhone.normalize(_phone.text)!,
            _password.text,
          );
      // La navigation vers l'accueil se fait automatiquement.
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _forgot() {
    ref.read(pendingRoleProvider.notifier).set(null);
    ref.read(passwordResetProvider.notifier).set(true);
    context.push(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(actions: const [LanguageButton(), SizedBox(width: 4)]),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppLogo(),
                ),
                const SizedBox(height: 20),
                Text(l10n.signIn, style: text.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  l10n.signInSubtitle,
                  style: text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                const GoogleSignInButton(),
                const SizedBox(height: 20),
                OrDivider(label: l10n.orWithPhone),
                const SizedBox(height: 20),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: TextFormField(
                    key: const Key('login-phone-field'),
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    autofillHints: const [
                      AutofillHints.telephoneNumberNational,
                    ],
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]')),
                      LengthLimitingTextInputFormatter(17),
                    ],
                    textInputAction: TextInputAction.next,
                    validator: (v) => MoroccanPhone.normalize(v ?? '') == null
                        ? l10n.errorInvalidPhone
                        : null,
                    decoration: InputDecoration(
                      labelText: l10n.phoneLabel,
                      hintText: l10n.phoneHint,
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
                const SizedBox(height: 14),
                PasswordField(
                  key: const Key('login-password-field'),
                  controller: _password,
                  label: l10n.passwordLabel,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (v) =>
                      (v ?? '').isEmpty ? l10n.passwordTooShort : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!.failure.message(l10n),
                    key: const Key('login-error'),
                    style: text.bodyMedium?.copyWith(color: colors.error),
                  ),
                  AuthErrorDetail(_error!.debugMessage),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  key: const Key('login-submit'),
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.signIn),
                ),
                const SizedBox(height: 8),
                TextButton(
                  key: const Key('forgot-password'),
                  onPressed: _forgot,
                  child: Text(l10n.forgotPassword),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Créer un mot de passe (ancien compte, mot de passe oublié) ou le changer
/// depuis le profil ([change]).
class SetPasswordScreen extends ConsumerStatefulWidget {
  const SetPasswordScreen({super.key, this.change = false});

  final bool change;

  @override
  ConsumerState<SetPasswordScreen> createState() => _SetPasswordScreenState();
}

class _SetPasswordScreenState extends ConsumerState<SetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  AuthException? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).setPassword(_password.text);
      ref.read(passwordResetProvider.notifier).set(false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.passwordSaved)));
      if (widget.change && mounted && context.canPop()) context.pop();
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final reset = ref.watch(passwordResetProvider);
    final title = widget.change || reset
        ? l10n.newPasswordTitle
        : l10n.createPasswordTitle;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        automaticallyImplyLeading: widget.change,
      ),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.passwordExplain,
                  style: text.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                PasswordField(
                  key: const Key('new-password-field'),
                  controller: _password,
                  label: l10n.passwordLabel,
                  validator: (v) => validatePassword(l10n, v),
                ),
                const SizedBox(height: 14),
                PasswordField(
                  key: const Key('confirm-password-field'),
                  controller: _confirm,
                  label: l10n.passwordConfirmLabel,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (v) =>
                      v == _password.text ? null : l10n.passwordMismatch,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!.failure.message(l10n),
                    style: text.bodyMedium?.copyWith(color: colors.error),
                  ),
                  AuthErrorDetail(_error!.debugMessage),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  key: const Key('save-password'),
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.save),
                ),
                if (!widget.change) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    key: const Key('set-password-sign-out'),
                    onPressed: () async {
                      ref.read(passwordResetProvider.notifier).set(false);
                      await ref.read(authRepositoryProvider).signOut();
                    },
                    child: Text(l10n.signOut),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
