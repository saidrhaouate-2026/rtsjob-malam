import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/router/session_redirect.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/error_snackbar.dart';
import '../../media/presentation/media_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../requests/presentation/request_providers.dart';
import '../../reviews/domain/review.dart';
import '../domain/artisan_profile.dart';
import '../domain/earnings.dart';
import '../presentation/artisan_providers.dart';

/// Profil et gains de l'artisan (écran 8).
class ArtisanProfileScreen extends ConsumerWidget {
  const ArtisanProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final artisan = ref.watch(currentArtisanProvider).value;
    final user = ref.watch(currentUserProvider).value;
    final missions = ref.watch(assignedToMeProvider).value ?? const [];
    final now = ref.watch(clockProvider)();
    final reviews = ref.watch(receivedReviewsProvider).value ?? const [];

    if (artisan == null || user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.profileEarningsTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final earnings = Earnings.from(missions, now);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileEarningsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          _Header(name: user.name, district: user.district, artisan: artisan),
          const SizedBox(height: 12),
          _Verifications(artisan: artisan),
          const SizedBox(height: 12),
          _EarningsCard(earnings: earnings, artisan: artisan),
          const SizedBox(height: 12),
          _AboutCard(artisan: artisan),
          const SizedBox(height: 12),
          _PortfolioCard(artisan: artisan),
          const SizedBox(height: 12),
          _ReviewsCard(reviews: reviews),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const Key('edit-my-info'),
            onPressed: () => context.push(AppRoutes.profile),
            icon: const Icon(Icons.manage_accounts_outlined),
            label: Text(l10n.editMyInfo),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.district,
    required this.artisan,
  });

  final String name;
  final String district;
  final ArtisanProfile artisan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: colors.primary.withValues(alpha: 0.15),
          child: Text(
            name.isEmpty ? '?' : name.characters.first.toUpperCase(),
            style: text.headlineSmall?.copyWith(color: colors.primary),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: text.titleLarge),
              Text(
                district,
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final t in artisan.trades)
                    Chip(
                      avatar: Icon(t.icon, size: 16),
                      label: Text(t.label(l10n)),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Verifications extends StatelessWidget {
  const _Verifications({required this.artisan});

  final ArtisanProfile artisan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    Widget line(bool ok, String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            ok ? Icons.verified : Icons.hourglass_top,
            size: 20,
            color: ok ? colors.primary : colors.onSurfaceVariant,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: text.bodyMedium)),
        ],
      ),
    );
    final statusLabel = switch (artisan.status) {
      ArtisanStatus.approved => l10n.accountApproved,
      ArtisanStatus.pending => l10n.accountPending,
      ArtisanStatus.suspended => l10n.accountSuspended,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.verificationsTitle, style: text.titleMedium),
            const SizedBox(height: 6),
            line(true, l10n.phoneVerified),
            line(
              artisan.verifiedCin,
              artisan.verifiedCin ? l10n.cinVerifiedLabel : l10n.cinPending,
            ),
            line(artisan.isApproved, statusLabel),
          ],
        ),
      ),
    );
  }
}

class _EarningsCard extends StatelessWidget {
  const _EarningsCard({required this.earnings, required this.artisan});

  final Earnings earnings;
  final ArtisanProfile artisan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();

