import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regex_pattern_text_field/regex_pattern_text_field.dart';

void main() {
  const customStyle = RegexPatternTextStyle<Object?>(
    type: 'custom',
    regexPattern: r'%+([a-zA-Z]+)',
    textStyle: TextStyle(color: Colors.red),
  );

  const altStyle = RegexPatternTextStyle<Object?>(
    type: 'alt',
    regexPattern: r'\$+([a-zA-Z]+)',
    textStyle: TextStyle(color: Colors.green),
  );

  group('RegexPatternTextField', () {
    testWidgets(
      'GIVEN custom pattern WHEN user types THEN onChanged returns text and matches',
      (tester) async {
        // Given
        List<RegexPatternMatched<Object?>> capturedMatches = const [];
        String? capturedText;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: RegexPatternTextField(
                regexPatternStyles: const [customStyle],
                defaultRegexPatternStyles: false,
                onChanged: (matches, text) {
                  capturedMatches = matches;
                  capturedText = text;
                },
              ),
            ),
          ),
        );

        // When
        await tester.enterText(find.byType(TextField), '%token');
        await tester.pump();

        // Then
        expect(capturedText, '%token');
        expect(capturedMatches, hasLength(1));
        expect(capturedMatches.first.type, 'custom');
      },
    );

    testWidgets(
      'GIVEN text input action done WHEN user submits THEN onSubmitted receives aggregated matches',
      (tester) async {
        // Given
        List<RegexPatternMatched<Object?>> submittedMatches = const [];
        String? submittedText;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: RegexPatternTextField(
                textInputAction: TextInputAction.done,
                regexPatternStyles: const [customStyle],
                defaultRegexPatternStyles: false,
                onSubmitted: (matches, text) {
                  submittedMatches = matches;
                  submittedText = text;
                },
              ),
            ),
          ),
        );

        // When
        await tester.enterText(find.byType(TextField), '%token');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();

        // Then
        expect(submittedText, '%token');
        expect(submittedMatches, hasLength(1));
        expect(submittedMatches.first.text, '%token');
      },
    );

    testWidgets(
      'GIVEN onMatch callback WHEN matching text is typed THEN callback is forwarded by widget',
      (tester) async {
        // Given
        RegexPatternMatched<Object?>? captured;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: RegexPatternTextField(
                regexPatternStyles: const [customStyle],
                defaultRegexPatternStyles: false,
                onMatch: (model) => captured = model,
              ),
            ),
          ),
        );

        // When
        await tester.enterText(find.byType(TextField), '%token');
        await tester.pump();

        // Then
        expect(captured, isNotNull);
        expect(captured!.text, '%token');
        expect(captured!.type, 'custom');
      },
    );

    testWidgets(
      'GIVEN onNonMatch callback WHEN plain text is typed THEN callback is forwarded by widget',
      (tester) async {
        // Given
        String? captured;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: RegexPatternTextField(
                regexPatternStyles: const [customStyle],
                defaultRegexPatternStyles: false,
                onNonMatch: (value) => captured = value,
              ),
            ),
          ),
        );

        // When
        await tester.enterText(find.byType(TextField), 'plain');
        await tester.pump();

        // Then
        expect(captured, 'plain');
      },
    );

    testWidgets(
      'GIVEN default regex styles enabled WHEN mixed text is typed THEN built-in patterns are matched accurately',
      (tester) async {
        // Given
        final controller = RegexPatternTextEditingController();

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: RegexPatternTextField(
                regexPatternController: controller,
                defaultRegexPatternStyles: true,
              ),
            ),
          ),
        );

        // When
        await tester.enterText(
          find.byType(TextField),
          'Hi @alice check https://flutter.dev mail user@example.com #dart',
        );
        await tester.pump();

        // Then
        final matches = controller.regexPatternMatchedList;
        expect(matches, hasLength(4));
        expect(matches[0].type, RegexPatternType.mention);
        expect(matches[0].text, '@alice');
        expect(matches[1].type, RegexPatternType.url);
        expect(matches[1].text, 'https://flutter.dev');
        expect(matches[2].type, RegexPatternType.email);
        expect(matches[2].text, 'user@example.com');
        expect(matches[3].type, RegexPatternType.hashtag);
        expect(matches[3].text, '#dart');

        controller.dispose();
      },
    );

    testWidgets(
      'GIVEN Flutter 3.50 TextField properties WHEN widget is built THEN TextField receives matching values',
      (tester) async {
        // Given
        void onTapUpOutside(PointerUpEvent event) {}
        const locales = [Locale('pt', 'BR')];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: RegexPatternTextField(
                decoration: null,
                stylusHandwritingEnabled: false,
                selectAllOnFocus: true,
                onTapUpOutside: onTapUpOutside,
                enableInlinePrediction: false,
                hintLocales: locales,
              ),
            ),
          ),
        );

        // When
        final textField = tester.widget<TextField>(find.byType(TextField));

        // Then
        expect(textField.decoration, isNull);
        expect(textField.stylusHandwritingEnabled, isFalse);
        expect(textField.selectAllOnFocus, isTrue);
        expect(textField.onTapUpOutside, equals(onTapUpOutside));
        expect(textField.enableInlinePrediction, isFalse);
        expect(textField.hintLocales, equals(locales));
      },
    );

    testWidgets(
      'GIVEN updated widget props WHEN rebuilt THEN styles, default toggle, and callbacks update reactively',
      (tester) async {
        final controller = RegexPatternTextEditingController();
        addTearDown(controller.dispose);

        var callbackLog = <String>[];

        Widget buildSubject({
          required bool useDefaults,
          required List<RegexPatternTextStyle<Object?>> styles,
          required RegexPatternMatchCallback onMatch,
          required ValueChanged<String> onNonMatch,
        }) {
          return MaterialApp(
            home: Scaffold(
              body: RegexPatternTextField(
                regexPatternController: controller,
                defaultRegexPatternStyles: useDefaults,
                regexPatternStyles: styles,
                onMatch: onMatch,
                onNonMatch: onNonMatch,
              ),
            ),
          );
        }

        await tester.pumpWidget(
          buildSubject(
            useDefaults: true,
            styles: const [customStyle],
            onMatch: (m) => callbackLog.add('v1-match:${m.text}'),
            onNonMatch: (t) => callbackLog.add('v1-nonmatch:$t'),
          ),
        );

        await tester.enterText(find.byType(TextField), '#tag %token');
        await tester.pump();
        expect(controller.regexPatternMatchedList, hasLength(2));

        callbackLog.clear();
        await tester.pumpWidget(
          buildSubject(
            useDefaults: false,
            styles: const [altStyle],
            onMatch: (m) => callbackLog.add('v2-match:${m.text}'),
            onNonMatch: (t) => callbackLog.add('v2-nonmatch:$t'),
          ),
        );

        expect(controller.regexPatternMatchedList, isEmpty);

        await tester.enterText(find.byType(TextField), r'$cash');
        await tester.pump();
        expect(callbackLog, contains(r'v2-match:$cash'));
        expect(callbackLog.any((e) => e.startsWith('v1-')), isFalse);

        callbackLog.clear();
        await tester.enterText(find.byType(TextField), 'plain');
        await tester.pump();
        expect(callbackLog, contains('v2-nonmatch:plain'));
        expect(callbackLog.any((e) => e.startsWith('v1-')), isFalse);
      },
    );

    testWidgets(
      'GIVEN swapped controller and unmount WHEN widget updates or disposes THEN external controllers stay alive and callbacks detach cleanly',
      (tester) async {
        final controllerA = RegexPatternTextEditingController(text: '%alpha');
        final controllerB = RegexPatternTextEditingController(text: '%beta');
        addTearDown(() {
          controllerA.dispose();
          controllerB.dispose();
        });

        final eventsA = <String>[];
        final eventsB = <String>[];

        Widget buildWithController(
          RegexPatternTextEditingController? controller,
          RegexPatternMatchCallback onMatch,
        ) {
          return MaterialApp(
            home: Scaffold(
              body: RegexPatternTextField(
                regexPatternController: controller,
                defaultRegexPatternStyles: false,
                regexPatternStyles: const [customStyle],
                onMatch: onMatch,
              ),
            ),
          );
        }

        // Start with internal controller, then switch to external A.
        await tester.pumpWidget(
          buildWithController(null, (m) => eventsA.add('internal:${m.text}')),
        );
        await tester.pumpWidget(
          buildWithController(controllerA, (m) => eventsA.add('A:${m.text}')),
        );

        await tester.enterText(find.byType(TextField), '%one');
        await tester.pump();
        expect(eventsA, contains('A:%one'));
        expect(eventsA.any((e) => e.startsWith('internal:')), isFalse);

        // Switch from external A to external B; A should have its widget callback detached.
        await tester.pumpWidget(
          buildWithController(controllerB, (m) => eventsB.add('B:${m.text}')),
        );
        expect(controllerA.onMatch, isNull);

        await tester.enterText(find.byType(TextField), '%two');
        await tester.pump();
        expect(eventsB, contains('B:%two'));
        expect(eventsB.any((e) => e.startsWith('internal')), isFalse);

        // Switch from external B back to internal, then unmount.
        await tester.pumpWidget(
          buildWithController(null, (m) => eventsB.add('internal2:${m.text}')),
        );
        expect(controllerB.onMatch, isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        expect(() => controllerA.text = 'still alive', returnsNormally);
        expect(() => controllerB.text = 'still alive', returnsNormally);
      },
    );

    testWidgets(
      'GIVEN external controller on unmount WHEN widget disposes THEN external controller remains usable and callback detaches',
      (tester) async {
        final controller = RegexPatternTextEditingController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: RegexPatternTextField(
                regexPatternController: controller,
                onMatch: (_) {},
                onNonMatch: (_) {},
              ),
            ),
          ),
        );

        expect(controller.onMatch, isNotNull);
        expect(controller.onNonMatch, isNotNull);

        await tester.pumpWidget(const SizedBox.shrink());

        expect(controller.onMatch, isNull);
        expect(controller.onNonMatch, isNull);
        expect(() => controller.text = 'usable', returnsNormally);
      },
    );
  });
}
