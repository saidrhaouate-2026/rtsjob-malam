import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../artisan/domain/artisan_profile.dart';
import '../../auth/domain/phone_number.dart';
import '../../feedback/presentation/feedback_providers.dart';
import '../../feedback/presentation/feedback_screen.dart';
import '../../media/presentation/media_providers.dart';
import '../../moderation/presentation/moderation_providers.dart';
import '../../moderation/presentation/moderation_widgets.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_widgets.dart';
import '../../tracking/domain/mission_flow.dart';
import '../../tracking/presentation/tracking_widgets.dart';
import 'admin_providers.dart';

/// Administration (étape 8) : valider / suspendre les artisans, voir les
/// demandes. Visible seulement par les comptes de la liste `admins`.
class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isAdmin = ref.watch(isAdminProvider).value ?? false;
    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.adminTitle)),
        body: const Center(child: Icon(Icons.lock_outline, size: 48)),
      );
    }
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.adminTitle),
          bottom: TabBar(
            tabs: [
              Tab(key: const Key('tab-stats'), text: l10n.tabStats),
              Tab(key: const Key('tab-artisans'), text: l10n.tabArtisans),
              Tab(key: const Key('tab-requests'), text: l10n.tabRequests),
              Tab(key: const Key('tab-reports'), text: l10n.tabReports),
              Tab(key: const Key('tab-feedback'), text: l10n.tabFeedback),
            ],
            isScrollable: true,
            tabAlignment: TabAlignment.start,
          ),
        ),
        body: const TabBarView(
          children: [
            _StatsTab(),
            _ArtisansTab(),
            _RequestsTab(),
            _ReportsTab(),
            _FeedbackTab(),
          ],
        ),
      ),
    );
  }
}

class _ArtisansTab extends ConsumerStatefulWidget {
  const _ArtisansTab();

  @override
  ConsumerState<_ArtisansTab> createState() => _ArtisansTabState();
}

