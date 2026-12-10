import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../artisan/presentation/artisan_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/offer.dart';

/// Fenêtre « Proposer votre prix » (client) : renvoie le prix choisi, ou null.
Future<int?> showCounterDialog(
  BuildContext context, {
  required Offer offer,
  int? clientPrice,
}) => showDialog<int>(
  context: context,
  builder: (_) => _CounterDialog(offer: offer, clientPrice: clientPrice),
);

class _CounterDialog extends StatefulWidget {
  const _CounterDialog({required this.offer, this.clientPrice});

  final Offer offer;
  final int? clientPrice;

  @override
  State<_CounterDialog> createState() => _CounterDialogState();
}

class _CounterDialogState extends State<_CounterDialog> {
  late int _price = OfferRules.initialCounter(
    widget.offer.price,
    widget.clientPrice,
  );
  late final _controller = TextEditingController(text: '$_price');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _valid => OfferRules.isValidCounter(_price, widget.offer.price);

  void _set(int value) {
    setState(() => _price = value);
    _controller.text = '$value';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final o = widget.offer;
    final max = o.price - 1;
    return AlertDialog(
      title: Text(l10n.counterDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.counterDialogBody(o.artisanName, o.price)),
          const SizedBox(height: 16),
          Row(
            children: [
              _StepButton(
                key: const Key('counter-minus'),
                icon: Icons.remove,
                tooltip: l10n.decreasePrice,
                onPressed: _price - OfferRules.step >= OfferRules.minPrice
                    ? () => _set(_price - OfferRules.step)
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const Key('counter-input'),
                  controller: _controller,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  style: text.headlineSmall?.copyWith(color: colors.primary),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: const InputDecoration(suffixText: 'DH'),
                  onChanged: (v) =>
                      setState(() => _price = int.tryParse(v) ?? 0),
                ),
              ),
              const SizedBox(width: 8),
              _StepButton(
                key: const Key('counter-plus'),
                icon: Icons.add,
                tooltip: l10n.increasePrice,
                onPressed: _price + OfferRules.step <= max
                    ? () => _set(_price + OfferRules.step)
                    : null,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _price >= o.price || _price < OfferRules.minPrice
                ? l10n.priceInvalid
                : l10n.counterLeft(o.countersLeft),
            style: text.bodySmall?.copyWith(
              color: _valid ? colors.onSurfaceVariant : colors.error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('counter-send'),
          onPressed: _valid ? () => Navigator.pop(context, _price) : null,
          child: Text(l10n.counterSend),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 48,
    child: IconButton.outlined(
      tooltip: tooltip,
      style: IconButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
        ),
      ),
      icon: Icon(icon),
      onPressed: onPressed,
    ),
  );
}

/// Côté artisan : le client propose un autre prix → accepter ou garder le sien.
class CounterOfferBanner extends ConsumerStatefulWidget {
  const CounterOfferBanner({super.key, required this.offer, this.onAnswered});

  final Offer offer;

  /// Appelé après la réponse (true = prix du client accepté).
  final ValueChanged<bool>? onAnswered;

  @override
  ConsumerState<CounterOfferBanner> createState() => _CounterOfferBannerState();
}

class _CounterOfferBannerState extends ConsumerState<CounterOfferBanner> {
  bool _busy = false;

  Future<void> _answer(bool accept) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(currentUserProvider).value;
    setState(() => _busy = true);
    try {
      await ref
          .read(offerRepositoryProvider)
          .answerCounter(
            widget.offer,
            accept: accept,
            artisan: ref.read(currentArtisanProvider).value!,
            artisanName: user?.name ?? '',
            artisanPhone: user?.phone ?? '',
            artisanPhoto: user?.photoUrl,
          );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            accept ? l10n.counterAcceptedSnack : l10n.counterKeptSnack,
          ),
        ),
      );
      widget.onAnswered?.call(accept);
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
    final colors = Theme.of(context).colorScheme;
    final o = widget.offer;
    final counter = o.counterPrice!;
    return Container(
      key: Key('counter-banner-${o.requestId}'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
        border: Border.all(color: colors.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.handshake_outlined, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.counterReceived(counter),
                  style: text.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.counterReceivedHint(o.price),
            style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          FilledButton(
            key: Key('accept-counter-${o.requestId}'),
            onPressed: _busy ? null : () => _answer(true),
            child: Text(l10n.acceptCounter(counter)),
          ),
          const SizedBox(height: 6),
          OutlinedButton(
            key: Key('keep-price-${o.requestId}'),
            onPressed: _busy ? null : () => _answer(false),
            child: Text(l10n.keepMyPrice),
          ),
        ],
      ),
    );
  }
}
