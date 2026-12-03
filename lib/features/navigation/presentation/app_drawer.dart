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
import '../../profile/presentation/profile_providers.dart';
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
                'menu-home',
                Icons.inbox_outlined,
                l10n.nearbyRequests,
                () => Navigator.pop(context),
              ),
              item(
                'open-history',
                Icons.history,
                l10n.myJobsTitle,
                () => go(AppRoutes.artisanHistory),
              ),
              item(
                'open-profile',
                Icons.query_stats,
                l10n.profileEarningsTitle,
                () => go(AppRoutes.artisanProfile),
              ),
              item(
                'open-my-profile',
                Icons.person_outline,
                l10n.myProfile,
                () => go(AppRoutes.profile),
              ),
            ] else ...[
              item(
                'menu-home',
                Icons.home_outlined,
                l10n.homeTitle,
                () => Navigator.pop(context),
              ),
              item(
                'open-history',
                Icons.history,
                l10n.myRequestsTitle,
                () => go(AppRoutes.clientHistory),
              ),
              item(
                'menu-map',
                Icons.map_outlined,
                l10n.mapTitle,
                () => go(AppRoutes.clientMap),
              ),
              item(
                'open-profile',
                Icons.person_outline,
                l10n.myProfile,
                () => go(AppRoutes.profile),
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
