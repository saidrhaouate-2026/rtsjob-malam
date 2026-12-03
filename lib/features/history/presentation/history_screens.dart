import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/session_redirect.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../artisan/presentation/artisan_providers.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_providers.dart';
import '../../requests/presentation/request_widgets.dart';

/// « Mes demandes » : toutes les demandes du client.
class MyRequestsScreen extends ConsumerWidget {
  const MyRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final list = ref.watch(myRequestsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myRequestsTitle)),
      body: _HistoryList(
        async: list,
        empty: l10n.myRequestsEmpty,
        onOpen: (r) => context.push(AppRoutes.clientRequest(r.id)),
      ),
    );
  }
}

/// « Mes interventions » : toutes les missions de l'artisan.
class MyJobsScreen extends ConsumerWidget {
  const MyJobsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final list = ref
        .watch(assignedToMeProvider)
        .whenData(
          (l) => [...l]
            ..sort(
              (a, b) => (b.createdAt ?? b.expiresAt).compareTo(
                a.createdAt ?? a.expiresAt,
              ),
            ),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myJobsTitle)),
      body: _HistoryList(
        async: list,
        empty: l10n.myJobsEmpty,
        onOpen: (r) => context.push(AppRoutes.artisanMission(r.id)),
      ),
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({
    required this.async,
    required this.empty,
    required this.onOpen,
  });

  final AsyncValue<List<ServiceRequest>> async;
  final String empty;
  final ValueChanged<ServiceRequest> onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final requests = async.value;
    if (requests == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (requests.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            empty,
            key: const Key('history-empty'),
            textAlign: TextAlign.center,
            style: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: requests.length,
      itemBuilder: (context, i) =>
          _HistoryTile(request: requests[i], onTap: () => onOpen(requests[i])),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.request, required this.onTap});

  final ServiceRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final r = request;
    final when = r.doneAt ?? r.createdAt;
    final local = MaterialLocalizations.of(context);
    final price = r.agreedPrice ?? r.clientPrice;
    return Card(
      key: Key('history-${r.id}'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(r.trade.icon, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.trade.label(l10n), style: text.titleMedium),
                    Text(
                      r.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (when != null)
                          '${local.formatShortDate(when)} · '
                              '${local.formatTimeOfDay(TimeOfDay.fromDateTime(when))}',
                        if (price != null) l10n.priceInDirhams(price),
                      ].join(' · '),
                      style: text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(r.status),
            ],
          ),
        ),
      ),
    );
  }
}
