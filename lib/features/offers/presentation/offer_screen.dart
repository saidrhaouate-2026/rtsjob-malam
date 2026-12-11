import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../artisan/presentation/artisan_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_providers.dart';
import '../../requests/presentation/request_widgets.dart';
import '../domain/offer.dart';
import 'counter_offer_widgets.dart';
import '../../media/presentation/media_widgets.dart';

/// Proposer son prix (écran 7).
class OfferScreen extends ConsumerStatefulWidget {
  const OfferScreen({super.key, required this.requestId, this.initialPrice});

  final String requestId;

  /// Prix de départ (ex. « Accepter le prix du client »).
  final int? initialPrice;

  @override
  ConsumerState<OfferScreen> createState() => _OfferScreenState();
}

class _OfferScreenState extends ConsumerState<OfferScreen> {
  final _message = TextEditingController();
  int? _price;
  int _eta = 30;
  bool _loadedExisting = false;
  bool _busy = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  /// Reprend l'offre déjà envoyée (une seule fois, au premier affichage).
  void _prefill(ServiceRequest request, Offer? existing) {
    if (_loadedExisting) return;
    _loadedExisting = true;
    if (existing != null && existing.isEditable) {
      _price = existing.price;
      _eta = existing.etaMinutes;
      _message.text = existing.message;
    } else {
      _price =
          widget.initialPrice ?? OfferRules.initialPrice(request.clientPrice);
    }
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final draft = OfferDraft(
      price: _price!,
      etaMinutes: _eta,
      message: _message.text,
    );
    if (!OfferRules.isValid(draft)) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(offerRepositoryProvider)
          .submit(
            widget.requestId,
            draft,
            artisan: ref.read(currentArtisanProvider).value!,
            artisanName: ref.read(currentUserProvider).value?.name ?? '',
            artisanPhone: ref.read(currentUserProvider).value?.phone ?? '',
            artisanPhoto: ref.read(currentUserProvider).value?.photoUrl,
          );
      messenger.showSnackBar(SnackBar(content: Text(l10n.offerSent)));
      if (mounted) context.pop();
    } catch (e) {
      showErrorSnackBar(messenger, l10n.offerError, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _withdraw() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(offerRepositoryProvider)
          .withdraw(
            widget.requestId,
            ref.read(authRepositoryProvider).currentUid!,
          );
      messenger.showSnackBar(SnackBar(content: Text(l10n.offerWithdrawn)));
      if (mounted) context.pop();
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Prix tapé au clavier (ex. 1 000 DH), entre 10 et 100 000 DH.
  Future<void> _typePrice(int current) async {
    final value = await showDialog<int>(
      context: context,
      builder: (_) => _PriceDialog(initial: current),
    );
    if (value != null && mounted) setState(() => _price = value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final requestAsync = ref.watch(requestProvider(widget.requestId));
    final offerAsync = ref.watch(myOfferProvider(widget.requestId));
    final now = ref.watch(clockProvider)();

    final request = requestAsync.value;
    if (request == null || offerAsync.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.offerTitle)),
        body: Center(
          child: requestAsync.isLoading || offerAsync.isLoading
              ? const CircularProgressIndicator()
              : Text(l10n.requestNotFound),
        ),
      );
    }
    final existing = offerAsync.value;
    _prefill(request, existing);
    final price = _price!;
    final editing = existing != null && existing.isEditable;
    // Offre refusée par le client ou retirée : plus possible d'en renvoyer une.
    final closed =
        existing != null &&
        (existing.status == OfferStatus.declined ||
            existing.status == OfferStatus.withdrawn);
    final open = request.acceptsOffers(now) && !closed;

    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(title, style: text.titleMedium),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.offerTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            // ---------- La demande ----------
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(request.trade.icon, color: colors.primary),
                        const SizedBox(width: 10),
                        Text(
                          request.trade.label(l10n),
                          style: text.titleMedium,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(request.description, style: text.bodyMedium),
                    RequestMediaView(request: request),
                    const SizedBox(height: 4),
                    InfoRow(icon: Icons.place_outlined, text: request.address),
                    InfoRow(
                      icon: Icons.payments_outlined,
                      text: request.clientPrice == null
                          ? l10n.noPriceProposed
                          : l10n.clientProposes(request.clientPrice!),
                    ),
                  ],
                ),
              ),
            ),
            if (open && existing != null && existing.hasPendingCounter)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: CounterOfferBanner(
                  offer: existing,
                  onAnswered: (accepted) {
                    if (accepted) {
                      setState(() => _price = existing.counterPrice);
                    }
                  },
                ),
              ),
            if (closed)
              Container(
                key: const Key('offer-closed'),
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.error.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                ),
                child: Row(
                  children: [
                    Icon(Icons.block, color: colors.error),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        existing.status == OfferStatus.declined
                            ? l10n.offerAlreadyDeclined
                            : l10n.offerAlreadyWithdrawn,
                        style: text.bodyLarge,
                      ),
                    ),
                  ],
                ),
              )
            else if (!open)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(
                  l10n.requestNoLongerOpen,
                  style: text.bodyMedium?.copyWith(color: colors.error),
                ),
              ),

            // ---------- Prix ----------
            section(l10n.yourPrice),
            Row(
              children: [
                _RoundButton(
                  key: const Key('price-minus'),
                  icon: Icons.remove,
                  tooltip: l10n.decreasePrice,
                  onPressed: price > OfferRules.minPrice
                      ? () =>
                            setState(() => _price = OfferRules.decrease(price))
                      : null,
                ),
                Expanded(
                  // Toucher le prix permet aussi de le saisir au clavier.
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => _typePrice(price),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        l10n.priceInDirhams(price),
                        key: const Key('price-value'),
                        textAlign: TextAlign.center,
                        style: text.displaySmall?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                _RoundButton(
                  key: const Key('price-plus'),
                  icon: Icons.add,
                  tooltip: l10n.increasePrice,
                  onPressed: price < OfferRules.maxPrice
                      ? () =>
                            setState(() => _price = OfferRules.increase(price))
                      : null,
                ),
              ],
            ),
            Center(
              child: TextButton.icon(
                key: const Key('price-edit'),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(l10n.typePrice),
                onPressed: () => _typePrice(price),
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final p in OfferRules.shortcuts(request.clientPrice))
                  ChoiceChip(
                    key: Key('shortcut-$p'),
                    label: Text(l10n.priceInDirhams(p)),
                    selected: price == p,
                    onSelected: (_) => setState(() => _price = p),
                  ),
              ],
            ),

            // ---------- Délai ----------
            section(l10n.etaLabel),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in OfferRules.etaChoices)
                  ChoiceChip(
                    key: Key('eta-$m'),
                    label: Text(l10n.etaMinutes(m)),
                    selected: _eta == m,
                    onSelected: (_) => setState(() => _eta = m),
                  ),
              ],
            ),

            // ---------- Message ----------
            section(l10n.offerMessageLabel),
            TextField(
              key: const Key('offer-message'),
              controller: _message,
              maxLength: OfferRules.messageMax,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.offerMessageHint),
            ),
            Text(
              l10n.laborOnlyNote,
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('send-offer'),
              onPressed: open && !_busy ? _send : null,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: Text(editing ? l10n.updateOffer : l10n.sendOffer),
            ),
            if (editing) ...[
              const SizedBox(height: 8),
              TextButton(
                key: const Key('withdraw-offer'),
                onPressed: _busy ? null : _withdraw,
                style: TextButton.styleFrom(foregroundColor: colors.error),
                child: Text(l10n.withdrawOffer),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Bouton rond −/+ (zone tactile 56 px).
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 56,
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
}

/// Fenêtre « Saisir mon prix » (clavier numérique).
class _PriceDialog extends StatefulWidget {
  const _PriceDialog({required this.initial});

  final int initial;

  @override
  State<_PriceDialog> createState() => _PriceDialogState();
}

class _PriceDialogState extends State<_PriceDialog> {
  late final _controller = TextEditingController(text: '${widget.initial}');
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, int.parse(_controller.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.typePriceTitle),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: const Key('price-input'),
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          decoration: const InputDecoration(suffixText: 'DH'),
          validator: (v) {
            final n = int.tryParse(v ?? '');
            return n == null ||
                    n < OfferRules.minPrice ||
                    n > OfferRules.maxPrice
                ? l10n.priceInvalid
                : null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('price-input-ok'),
          onPressed: _submit,
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    );
  }
}
