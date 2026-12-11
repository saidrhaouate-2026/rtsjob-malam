import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:malem/core/dev/fake_repositories.dart';
import 'package:malem/features/artisan/presentation/artisan_providers.dart';
import 'package:malem/features/auth/presentation/auth_providers.dart';
import 'package:malem/features/feedback/data/feedback_repository.dart';
import 'package:malem/features/feedback/presentation/feedback_providers.dart';
import 'package:malem/features/media/presentation/media_providers.dart';
import 'package:malem/features/notifications/data/push_service.dart';
import 'package:malem/features/notifications/presentation/push_listener.dart';
import 'package:malem/features/profile/presentation/profile_providers.dart';
import 'package:material_ui/material_ui.dart';

/// Faux service : on « reçoit » une notification à la demande.
class _FakePush implements PushService {
  final foreground = StreamController<ForegroundPush>.broadcast();

  @override
  Future<String?> init() async => null;
  @override
  Stream<String> get onTokenRefresh => const Stream.empty();
  @override
  Stream<String> get onOpenRoute => const Stream.empty();
  @override
  Stream<ForegroundPush> get onForeground => foreground.stream;
}

const _push = ForegroundPush(
  title: 'Nouvelle offre',
  body: 'Youssef propose 200 DH',
  route: '/client/request/abc',
);

Future<_FakePush> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  final push = _FakePush();
  final artisans = InMemoryArtisanRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        pushServiceProvider.overrideWithValue(push),
        authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        userRepositoryProvider.overrideWithValue(
          InMemoryUserRepository(artisans: artisans),
        ),
        artisanRepositoryProvider.overrideWithValue(artisans),
        offerRepositoryProvider.overrideWithValue(InMemoryOfferRepository()),
        mediaCaptureProvider.overrideWithValue(FakeMediaCapture()),
        mediaStorageProvider.overrideWithValue(InMemoryMediaStorage()),
        feedbackRepositoryProvider.overrideWithValue(
          InMemoryFeedbackRepository(),
        ),
        appVersionProvider.overrideWithValue(const AsyncData('1.0.0 (1)')),
      ],
      child: const MalemApp(),
    ),
  );
  await tester.pumpAndSettle();
  return push;
}

Future<void> _receive(WidgetTester tester, _FakePush push) async {
  push.foreground.add(_push);
  // Fin de l'animation d'apparition (moins d'une seconde).
  await tester.pumpAndSettle();
  expect(find.text('Nouvelle offre\nYoussef propose 200 DH'), findsOneWidget);
  expect(find.text('Voir'), findsOneWidget);
}

final _banner = find.byKey(const ValueKey('push-banner'));

void main() {
  testWidgets('le bandeau disparaît seul après quelques secondes, '
      'même avec le bouton « Voir »', (tester) async {
    final push = await _pump(tester);
    await _receive(tester, push);
    // Encore là juste avant la fin du délai…
    await tester.pump(pushBannerDuration - const Duration(milliseconds: 1500));
    expect(_banner, findsOneWidget);
    // … puis disparu peu après.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_banner, findsNothing);
  });

  for (final (name, offset) in [
    ('gauche', const Offset(-600, 0)),
    ('droite', const Offset(600, 0)),
    ('haut', const Offset(0, -300)),
    ('bas', const Offset(0, 300)),
  ]) {
    testWidgets('on ferme le bandeau en le glissant vers la $name', (
      tester,
    ) async {
      final push = await _pump(tester);
      await _receive(tester, push);
      await tester.fling(
        find.text('Nouvelle offre\nYoussef propose 200 DH'),
        offset,
        1500,
      );
      await tester.pumpAndSettle();
      expect(_banner, findsNothing);
    });
  }

  testWidgets('une nouvelle notification remplace la précédente', (
    tester,
  ) async {
    final push = await _pump(tester);
    await _receive(tester, push);
    push.foreground.add(
      const ForegroundPush(title: 'Message de Karim', body: 'Bonjour'),
    );
    await tester.pump();
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Nouvelle offre\nYoussef propose 200 DH'), findsNothing);
    expect(find.text('Message de Karim\nBonjour'), findsOneWidget);
    await tester.pump(pushBannerDuration);
    await tester.pumpAndSettle();
  });
}
