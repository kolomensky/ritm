import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ritm/features/auth/auth_screen.dart';

void main() {
  Future<List<Uri>> pumpProfile(WidgetTester tester) async {
    final opened = <Uri>[];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AuthScreen(onImport: () {}, importing: false, openLink: opened.add),
      ),
    ));
    return opened;
  }

  testWidgets('shows who made the app and the full repository link', (tester) async {
    await pumpProfile(tester);
    expect(find.text('Made by Evgeny Kolomensky'), findsOneWidget);
    expect(find.text('https://github.com/kolomensky/ritm'), findsOneWidget);
  });

  testWidgets('tapping the link opens the repository', (tester) async {
    final opened = await pumpProfile(tester);
    final link = find.text('https://github.com/kolomensky/ritm');
    await tester.ensureVisible(link);
    await tester.tap(link);
    expect(opened, [Uri.parse('https://github.com/kolomensky/ritm')]);
  });

  testWidgets('offers only what works: import from Files, no Yandex Disk promises', (tester) async {
    await pumpProfile(tester);
    expect(find.text('Add from Files'), findsOneWidget);
    expect(find.textContaining('Yandex'), findsNothing);
    expect(find.textContaining('soon'), findsNothing);
  });
}