    Widget stat(Key key, String label, String value, String? sub) => Expanded(
      child: Column(
        key: key,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: text.headlineSmall?.copyWith(color: colors.primary),
          ),
          if (sub != null)
            Text(
              sub,
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.earningsTitle, style: text.titleMedium),
            const SizedBox(height: 12),
            Row(
              children: [
                stat(
                  const Key('earnings-week'),
                  l10n.thisWeek,
                  l10n.priceInDirhams(earnings.week),
                  l10n.jobsInPeriod(earnings.weekJobs),
                ),
                stat(
                  const Key('earnings-month'),
                  l10n.thisMonth,
                  l10n.priceInDirhams(earnings.month),
                  l10n.jobsInPeriod(earnings.monthJobs),
                ),
              ],
            ),
            const Divider(height: 28),
            Row(
              children: [
                stat(
                  const Key('total-jobs'),
                  l10n.totalJobs,
                  '${artisan.jobsCount}',
                  null,
                ),
                stat(
                  const Key('avg-rating'),
                  l10n.averageRating,
                  artisan.ratingCount == 0
                      ? '–'
                      : '★ ${NumberFormat('0.0', locale).format(artisan.rating)}',
                  artisan.ratingCount == 0
                      ? l10n.noRatingYet
                      : l10n.ratingValue(
                          NumberFormat('0.0', locale).format(artisan.rating),
                          artisan.ratingCount,
                        ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutCard extends ConsumerWidget {
  const _AboutCard({required this.artisan});

  final ArtisanProfile artisan;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await showDialog<(String, int)>(
      context: context,
      builder: (_) =>
          _AboutDialog(bio: artisan.bio, years: artisan.yearsExperience),
    );
    if (result == null) return;
    try {
      await ref
          .read(artisanRepositoryProvider)
          .updateAbout(artisan.uid, bio: result.$1, years: result.$2);
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.aboutTitle, style: text.titleMedium)),
                IconButton(
                  key: const Key('edit-about'),
                  tooltip: l10n.editAbout,
                  onPressed: () => _edit(context, ref),
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            Text(
              l10n.yearsExperience(artisan.yearsExperience),
              key: const Key('years-label'),
              style: text.bodyMedium?.copyWith(color: colors.primary),
            ),
            const SizedBox(height: 6),
            Text(
              artisan.bio.isEmpty ? l10n.aboutEmpty : artisan.bio,
              key: const Key('bio-text'),
              style: artisan.bio.isEmpty
                  ? text.bodyMedium?.copyWith(color: colors.onSurfaceVariant)
                  : text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutDialog extends StatefulWidget {
  const _AboutDialog({required this.bio, required this.years});

  final String bio;
  final int years;

  @override
  State<_AboutDialog> createState() => _AboutDialogState();
}

class _AboutDialogState extends State<_AboutDialog> {
  late final _bio = TextEditingController(text: widget.bio);
  late final _years = TextEditingController(
    text: widget.years == 0 ? '' : '${widget.years}',
  );

  @override
  void dispose() {
    _bio.dispose();
    _years.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final years = int.tryParse(_years.text) ?? 0;
    final valid = ArtisanAboutRules.isValid(_bio.text, years);
    return AlertDialog(
      title: Text(l10n.editAbout),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('bio-field'),
              controller: _bio,
              maxLength: ArtisanAboutRules.bioMax,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.bioLabel),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              key: const Key('years-field'),
              controller: _years,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              decoration: InputDecoration(labelText: l10n.yearsLabel),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('save-about'),
          onPressed: valid
              ? () => Navigator.pop(context, (_bio.text.trim(), years))
              : null,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _PortfolioCard extends ConsumerStatefulWidget {
  const _PortfolioCard({required this.artisan});

  final ArtisanProfile artisan;

  @override
  ConsumerState<_PortfolioCard> createState() => _PortfolioCardState();
}

class _PortfolioCardState extends ConsumerState<_PortfolioCard> {
  bool _busy = false;

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final a = widget.artisan;
    if (a.portfolio.length >= ArtisanAboutRules.portfolioMax) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.portfolioMax)));
      return;
    }
    final camera = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('portfolio-camera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.takePhoto),
              onTap: () => Navigator.pop(ctx, true),
            ),
            ListTile(
              key: const Key('portfolio-gallery'),
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.chooseFromGallery),
              onTap: () => Navigator.pop(ctx, false),
            ),
          ],
        ),
      ),
    );
    if (camera == null) return;
    final local = await ref
        .read(mediaCaptureProvider)
        .pickPhoto(camera: camera);
    if (local == null || !mounted) return;
    setState(() => _busy = true);
    try {
      final path = await ref
          .read(mediaStorageProvider)
          .uploadPortfolio(
            a.uid,
            'portfolio_${DateTime.now().millisecondsSinceEpoch}.jpg',
            local,
          );
      await ref.read(artisanRepositoryProvider).setPortfolio(a.uid, [
        ...a.portfolio,
        path,
      ]);
    } catch (e) {
      showErrorSnackBar(messenger, l10n.saveError, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(String path) async {
    final a = widget.artisan;
    await ref
        .read(artisanRepositoryProvider)
        .setPortfolio(a.uid, [...a.portfolio]..remove(path));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final photos = widget.artisan.portfolio;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.portfolioTitle, style: text.titleMedium),
            const SizedBox(height: 10),
            if (photos.isEmpty)
              Text(
                l10n.portfolioEmpty,
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              )
            else
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final p in photos)
                    _PortfolioPhoto(path: p, onRemove: _remove),
                ],
              ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('add-portfolio'),
              onPressed: _busy ? null : _add,
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_a_photo_outlined),
              label: Text(l10n.addPortfolioPhoto),
            ),
          ],
        ),
      ),
    );
  }
}

class _PortfolioPhoto extends ConsumerWidget {
  const _PortfolioPhoto({required this.path, required this.onRemove});

  final String path;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final url = ref.watch(mediaUrlProvider(path)).value ?? '';
    return Stack(
      key: Key('portfolio-$path'),
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
          child: url.isEmpty
              ? Container(
                  color: colors.outline,
                  child: const Icon(Icons.image_outlined),
                )
              : GestureDetector(
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => Dialog(
                      insetPadding: const EdgeInsets.all(12),
                      child: InteractiveViewer(child: Image.network(url)),
                    ),
                  ),
                  child: Image.network(
                    url,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(color: colors.outline),
                  ),
                ),
        ),
        PositionedDirectional(
          top: 2,
          end: 2,
          child: InkWell(
            key: Key('remove-portfolio-$path'),
            onTap: () => onRemove(path),
            child: CircleAvatar(
              radius: 13,
              backgroundColor: Colors.black54,
              child: Icon(
                Icons.close,
                size: 16,
                color: Colors.white,
                semanticLabel: l10n.removeMedia,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewsCard extends StatelessWidget {
  const _ReviewsCard({required this.reviews});

  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final dates = MaterialLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.reviewsTitle} (${reviews.length})',
              style: text.titleMedium,
            ),
            const SizedBox(height: 8),
            if (reviews.isEmpty)
              Text(
                l10n.noReviewsYet,
                style: text.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              )
            else
              for (final r in reviews) ...[
                Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      Icon(
                        i <= r.stars
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 18,
                        color: AppColors.artisanAccent,
                      ),
                    const Spacer(),
                    if (r.createdAt != null)
                      Text(
                        dates.formatShortDate(r.createdAt!),
                        style: text.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                if (r.comment.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(r.comment, style: text.bodyMedium),
                  ),
                const Divider(height: 20),
              ],
          ],
        ),
      ),
    );
  }
}
