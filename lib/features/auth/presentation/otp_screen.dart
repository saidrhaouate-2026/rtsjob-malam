import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../domain/phone_number.dart';
import 'auth_error_detail.dart';
import 'auth_error_text.dart';
import 'auth_providers.dart';

/// Saisie du code reçu par SMS.
class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  static const codeLength = 6;
  static const resendDelay = 60;

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _controller = TextEditingController();
  Timer? _timer;
  int _secondsLeft = OtpScreen.resendDelay;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = OtpScreen.resendDelay);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) t.cancel();
      setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final code = _controller.text.trim();
    if (code.length != OtpScreen.codeLength) return;
    ref.read(phoneAuthControllerProvider.notifier).confirmCode(code);
  }

  Future<void> _resend() async {
    final phone = ref.read(phoneAuthControllerProvider).phone;
    if (phone == null) return;
    _controller.clear();
    final sent = await ref
        .read(phoneAuthControllerProvider.notifier)
        .sendCode(phone, resend: true);
    if (sent && mounted) _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final auth = ref.watch(phoneAuthControllerProvider);
    // Espaces insécables : le numéro ne se coupe pas en fin de ligne.
    final phone = auth.phone == null
        ? ''
        : MoroccanPhone.format(auth.phone!).replaceAll(' ', '\u00A0');

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(l10n.codeTitle, style: text.headlineMedium),
            const SizedBox(height: 8),
            Text(
              // Le numéro reste lisible de gauche à droite en arabe.
              l10n.codeSentTo('\u2066$phone\u2069'),
              style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            Directionality(
              textDirection: TextDirection.ltr,
              child: TextField(
                key: const Key('code-field'),
                controller: _controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                textAlign: TextAlign.center,
                maxLength: OtpScreen.codeLength,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: text.headlineMedium?.copyWith(letterSpacing: 12),
                onChanged: (value) {
                  if (value.length == OtpScreen.codeLength) _submit();
                },
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '······',
                  labelText: l10n.codeLabel,
                  errorText: auth.error?.message(l10n),
                  errorMaxLines: 2,
                ),
              ),
            ),
            AuthErrorDetail(auth.errorDetail),
            const SizedBox(height: 20),
            FilledButton(
              key: const Key('verify-code'),
              onPressed: auth.busy ? null : _submit,
              child: auth.busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.verify),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _secondsLeft > 0 || auth.busy ? null : _resend,
              child: Text(
                _secondsLeft > 0
                    ? l10n.resendIn(_secondsLeft)
                    : l10n.resendCode,
              ),
            ),
            TextButton(
              onPressed: () {
                ref.read(phoneAuthControllerProvider.notifier).reset();
                context.pop();
              },
              child: Text(l10n.changeNumber),
            ),
          ],
        ),
      ),
    );
  }
}
