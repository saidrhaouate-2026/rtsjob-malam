import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Ouvre le menu latéral (☰) puis touche l'option [key].
Future<void> openMenuItem(WidgetTester tester, String key) async {
  Future<void> frames() async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  await tester.tap(find.byKey(const Key('open-menu')));
  await frames();
  final item = find.byKey(Key(key));
  await tester.ensureVisible(item);
  await frames();
  await tester.tap(item);
  await frames();
}
