import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../requests/domain/service_request.dart';
import '../../requests/presentation/request_providers.dart';
import '../../reviews/domain/review.dart';
import '../domain/mission_flow.dart';

/// Ouvre le téléphone, WhatsApp ou Google Maps ; message si impossible.
Future<void> openExternal(BuildContext context, Uri uri) async {
  final messenger = ScaffoldMessenger.of(context);
  final text = AppLocalizations.of(context).cannotOpenLink;
  try {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(text)));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }
}

/// Frise Acceptée → En route → Sur place → Terminée.
class TrackingStepper extends StatelessWidget {
  const TrackingStepper({super.key, required this.status});

  final RequestStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final current = MissionFlow.stepOf(status)?.index ?? -1;
    final labels = [
      l10n.stepAccepted,
      l10n.stepOnTheWay,
      l10n.stepOnSite,
      l10n.stepDone,
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 3,
                        color: i == 0
                            ? Colors.transparent
                            : (i <= current ? colors.primary : colors.outline),
                      ),
                    ),
                    Container(
                      key: Key('step-$i-${i <= current ? 'on' : 'off'}'),
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= current
                            ? colors.primary
                            : Colors.transparent,
                        border: Border.all(
                          color: i <= current ? colors.primary : colors.outline,
                          width: 2,
                        ),
                      ),
                      child: i < current || (i == current && i == 3)
                          ? Icon(Icons.check, size: 16, color: colors.onPrimary)
                          : (i == current
                                ? Icon(
                                    Icons.circle,
                                    size: 10,
                                    color: colors.onPrimary,
                                  )
                                : null),
                    ),
                    Expanded(
                      child: Container(
                        height: 3,
                        color: i == labels.length - 1
                            ? Colors.transparent
                            : (i < current ? colors.primary : colors.outline),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: text.labelMedium?.copyWith(
                    fontWeight: i == current ? FontWeight.w700 : null,
                    color: i <= current
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Boutons Appeler / WhatsApp.
class ContactButtons extends StatelessWidget {
  const ContactButtons({super.key, required this.phone});

  final String? phone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = phone;
    final enabled = p != null && p.isNotEmpty;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('call-button'),
            onPressed: enabled
                ? () => openExternal(context, ContactLinks.call(p))
                : null,
            icon: const Icon(Icons.call_outlined),
            label: Text(l10n.callButton),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('whatsapp-button'),
            onPressed: enabled
                ? () => openExternal(context, ContactLinks.whatsapp(p))
                : null,
            icon: const Icon(Icons.chat_outlined),
            label: Text(l10n.whatsappButton),
          ),
        ),
      ],
    );
  }
}

/// Détail du prix : main-d'œuvre convenue, pièces à part, espèces.
class PriceDetail extends StatelessWidget {
  const PriceDetail({super.key, required this.price});

  final int price;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    Widget line(String a, String b, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(a, style: text.bodyMedium)),
          Text(
            b,
            style: strong
                ? text.titleMedium
                : text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.priceDetailTitle, style: text.titleMedium),
        const SizedBox(height: 6),
        line(l10n.laborLine, l10n.priceInDirhams(price), strong: true),
        line(l10n.partsLine, l10n.partsExtra),
        const SizedBox(height: 4),
        Text(
          l10n.cashLine,
          style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Notation après l'intervention (1 à 5 étoiles + commentaire).
class ReviewCard extends ConsumerStatefulWidget {
  const ReviewCard({
    super.key,
    required this.request,
    required this.toUid,
    required this.title,
    required this.artisanRated,
  });

  final ServiceRequest request;
  final String toUid;
  final String title;

  /// Vrai quand c'est le client qui note l'artisan (met à jour sa note).
  final bool artisanRated;

  @override
  ConsumerState<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends ConsumerState<ReviewCard> {
  final _comment = TextEditingController();
  int _stars = 0;
  bool _busy = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!ReviewRules.isValid(_stars, _comment.text)) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(reviewRepositoryProvider)
          .submit(
            Review(
              requestId: widget.request.id,
              fromUid: ref.read(authRepositoryProvider).currentUid!,
              toUid: widget.toUid,
              stars: _stars,
              comment: _comment.text,
            ),
            artisanRated: widget.artisanRated,
          );
    } catch (e) {
      showErrorSnackBar(messenger, l10n.reviewError, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final mine = ref.watch(myReviewProvider(widget.request.id)).value;

    if (mine != null) {
      return Card(
        key: const Key('review-done'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.favorite, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(l10n.reviewThanks, style: text.titleMedium)),
              Text('${mine.stars}/5', style: text.titleMedium),
            ],
          ),
        ),
      );
    }

    return Card(
      key: const Key('review-card'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: text.titleMedium),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    key: Key('star-$i'),
                    tooltip: l10n.starsLabel(i),
                    iconSize: 36,
                    onPressed: () => setState(() => _stars = i),
                    icon: Icon(
                      i <= _stars
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: AppColors.artisanAccent,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('review-comment'),
              controller: _comment,
              maxLength: ReviewRules.commentMax,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l10n.rateCommentHint),
            ),
            FilledButton(
              key: const Key('send-review'),
              onPressed: _stars == 0 || _busy ? null : _send,
              child: Text(l10n.sendReview),
            ),
          ],
        ),
      ),
    );
  }
}
