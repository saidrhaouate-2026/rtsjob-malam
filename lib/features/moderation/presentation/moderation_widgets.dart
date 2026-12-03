import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/moderation.dart';
import 'moderation_providers.dart';

extension ReportReasonText on ReportReason {
  String label(AppLocalizations l10n) => switch (this) {
    ReportReason.behavior => l10n.reasonBehavior,
    ReportReason.fraud => l10n.reasonFraud,
    ReportReason.offensive => l10n.reasonOffensive,
    ReportReason.fake => l10n.reasonFake,
    ReportReason.noShow => l10n.reasonNoShow,
    ReportReason.other => l10n.reasonOther,
  };
}

/// Menu ⋮ « Signaler » / « Bloquer » sur une personne, un avis ou une demande.
class ModerationMenu extends ConsumerWidget {
  const ModerationMenu({
    super.key,
    required this.targetUid,
    required this.targetName,
    this.kind = ReportKind.user,
    this.refId,
    this.allowBlock = true,
  });

  final String targetUid;
  final String targetName;
  final ReportKind kind;
  final String? refId;
  final bool allowBlock;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final blocked = ref.watch(blockedIdsProvider).contains(targetUid);
    return PopupMenuButton<String>(
      key: Key('moderation-$targetUid'),
      tooltip: l10n.moreOptions,
      icon: const Icon(Icons.more_vert),
      // Bouton étroit (la hauteur reste ≥ 44 px pour le doigt).
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 44),
      style: IconButton.styleFrom(
        minimumSize: const Size(32, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onSelected: (v) async {
        if (v == 'report') {
          await showReportDialog(
            context,
            ref,
            targetUid: targetUid,
            targetName: targetName,
            kind: kind,
            refId: refId,
          );
        } else if (v == 'block') {
          await confirmBlock(context, ref, targetUid, targetName);
        } else if (v == 'unblock') {
          final me = ref.read(authRepositoryProvider).currentUid;
          if (me != null) {
            await ref.read(moderationRepositoryProvider).unblock(me, targetUid);
          }
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'report',
          key: const Key('menu-report'),
          child: ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: Text(l10n.report),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        if (allowBlock)
          PopupMenuItem(
            value: blocked ? 'unblock' : 'block',
            key: Key(blocked ? 'menu-unblock' : 'menu-block'),
            child: ListTile(
              leading: Icon(blocked ? Icons.lock_open : Icons.block),
              title: Text(blocked ? l10n.unblock : l10n.block),
              contentPadding: EdgeInsets.zero,
            ),
          ),
      ],
    );
  }
}

Future<void> confirmBlock(
  BuildContext context,
  WidgetRef ref,
  String targetUid,
  String targetName,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.blockTitle(targetName)),
      content: Text(l10n.blockBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('confirm-block'),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.block),
        ),
      ],
    ),
  );
  if (ok != true) return;
  final me = ref.read(authRepositoryProvider).currentUid;
  if (me == null) return;
  try {
    await ref
        .read(moderationRepositoryProvider)
        .block(me, BlockedUser(uid: targetUid, name: targetName));
    messenger.showSnackBar(SnackBar(content: Text(l10n.blockedDone)));
  } catch (e) {
    showErrorSnackBar(messenger, l10n.saveError, e);
  }
}

Future<void> showReportDialog(
  BuildContext context,
  WidgetRef ref, {
  required String targetUid,
  required String targetName,
  required ReportKind kind,
  String? refId,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final result = await showDialog<(ReportReason, String)>(
    context: context,
    builder: (_) => const _ReportDialog(),
  );
  if (result == null) return;
  final me = ref.read(authRepositoryProvider).currentUid;
  if (me == null) return;
  try {
    await ref
        .read(moderationRepositoryProvider)
        .report(
          fromUid: me,
          targetUid: targetUid,
          targetName: targetName,
          kind: kind,
          reason: result.$1,
          refId: refId,
          comment: result.$2,
        );
    messenger.showSnackBar(SnackBar(content: Text(l10n.reportSent)));
  } catch (e) {
    showErrorSnackBar(messenger, l10n.saveError, e);
  }
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  ReportReason? _reason;
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.reportTitle),
      content: SingleChildScrollView(
        child: RadioGroup<ReportReason>(
          groupValue: _reason,
          onChanged: (v) => setState(() => _reason = v),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final r in ReportReason.values)
                RadioListTile<ReportReason>(
                  key: Key('reason-${r.id}'),
                  value: r,
                  title: Text(r.label(l10n)),
                  contentPadding: EdgeInsets.zero,
                ),
              TextField(
                key: const Key('report-comment'),
                controller: _comment,
                maxLength: Report.commentMax,
                maxLines: 3,
                decoration: InputDecoration(labelText: l10n.reportComment),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('send-report'),
          onPressed: _reason == null
              ? null
              : () => Navigator.pop(context, (_reason!, _comment.text)),
          child: Text(l10n.reportSend),
        ),
      ],
    );
  }
}

/// Profil → « Personnes bloquées » : liste et déblocage.
class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final list = ref.watch(blockedUsersProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.blockedUsersTitle)),
      body: list.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  l10n.blockedUsersEmpty,
                  textAlign: TextAlign.center,
                  style: text.bodyLarge,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final b in list)
                  Card(
                    child: ListTile(
                      key: Key('blocked-${b.uid}'),
                      leading: const Icon(Icons.block),
                      title: Text(b.name),
                      trailing: TextButton(
                        key: Key('unblock-${b.uid}'),
                        onPressed: () {
                          final me = ref
                              .read(authRepositoryProvider)
                              .currentUid;
                          if (me != null) {
                            ref
                                .read(moderationRepositoryProvider)
                                .unblock(me, b.uid);
                          }
                        },
                        child: Text(l10n.unblock),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
