import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_router.dart';
import '../../../core/settings/app_settings.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../data/push_service.dart';

final pushServiceProvider = Provider<PushService>((ref) {
  // Sans Firebase (tests, démo web), les notifications sont désactivées.
  try {
    Firebase.app();
    return FirebasePushService(FirebaseMessaging.instance);
  } catch (_) {
    return NoopPushService();
  }
});

/// Durée d'affichage du bandeau d'une notification reçue application ouverte.
const pushBannerDuration = Duration(seconds: 4);

/// Pour afficher un bandeau depuis n'importe où (notification reçue).
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

/// Active les notifications une fois l'utilisateur inscrit :
/// enregistre le jeton et la langue, ouvre l'écran d'une notification
/// touchée, et affiche un bandeau si l'application est au premier plan.
class PushListener extends ConsumerStatefulWidget {
  const PushListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushListener> createState() => _PushListenerState();
}

class _PushListenerState extends ConsumerState<PushListener> {
  final _subs = <StreamSubscription<Object?>>[];
  String? _registeredFor;
  String? _token;
  Timer? _bannerTimer;

  @override
  void initState() {
    super.initState();
    final push = ref.read(pushServiceProvider);
    _subs
      ..add(push.onOpenRoute.listen(_open))
      ..add(push.onForeground.listen(_showBanner))
      ..add(
        push.onTokenRefresh.listen((t) {
          _token = t;
          _save();
        }),
      );
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  void _open(String route) => ref.read(routerProvider).push(route);

  void _showBanner(ForegroundPush p) {
    final messenger = scaffoldMessengerKey.currentState;
    final ctx = scaffoldMessengerKey.currentContext;
    if (messenger == null || ctx == null) return;
    messenger.hideCurrentSnackBar();
    final banner = messenger.showSnackBar(
      SnackBar(
        key: const ValueKey('push-banner'),
        // Disparaît seul, même avec le bouton « Voir ».
        duration: pushBannerDuration,
        persist: false,
        behavior: SnackBarBehavior.floating,
        // Glisser à gauche ou à droite ferme le bandeau…
        dismissDirection: DismissDirection.horizontal,
        content: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // … et aussi vers le haut ou vers le bas.
          onVerticalDragEnd: (_) =>
              messenger.hideCurrentSnackBar(reason: SnackBarClosedReason.swipe),
          child: Text(p.body.isEmpty ? p.title : '${p.title}\n${p.body}'),
        ),
        action: p.route == null
            ? null
            : SnackBarAction(
                label: AppLocalizations.of(ctx).seeButton,
                onPressed: () => _open(p.route!),
              ),
      ),
    );
    // Compte à rebours exact (celui de Flutter peut démarrer en retard).
    _bannerTimer?.cancel();
    _bannerTimer = Timer(pushBannerDuration, banner.close);
  }

  /// Enregistre le jeton et la langue dans le profil.
  Future<void> _save() async {
    final uid = _registeredFor;
    if (uid == null || _token == null) return;
    try {
      await ref
          .read(userRepositoryProvider)
          .saveDevice(
            uid,
            token: _token,
            locale: ref.read(localeProvider).languageCode,
          );
    } catch (_) {
      // Pas grave : nouvel essai au prochain démarrage.
    }
  }

  Future<void> _register(String uid) async {
    if (_registeredFor == uid) return;
    _registeredFor = uid;
    _token = await ref.read(pushServiceProvider).init();
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    // Profil créé → on active les notifications pour ce compte.
    final user = ref.watch(currentUserProvider).value;
    if (user != null) {
      _register(user.uid);
    } else if (ref.watch(authStateProvider).value == null) {
      _registeredFor = null;
    }
    // Changement de langue → les notifications suivent.
    ref.listen(localeProvider, (_, _) => _save());
    return widget.child;
  }
}
