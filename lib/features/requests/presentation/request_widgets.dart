import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/service_request.dart';

extension RequestStatusText on RequestStatus {
  String label(AppLocalizations l10n) => switch (this) {
    RequestStatus.open => l10n.statusOpen,
    RequestStatus.assigned => l10n.statusAssigned,
    RequestStatus.onTheWay => l10n.statusOnTheWay,
    RequestStatus.onSite => l10n.statusOnSite,
    RequestStatus.done => l10n.statusDone,
    RequestStatus.cancelled => l10n.statusCancelled,
  };
}

/// « mar. 2 déc. 2026 · 14:30 » selon la langue.
String formatDateTime(BuildContext context, DateTime d) {
  final loc = MaterialLocalizations.of(context);
  return '${loc.formatMediumDate(d)} · '
      '${loc.formatTimeOfDay(TimeOfDay.fromDateTime(d))}';
}

String whenLabel(BuildContext context, RequestWhen when) {
  final l10n = AppLocalizations.of(context);
  return switch (when) {
    WhenNow() => l10n.whenNow,
    WhenToday() => l10n.whenToday,
    WhenScheduled(:final scheduledAt) => formatDateTime(context, scheduledAt),
  };
}

/// « 04:59 »
String formatCountdown(Duration d) {
  final s = d.isNegative ? 0 : d.inSeconds;
  final m = (s ~/ 60).toString().padLeft(2, '0');
  final r = (s % 60).toString().padLeft(2, '0');
  return '$m:$r';
}

/// Petite étiquette colorée du statut.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = switch (status) {
      RequestStatus.cancelled => colors.onSurfaceVariant,
      RequestStatus.done => colors.onSurfaceVariant,
      _ => colors.primary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
      ),
      child: Text(
        status.label(AppLocalizations.of(context)),
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Ligne « icône + texte » dans le détail d'une demande.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: colors.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
