import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:malem/app.dart';
import 'package:material_ui/material_ui.dart';

Future<void> pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const ProviderScope(child: MalemApp()));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('démarre sur l’écran de bienvenue en français', (tester) async {
    await pumpApp(tester);
    expect(find.text('Je cherche un artisan'), findsOneWidget);
    expect(find.text('Je suis artisan'), findsOneWidget);
  });

  testWidgets('mode client : thème clair et 6 métiers', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('role-client')));
    await tester.pumpAndSettle();
    expect(find.text('De quoi avez-vous besoin ?'), findsOneWidget);
    expect(find.text('Plomberie'), findsOneWidget);
    expect(find.text('Serrurerie'), findsOneWidget);
    final ctx = tester.element(find.text('Plomberie'));
    expect(Theme.of(ctx).brightness, Brightness.light);
  });

  testWidgets('mode artisan : thème sombre et interrupteur', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('role-artisan')));
    await tester.pumpAndSettle();
    expect(find.text('Hors ligne'), findsOneWidget);
    final ctx = tester.element(find.text('Hors ligne'));
    expect(Theme.of(ctx).brightness, Brightness.dark);

    await tester.tap(find.byKey(const Key('online-switch')));
    await tester.pumpAndSettle();
    expect(find.text('Disponible'), findsOneWidget);

    await tester.tap(find.byKey(const Key('switch-to-client')));
    await tester.pumpAndSettle();
    expect(find.text('De quoi avez-vous besoin ?'), findsOneWidget);
  });

  testWidgets('passage en arabe : textes traduits et sens droite-à-gauche',
      (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.translate));
    await tester.pumpAndSettle();
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(find.text('أبحث عن حرفي'), findsOneWidget);
    final ctx = tester.element(find.text('أبحث عن حرفي'));
    expect(Directionality.of(ctx), TextDirection.rtl);
  });
}
