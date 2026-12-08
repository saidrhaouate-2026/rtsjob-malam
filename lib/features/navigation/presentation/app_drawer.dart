import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/session_redirect.dart';
import '../../../core/settings/app_settings.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/widgets/language_sheet.dart';
import '../../admin/presentation/admin_providers.dart';
import '../../auth/domain/phone_number.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../invite/presentation/invite.dart';
import '../../media/presentation/user_avatar.dart';
import '../../profile/domain/app_user.dart';
import '../../profile/presentation/delete_account.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../requests/presentation/request_providers.dart';

import 'package:intl/intl.dart' show NumberFormat;

import '../../tracking/presentation/tracking_widgets.dart' show openExternal;

/// Bouton ☰ qui ouvre le menu latéral.
class MenuButton extends StatelessWidget {
  const MenuButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    key: const Key('open-menu'),
    tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
    icon: const Icon(Icons.menu),
    onPressed: () => Scaffold.of(context).openDrawer(),
  );
}

/// Menu latéral : profil en haut, puis les options du mode (client ou
/// artisan). Chaque option ferme le menu et ouvre son écran.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final user = ref.watch(currentUserProvider).value;
    final artisanMode = ref.watch(appModeProvider) == AppMode.artisan;
    final isArtisan = user?.role == UserRole.artisan;
    final isAdmin = ref.watch(isAdminProvider).value ?? false;

    void go(String route) {
      Navigator.pop(context);
      context.push(route);
    }

    Widget item(
      String key,
      IconData icon,
      String label,
      VoidCallback onTap, {
      Color? color,
    }) => ListTile(
      key: Key(key),
      leading: Icon(icon, color: color ?? colors.onSurfaceVariant),
      title: Text(label, style: color == null ? null : TextStyle(color: color)),
      onTap: onTap,
      minTileHeight: 48,
    );

    return Drawer(
      key: const Key('app-drawer'),
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // ---------- Profil ----------
            InkWell(
              key: const Key('menu-header'),
              onTap: () => go(AppRoutes.profile),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UserAvatar(
                      name: user?.name ?? '',
                      photoPath: user?.photoUrl,
                      radius: 32,
                    ),
                    const SizedBox(height: 12),
                    Text(user?.name ?? '', style: text.titleLarge),
                    if (user != null)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          MoroccanPhone.format(user.phone),
                          style: text.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    const SizedBox(height: 4),
                    const _MyRating(),
                    const SizedBox(height: 8),
                    Chip(
                      avatar: Icon(
                        artisanMode
                            ? Icons.construction
                            : Icons.home_repair_service_outlined,
                        size: 16,
                      ),
                      label: Text(
                        artisanMode ? l10n.modeArtisan : l10n.modeClient,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            // ---------- Options du mode ----------
            if (artisanMode) ...[
              item(
                'open-my-profile',
                Icons.person_outline,
                l10n.myProfile,
                () => go(AppRoutes.profile),
              ),
              item(
                'open-profile',
                Icons.query_stats,
                l10n.profileEarningsTitle,
                () => go(AppRoutes.artisanProfile),
              ),
              item(
                'open-history',
                Icons.history,
                l10n.myJobsTitle,
                () => go(AppRoutes.artisanHistory),
              ),
              item(
                'menu-home',
                Icons.inbox_outlined,
                l10n.nearbyRequests,
                () => Navigator.pop(context),
              ),
            ] else ...[
              item(
                'open-profile',
                Icons.person_outline,
                l10n.myProfile,
                () => go(AppRoutes.profile),
              ),
              item(
                'open-history',
                Icons.history,
                l10n.myRequestsTitle,
                () => go(AppRoutes.clientHistory),
              ),
              item(
                'menu-home',
                Icons.home_outlined,
                l10n.homeTitle,
                () => Navigator.pop(context),
              ),
              item(
                'menu-map',
                Icons.map_outlined,
                l10n.mapTitle,
                () => go(AppRoutes.clientMap),
              ),
            ],
            item('menu-invite', Icons.person_add_alt_1, l10n.inviteTitle, () {
              Navigator.pop(context);
              shareInvite(context, ref, artisan: artisanMode);
            }),
            item(
              'menu-blocked',
              Icons.block,
              l10n.blockedUsersTitle,
              () => go(AppRoutes.blockedUsers),
            ),
            item('menu-language', Icons.translate, l10n.language, () {
              Navigator.pop(context);
              showLanguageSheet(context);
            }),
            item(
              'menu-feedback',
              Icons.bug_report_outlined,
              l10n.feedbackTitle,
              () => go(AppRoutes.feedback),
            ),
            const Divider(),
            // Un compte artisan peut aussi être client.
            if (isArtisan)
              artisanMode
                  ? item(
                      'switch-to-client',
                      Icons.swap_horiz,
                      l10n.switchToClient,
                      () {
                        Navigator.pop(context);
                        ref.read(appModeProvider.notifier).set(AppMode.client);
                        context.go(AppRoutes.clientHome);
                      },
                    )
                  : item(
                      'switch-to-artisan',
                      Icons.swap_horiz,
                      l10n.switchToArtisan,
                      () {
                        Navigator.pop(context);
                        ref.read(appModeProvider.notifier).set(AppMode.artisan);
                        context.go(AppRoutes.artisanRequests);
                      },
                    ),
            if (isAdmin)
              item(
                'open-admin',
                Icons.admin_panel_settings_outlined,
                l10n.adminMode,
                () => go(AppRoutes.admin),
              ),
            item(
              'menu-terms',
              Icons.description_outlined,
              l10n.termsConditions,
              () {
                Navigator.pop(context);
                openExternal(context, Terms.conditionsUri);
              },
            ),
            item(
              'menu-privacy',
              Icons.privacy_tip_outlined,
              l10n.termsPrivacy,
              () {
                Navigator.pop(context);
                openExternal(context, Terms.privacyUri);
              },
            ),
            const Divider(),
            item(
              'menu-delete-account',
              Icons.delete_forever_outlined,
              l10n.deleteAccount,
              // La confirmation s'affiche par-dessus le menu, encore ouvert.
              () => confirmAndDeleteAccount(context, ref),
              color: colors.error,
            ),
            item('menu-sign-out', Icons.logout, l10n.signOut, () async {
              Navigator.pop(context);
              final uid = ref.read(authRepositoryProvider).currentUid;
              if (uid != null) {
                try {
                  // Plus de notifications sur ce téléphone pour ce compte.
                  await ref
                      .read(userRepositoryProvider)
                      .saveDevice(
                        uid,
                        token: null,
                        locale: ref.read(localeProvider).languageCode,
                      );
                } catch (_) {}
              }
              ref.read(phoneAuthControllerProvider.notifier).reset();
              await ref.read(authRepositoryProvider).signOut();
            }, color: colors.error),
          ],
        ),
      ),
    );
  }
}

/// Note moyenne reçue (étoiles) sous le numéro de téléphone.
class _MyRating extends ConsumerWidget {
  const _MyRating();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final reviews = ref.watch(receivedReviewsProvider).value ?? const [];
    if (reviews.isEmpty) {
      return Text(
        l10n.noRatingYet,
        key: const Key('menu-rating'),
        style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
      );
    }
    final avg = reviews.fold<int>(0, (s, r) => s + r.stars) / reviews.length;
    final locale = Localizations.localeOf(context).toString();
    return Row(
      key: const Key('menu-rating'),
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            avg >= i - 0.25
                ? Icons.star_rounded
                : avg >= i - 0.75
                ? Icons.star_half_rounded
                : Icons.star_border_rounded,
            size: 18,
            color: const Color(0xFFF2A33A),
          ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            l10n.ratingValue(
              NumberFormat('0.0', locale).format(avg),
              reviews.length,
            ),
            style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
