import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../chat/presentation/chat_entry_widgets.dart';
import '../../moderation/domain/moderation.dart';
import '../domain/tracked_position.dart';
import '../../moderation/presentation/moderation_widgets.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../artisan/presentation/artisan_providers.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../offers/domain/offer.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_providers.dart';
import '../../requests/presentation/request_widgets.dart';
import '../domain/mission_flow.dart';
import 'tracking_widgets.dart';
import '../../media/presentation/media_widgets.dart';

/// Mission de l'artisan (suivi côté artisan) : en route → code → terminé.
class MissionScreen extends ConsumerStatefulWidget {
  const MissionScreen({super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends ConsumerState<MissionScreen> {
  bool _busy = false;

  /// Partage de la position pendant « En route » (écran ouvert).
  StreamSubscription<GeoLocation>? _sharing;
  DateTime? _lastSent;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      requestProvider(widget.requestId),
      (_, next) => _syncSharing(next.value),
      fireImmediately: true,
    );
  }

  void _syncSharing(ServiceRequest? r) {
    final onTheWay = r?.status == RequestStatus.onTheWay;
    if (onTheWay && _sharing == null) {
      _sharing = ref.read(locationServiceProvider).positionStream().listen((
        at,
      ) {
        final now = DateTime.now();
        final last = _lastSent;
        if (last != null &&
            now.difference(last) < TrackedPosition.minInterval) {
          return;
        }
        _lastSent = now;
        ref
            .read(requestRepositoryProvider)
            .shareArtisanPosition(widget.requestId, at)
            .ignore();
      }, onError: (_) {});
    } else if (!onTheWay && _sharing != null) {
      _sharing?.cancel();
      _sharing = null;
    }
  }

  @override
  void dispose() {
    _sharing?.cancel();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _enterCode() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _CodeDialog(),
    );
    if (code == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(requestRepositoryProvider)
          .arriveWithCode(widget.requestId, code);
    } catch (e) {
      // Code faux : les règles de sécurité refusent la mise à jour.
      messenger.showSnackBar(SnackBar(content: Text(l10n.wrongCode)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish(int price) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.finishConfirmTitle),
        content: Text(l10n.finishConfirmBody(price)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.keepRequest),
          ),
          FilledButton(
            key: const Key('confirm-finish'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.confirmButton),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _run(
      () => ref
          .read(requestRepositoryProvider)
          .markDone(
            widget.requestId,
            artisanId: ref.read(authRepositoryProvider).currentUid!,
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final request = ref.watch(requestProvider(widget.requestId)).value;
    final Offer? offer = ref.watch(myOfferProvider(widget.requestId)).value;
    final clientPhone = ref.watch(clientPhoneProvider(widget.requestId)).value;

    if (request == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.missionTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final status = request.status;
    final price = request.agreedPrice ?? offer?.price ?? 0;

    Widget? action = switch (status) {
      RequestStatus.assigned => FilledButton.icon(
        key: const Key('on-the-way'),
        onPressed: _busy
            ? null
            : () => _run(
                () => ref
                    .read(requestRepositoryProvider)
                    .markOnTheWay(widget.requestId),
              ),
        icon: const Icon(Icons.directions_car),
        label: Text(l10n.imOnTheWay),
      ),
      RequestStatus.onTheWay => FilledButton.icon(
        key: const Key('arrived'),
        onPressed: _busy ? null : _enterCode,
        icon: const Icon(Icons.pin_outlined),
        label: Text(l10n.imArrived),
      ),
      RequestStatus.onSite => FilledButton.icon(
        key: const Key('finish'),
        onPressed: _busy ? null : () => _finish(price),
        icon: const Icon(Icons.task_alt),
        label: Text(l10n.finishJob),
      ),
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.missionTitle),
        actions: [
          ModerationMenu(
            targetUid: request.clientId,
            targetName: l10n.clientOfRequest(request.trade.label(l10n)),
            kind: ReportKind.request,
            refId: request.id,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (status == RequestStatus.cancelled)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.missionCancelled, style: text.titleMedium),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TrackingStepper(status: status),
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(request.trade.icon, color: colors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          request.trade.label(l10n),
                          style: text.titleMedium,
                        ),
                      ),
                      StatusChip(status),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(request.description, style: text.bodyLarge),
                  RequestMediaView(request: request),
                  const SizedBox(height: 6),
                  InfoRow(icon: Icons.place_outlined, text: request.address),
                  InfoRow(
                    icon: Icons.schedule,
                    text: whenLabel(context, request.when),
                  ),
                  if (request.location != null &&
                      MissionFlow.isActive(status)) ...[
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const Key('directions'),
                      onPressed: () => openExternal(
                        context,
                        ContactLinks.directions(request.location!),
                      ),
                      icon: const Icon(Icons.map_outlined),
                      label: Text(l10n.directionsButton),
                    ),
                  ],
                  if (MissionFlow.isActive(status)) ...[
                    const Divider(height: 28),
                    Text(l10n.clientLabel, style: text.titleMedium),
                    const SizedBox(height: 8),
                    ContactButtons(phone: clientPhone),
                    const SizedBox(height: 4),
                    AskClientButton(requestId: widget.requestId),
                  ],
                  if (price > 0) ...[
                    const Divider(height: 28),
                    PriceDetail(price: price),
                  ],
                ],
              ),
            ),
          ),
          if (status == RequestStatus.onTheWay) ...[
            const SizedBox(height: 12),
            Row(
              key: const Key('sharing-position'),
              children: [
                Icon(
                  Icons.share_location,
                  size: 18,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.sharingPosition,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action],
          if (status == RequestStatus.done) ...[
            const SizedBox(height: 12),
            ReviewCard(
              request: request,
              toUid: request.clientId,
              title: l10n.rateClientTitle,
              artisanRated: false,
            ),
          ],
        ],
      ),
    );
  }
}

/// Saisie du code de début à 4 chiffres.
class _CodeDialog extends StatefulWidget {
  const _CodeDialog();

  @override
  State<_CodeDialog> createState() => _CodeDialogState();
}

class _CodeDialogState extends State<_CodeDialog> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      title: Text(l10n.enterCodeTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.enterCodeHint, style: text.bodyMedium),
          const SizedBox(height: 16),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              key: const Key('code-input'),
              controller: _code,
              autofocus: true,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 4,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: text.headlineMedium?.copyWith(letterSpacing: 12),
              decoration: const InputDecoration(counterText: ''),
              onChanged: (_) => setState(() {}),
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
          key: const Key('confirm-code'),
          onPressed: StartCode.isValid(_code.text)
              ? () => Navigator.pop(context, _code.text)
              : null,
          child: Text(l10n.confirmButton),
        ),
      ],
    );
  }
}
