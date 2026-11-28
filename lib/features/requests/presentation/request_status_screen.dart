import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/session_redirect.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/service_request.dart';
import 'request_providers.dart';
import 'request_widgets.dart';
import '../../../shared/widgets/error_snackbar.dart';

/// Demande envoyée : récapitulatif, compte à rebours, annulation.
/// Les offres des artisans s'afficheront ici (étape 5).
class RequestStatusScreen extends ConsumerStatefulWidget {
  const RequestStatusScreen({super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<RequestStatusScreen> createState() =>
      _RequestStatusScreenState();
}

class _RequestStatusScreenState extends ConsumerState<RequestStatusScreen> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // Rafraîchit le compte à rebours chaque seconde.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _cancel() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.cancelConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.keepRequest),
          ),
          TextButton(
            key: const Key('confirm-cancel'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.cancelConfirmYes),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(requestRepositoryProvider).cancel(widget.requestId);
      messenger.showSnackBar(SnackBar(content: Text(l10n.requestCancelled)));
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(requestProvider(widget.requestId));
    final now = ref.watch(clockProvider)();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.requestSentTitle),
        leading: BackButton(
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.clientHome),
        ),
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.requestNotFound)),
        data: (request) => request == null
            ? Center(child: Text(l10n.requestNotFound))
            : _Body(request: request, now: now, onCancel: _cancel),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.request,
    required this.now,
    required this.onCancel,
  });

  final ServiceRequest request;
  final DateTime now;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final open = request.status == RequestStatus.open;
    final remaining = request.expiresAt.difference(now);
    final total = ServiceRequest.openDuration.inSeconds;
    final progress = (remaining.inSeconds / total).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        // ---------- En attente des offres ----------
        if (open)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!request.isExpired(now)) ...[
                    Row(
                      children: [
                        SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            l10n.waitingOffers,
                            style: text.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        backgroundColor: colors.outline,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.offersOpenFor(formatCountdown(remaining)),
                      key: const Key('countdown'),
                      style: text.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ] else ...[
                    Text(l10n.requestExpired, style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      l10n.requestExpiredHint,
                      style: text.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const Divider(height: 28),
                  Row(
                    children: [
                      Icon(
                        Icons.local_offer_outlined,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.offersAppearHere,
                          style: text.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),

        // ---------- Récapitulatif ----------
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(
                          AppSizes.radiusSmall,
                        ),
                      ),
                      child: Icon(request.trade.icon, color: colors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        request.trade.label(l10n),
                        style: text.titleLarge,
                      ),
                    ),
                    StatusChip(request.status),
                  ],
                ),
                const SizedBox(height: 14),
                Text(request.description, style: text.bodyLarge),
                const Divider(height: 28),
                InfoRow(icon: Icons.place_outlined, text: request.address),
                InfoRow(
                  icon: Icons.schedule,
                  text: whenLabel(context, request.when),
                ),
                InfoRow(
                  icon: Icons.payments_outlined,
                  text: request.clientPrice == null
                      ? l10n.noPriceProposed
                      : '${l10n.proposedPrice} : '
                            '${l10n.priceInDirhams(request.clientPrice!)}',
                ),
              ],
            ),
          ),
        ),
        if (open) ...[
          const SizedBox(height: 20),
          OutlinedButton.icon(
            key: const Key('cancel-request'),
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(foregroundColor: colors.error),
            icon: const Icon(Icons.close),
            label: Text(l10n.cancelRequest),
          ),
        ],
      ],
    );
  }
}