class _ArtisansTabState extends ConsumerState<_ArtisansTab> {
  ArtisanStatus _filter = ArtisanStatus.pending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final list = ref.watch(adminArtisansProvider(_filter)).value ?? const [];
    final labels = {
      ArtisanStatus.pending: l10n.filterPending,
      ArtisanStatus.approved: l10n.filterApproved,
      ArtisanStatus.suspended: l10n.filterSuspended,
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final e in labels.entries)
              ChoiceChip(
                key: Key('filter-${e.key.name}'),
                label: Text(e.value),
                selected: _filter == e.key,
                onSelected: (_) => setState(() => _filter = e.key),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 32),
            child: Text(
              l10n.noArtisansHere,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          )
        else
          for (final a in list) ...[
            _ArtisanAdminCard(artisan: a),
            const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _ArtisanAdminCard extends ConsumerStatefulWidget {
  const _ArtisanAdminCard({required this.artisan});

  final ArtisanProfile artisan;

  @override
  ConsumerState<_ArtisanAdminCard> createState() => _ArtisanAdminCardState();
}

class _ArtisanAdminCardState extends ConsumerState<_ArtisanAdminCard> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, [String? done]) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
      if (done != null) {
        messenger.showSnackBar(SnackBar(content: Text(done)));
      }
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _suspend(String name) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.suspendConfirmTitle(name)),
        content: Text(l10n.suspendConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
          ),
          FilledButton(
            key: const Key('confirm-suspend'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.suspendArtisan),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await _run(
      () => ref
          .read(adminRepositoryProvider)
          .setStatus(widget.artisan.uid, ArtisanStatus.suspended),
      l10n.artisanSuspendedSnack,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final a = widget.artisan;
    final user = ref.watch(adminUserProvider(a.uid)).value;
    final name = (user?.name.isNotEmpty ?? false)
        ? user!.name
        : l10n.unknownName;
    final repo = ref.read(adminRepositoryProvider);

    return Card(
      key: Key('admin-artisan-${a.uid}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(name, style: text.titleMedium),
            if (user != null) ...[
              const SizedBox(height: 2),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  MoroccanPhone.format(user.phone),
                  textAlign: TextAlign.start,
                  style: text.bodyMedium,
                ),
              ),
              Text(
                '${user.district}, ${user.city}',
                style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
              if (user.createdAt != null)
                Text(
                  l10n.joinedOn(
                    MaterialLocalizations.of(context)
                        .formatMediumDate(user.createdAt!),
                  ),
                  style: text.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in a.trades)
                  Chip(
                    avatar: Icon(t.icon, size: 16),
                    label: Text(t.label(l10n)),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            SwitchListTile(
              key: Key('cin-${a.uid}'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.cinVerified),
              value: a.verifiedCin,
              onChanged: _busy
                  ? null
                  : (v) => _run(() => repo.setCinVerified(a.uid, v)),
            ),
            if (user != null) ...[
              ContactButtons(phone: user.phone),
              const SizedBox(height: 8),
            ],
            if (a.status == ArtisanStatus.pending)
              FilledButton(
                key: Key('approve-${a.uid}'),
                onPressed: _busy
                    ? null
                    : () {
                        if (!a.verifiedCin) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.approveNeedsCin)),
                          );
                          return;
                        }
                        _run(
                          () => repo.setStatus(a.uid, ArtisanStatus.approved),
                          l10n.artisanApprovedSnack,
                        );
                      },
                child: Text(l10n.approveArtisan),
              ),
            if (a.status == ArtisanStatus.suspended)
              FilledButton(
                key: Key('reactivate-${a.uid}'),
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => repo.setStatus(a.uid, ArtisanStatus.approved),
                        l10n.artisanApprovedSnack,
                      ),
                child: Text(l10n.reactivateArtisan),
              ),
            if (a.status != ArtisanStatus.suspended)
              TextButton(
                key: Key('suspend-${a.uid}'),
                onPressed: _busy ? null : () => _suspend(name),
                style: TextButton.styleFrom(foregroundColor: colors.error),
                child: Text(l10n.suspendArtisan),
              ),
          ],
        ),
      ),
    );
  }
}

class _RequestsTab extends ConsumerWidget {
  const _RequestsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final list = ref.watch(adminRecentRequestsProvider).value ?? const [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        Text('${l10n.last24h} (${list.length})', style: text.titleMedium),
        const SizedBox(height: 10),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 32),
            child: Text(
              l10n.noRecentRequests,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          )
        else
          for (final ServiceRequest r in list)
            Card(
              key: Key('admin-request-${r.id}'),
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: Icon(r.trade.icon, color: colors.primary),
                title: Text(
                  r.description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  [
                    r.address,
                    if (r.createdAt != null)
                      formatDateTime(context, r.createdAt!),
                    if (r.agreedPrice != null)
                      l10n.priceInDirhams(r.agreedPrice!)
                    else if (r.clientPrice != null)
                      l10n.priceInDirhams(r.clientPrice!),
                  ].join(' · '),
                ),
                trailing: StatusChip(r.status),
                isThreeLine: MissionFlow.isActive(r.status),
              ),
            ),
      ],
    );
  }
}

