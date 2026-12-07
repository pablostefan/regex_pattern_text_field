import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'GIVEN demo app WHEN loaded and toggled THEN updates matches and responds to actions',
    (tester) async {
      await tester.pumpWidget(const RegexPatternDemoApp());

      expect(find.text('Matches (5)'), findsOneWidget);
      expect(find.text('#flutter'), findsOneWidget);
      expect(find.text('@user'), findsOneWidget);
      expect(find.text('user@mail.com'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('https://flutter.dev'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('https://flutter.dev'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('%token'),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('%token'), findsOneWidget);

      await tester.tap(find.byType(SwitchListTile));
      await tester.pump();
      await tester.pump();

      expect(find.text('Matches (1)'), findsOneWidget);
      expect(find.text('%token'), findsOneWidget);
      expect(find.text('#flutter'), findsNothing);

      await tester.tap(find.text('Insert sample'));
      await tester.pump();

      expect(find.text('08 Jan 2026'), findsOneWidget);

      await tester.tap(find.text('Clear'));
      await tester.pump();

      expect(find.text('Matches (0)'), findsOneWidget);
      expect(find.text('No matches yet.'), findsOneWidget);
    },
  );
}