/// Signalements envoyés par les utilisateurs, à traiter.
class _ReportsTab extends ConsumerWidget {
  const _ReportsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final reports = ref.watch(openReportsProvider).value;
    if (reports == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (reports.isEmpty) {
      return Center(child: Text(l10n.reportsEmpty));
    }
    final dates = MaterialLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final r in reports)
          Card(
            key: Key('report-${r.id}'),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.flag, color: colors.error),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          r.reason.label(l10n),
                          style: text.titleMedium,
                        ),
                      ),
                      if (r.createdAt != null)
                        Text(
                          dates.formatShortDate(r.createdAt!),
                          style: text.bodySmall,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${r.targetName} · ${r.kind.id}',
                    style: text.bodyMedium,
                  ),
                  SelectableText(
                    'uid : ${r.targetUid}${r.refId == null ? '' : '\nréf. : ${r.refId}'}',
                    style: text.bodySmall,
                  ),
                  if (r.comment.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('« ${r.comment} »', style: text.bodyMedium),
                  ],
                  Text(
                    l10n.reportedBy(r.fromUid),
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton.tonal(
                      key: Key('resolve-${r.id}'),
                      onPressed: () =>
                          ref.read(moderationRepositoryProvider).resolve(r.id),
                      child: Text(l10n.markResolved),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Retours envoyés depuis « Signaler un problème » (testeurs, utilisateurs).
class _FeedbackTab extends ConsumerWidget {
  const _FeedbackTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final items = ref.watch(openFeedbackProvider).value;
    if (items == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return Center(child: Text(l10n.feedbackEmpty));
    }
    final dates = MaterialLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final f in items)
          Card(
            key: Key('feedback-${f.id}'),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bug_report_outlined, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          f.kind.label(l10n),
                          style: text.titleMedium,
                        ),
                      ),
                      if (f.createdAt != null)
                        Text(
                          dates.formatShortDate(f.createdAt!),
                          style: text.bodySmall,
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SelectableText(f.message, style: text.bodyMedium),
                  const SizedBox(height: 6),
                  SelectableText(
                    'v${f.appVersion} · ${f.platform} · ${f.role}\nuid : ${f.fromUid}',
                    style: text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    spacing: 8,
                    children: [
                      if (f.photo != null)
                        TextButton.icon(
                          key: Key('feedback-photo-${f.id}'),
                          icon: const Icon(Icons.image_outlined),
                          label: Text(l10n.feedbackSeeScreenshot),
                          onPressed: () async {
                            try {
                              final url = await ref.read(
                                mediaUrlProvider(f.photo!).future,
                              );
                              if (context.mounted) {
                                await openExternal(context, Uri.parse(url));
                              }
                            } catch (_) {}
                          },
                        ),
                      FilledButton.tonal(
                        key: Key('resolve-feedback-${f.id}'),
                        onPressed: () =>
                            ref.read(feedbackRepositoryProvider).resolve(f.id),
                        child: Text(l10n.markResolved),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Chiffres clés : inscrits, demandes, mises en relation, artisans, retours.
class _StatsTab extends ConsumerWidget {
  const _StatsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final stats = ref.watch(adminStatsProvider);
    return RefreshIndicator(
      onRefresh: () => ref.refresh(adminStatsProvider.future),
      child: stats.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l10n.statsError),
            Text(errorCode(e), style: text.bodySmall),
          ],
        ),
        data: (s) => ListView(
          key: const Key('admin-stats'),
          padding: const EdgeInsets.all(16),
          children: [
            _StatsSection(l10n.statsUsers, [
              (l10n.statsToday, s.usersToday),
              (l10n.stats7Days, s.usersWeek),
              (l10n.statsTotal, s.usersTotal),
            ]),
            _StatsSection(l10n.statsRequests, [
              (l10n.statsToday, s.requestsToday),
              (l10n.stats7Days, s.requestsWeek),
            ]),
            _StatsSection(l10n.statsJobs, [
              (l10n.statsMatched, s.matchedTotal),
              (l10n.statsDone, s.doneTotal),
            ]),
            _StatsSection(l10n.statsArtisans, [
              (l10n.statsOnline, s.artisansOnline),
              (l10n.statsApproved, s.artisansApproved),
              (l10n.statsPending, s.artisansPending),
            ]),
            _StatsSection(l10n.statsToHandle, [
              (l10n.tabFeedback, s.feedbackOpen),
              (l10n.tabReports, s.reportsOpen),
            ]),
            const SizedBox(height: 8),
            Text(l10n.statsPullHint, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  const _StatsSection(this.title, this.values);

  final String title;
  final List<(String, int)> values;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: text.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final (label, value) in values)
                Expanded(
                  child: Card(
                    margin: const EdgeInsetsDirectional.only(end: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$value',
                            style: text.headlineSmall?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                          Text(
                            label,
                            style: text.bodySmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
