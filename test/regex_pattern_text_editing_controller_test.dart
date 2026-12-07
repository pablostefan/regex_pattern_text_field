import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regex_pattern_text_field/regex_pattern_text_field.dart';

void main() {
  const customStyle = RegexPatternTextStyle<Object?>(
    type: 'custom',
    regexPattern: r'%+([a-zA-Z]+)',
    textStyle: TextStyle(color: Colors.pink),
  );

  group('RegexPatternTextEditingController', () {
    test(
      'GIVEN custom style WHEN getting matched list THEN returns typed match',
      () {
        // Given
        final controller = RegexPatternTextEditingController();
        controller.setRegexPatternStyle(const [customStyle], false);

        // When
        controller.text = 'prefix %token suffix';
        final matches = controller.regexPatternMatchedList;

        // Then
        expect(matches, hasLength(1));
        expect(matches.first.type, 'custom');
        expect(matches.first.text, '%token');
        expect(matches.first.start, 7);
        expect(matches.first.end, 13);
      },
    );

    test(
      'GIVEN token match at cursor WHEN value changes THEN onMatch is fired with full-text offsets after value update',
      () {
        // Given
        final controller = RegexPatternTextEditingController();
        controller.setRegexPatternStyle(const [customStyle], false);

        RegexPatternMatched<Object?>? captured;
        String? observedTextDuringCallback;
        controller.setOnMatch((match) {
          captured = match;
          observedTextDuringCallback = controller.text;
        });

        // When
        controller.value = const TextEditingValue(
          text: 'prefix %token',
          selection: TextSelection.collapsed(offset: 13),
        );

        // Then
        expect(captured, isNotNull);
        expect(captured!.text, '%token');
        expect(captured!.type, 'custom');
        expect(captured!.start, 7);
        expect(captured!.end, 13);
        expect(observedTextDuringCallback, 'prefix %token');
      },
    );

    test(
      'GIVEN token without match WHEN value changes THEN onNonMatch is fired',
      () {
        // Given
        final controller = RegexPatternTextEditingController();
        controller.setRegexPatternStyle(const [customStyle], false);

        String? captured;
        controller.setOnNonMatch((value) => captured = value);

        // When
        controller.value = const TextEditingValue(
          text: 'plain',
          selection: TextSelection.collapsed(offset: 5),
        );

        // Then
        expect(captured, 'plain');
      },
    );

    test(
      'GIVEN cursor on whitespace WHEN value changes THEN no callbacks are fired',
      () {
        // Given
        final controller = RegexPatternTextEditingController();
        controller.setRegexPatternStyle(const [customStyle], false);

        RegexPatternMatched<Object?>? onMatchValue;
        String? onNonMatchValue;
        controller.setOnMatch((match) => onMatchValue = match);
        controller.setOnNonMatch((value) => onNonMatchValue = value);

        // When
        controller.value = const TextEditingValue(
          text: 'hello  world',
          selection: TextSelection.collapsed(offset: 6),
        );

        // Then
        expect(onMatchValue, isNull);
        expect(onNonMatchValue, isNull);
      },
    );

    test(
      'GIVEN tabs and line breaks WHEN matching at cursor THEN token is extracted correctly',
      () {
        // Given
        final controller = RegexPatternTextEditingController();
        controller.setRegexPatternStyle(const [customStyle], false);

        RegexPatternMatched<Object?>? captured;
        controller.setOnMatch((match) => captured = match);

        // When
        controller.value = const TextEditingValue(
          text: 'line1\n\t%token\tline2',
          selection: TextSelection.collapsed(offset: 13),
        );

        // Then
        expect(captured, isNotNull);
        expect(captured!.text, '%token');
        expect(captured!.start, 7);
        expect(captured!.end, 13);
      },
    );

    test(
      'GIVEN multi-word pattern at cursor WHEN value changes THEN onMatch receives full multi-word match',
      () {
        // Given
        final controller = RegexPatternTextEditingController(
          regexPatternStyles: const [
            RegexPatternTextStyle<String>(
              type: 'date',
              regexPattern: RegexPatternHelper.dateTime,
              textStyle: TextStyle(color: Colors.red),
            ),
          ],
        );

        RegexPatternMatched<Object?>? captured;
        controller.setOnMatch((match) => captured = match);

        // When
        controller.value = const TextEditingValue(
          text: 'Date: 08 Jan 2026',
          selection: TextSelection.collapsed(offset: 17),
        );

        // Then
        expect(captured, isNotNull);
        expect(captured!.type, 'date');
        expect(captured!.text, '08 Jan 2026');
        expect(captured!.start, 6);
        expect(captured!.end, 17);
      },
    );

    test(
      'GIVEN case-sensitive style WHEN input casing differs THEN does not match and fires onNonMatch',
      () {
        // Given
        final controller = RegexPatternTextEditingController();
        controller.setRegexPatternStyle(const [
          RegexPatternTextStyle<Object?>(
            type: 'strict',
            regexPattern: r'ABC',
            textStyle: TextStyle(color: Colors.purple),
            caseSensitive: true,
          ),
        ], false);
        String? nonMatch;
        controller.setOnNonMatch((value) => nonMatch = value);

        // When
        controller.value = const TextEditingValue(
          text: 'abc',
          selection: TextSelection.collapsed(offset: 3),
        );

        // Then
        expect(controller.regexPatternMatchedList, isEmpty);
        expect(nonMatch, 'abc');

        // When matching exact case
        controller.text = 'ABC';
        expect(controller.regexPatternMatchedList, hasLength(1));
        expect(controller.regexPatternMatchedList.first.type, 'strict');
      },
    );

    test(
      'GIVEN multiLine false vs true WHEN using line anchors THEN multiLine flag is respected per rule',
      () {
        // Given
        final controller = RegexPatternTextEditingController(
          regexPatternStyles: const [
            RegexPatternTextStyle<String>(
              type: 'singleLineStart',
              regexPattern: r'^hello',
              textStyle: TextStyle(color: Colors.blue),
              multiLine: false,
            ),
            RegexPatternTextStyle<String>(
              type: 'multiLineStart',
              regexPattern: r'^world',
              textStyle: TextStyle(color: Colors.green),
              multiLine: true,
            ),
          ],
        );

        // When
        controller.text = 'first\nhello\nworld';
        final matches = controller.regexPatternMatchedList;

        // Then
        expect(matches, hasLength(1));
        expect(matches.first.type, 'multiLineStart');
        expect(matches.first.text, 'world');
      },
    );

    test(
      'GIVEN dotAll and unicode flags WHEN matching text THEN flags are respected',
      () {
        // Given
        final controller = RegexPatternTextEditingController(
          regexPatternStyles: const [
            RegexPatternTextStyle<String>(
              type: 'dotAllBlock',
              regexPattern: r'\[.*?\]',
              textStyle: TextStyle(color: Colors.teal),
              dotAll: true,
            ),
            RegexPatternTextStyle<String>(
              type: 'unicodeLetter',
              regexPattern: r'\p{L}+',
              textStyle: TextStyle(color: Colors.orange),
              unicode: true,
            ),
          ],
        );

        // When
        controller.text = '[a\nb] café';
        final matches = controller.regexPatternMatchedList;

        // Then
        expect(matches, hasLength(2));
        expect(matches[0].type, 'dotAllBlock');
        expect(matches[0].text, '[a\nb]');
        expect(matches[1].type, 'unicodeLetter');
        expect(matches[1].text, 'café');
      },
    );

    test(
      'GIVEN empty style list WHEN querying matches THEN returns empty list',
      () {
        // Given
        final controller = RegexPatternTextEditingController();
        controller.setRegexPatternStyle(const [], false);

        // When
        controller.text = '%token';
        final matches = controller.regexPatternMatchedList;

        // Then
        expect(matches, isEmpty);
      },
    );

    test(
      'GIVEN zero-length regex pattern WHEN resolving matches and building span THEN does not hang or emit empty matches',
      () {
        // Given
        final controller = RegexPatternTextEditingController(
          text: 'abc',
          regexPatternStyles: const [
            RegexPatternTextStyle<String>(
              type: 'zero',
              regexPattern: r'z*',
              textStyle: TextStyle(color: Colors.red),
            ),
          ],
        );

        // When
        final matches = controller.regexPatternMatchedList;
        final span = controller.buildTextSpan(
          context: null,
          style: const TextStyle(color: Colors.black),
          withComposing: false,
        );

        // Then
        expect(matches, isEmpty);
        final children = span.children ?? <InlineSpan>[];
        expect(children, hasLength(1));
        expect((children.first as TextSpan).text, 'abc');
      },
    );

    test(
      'GIVEN no styles WHEN building text span THEN all text stays unstyled',
      () {
        // Given
        final controller = RegexPatternTextEditingController();
        controller.setRegexPatternStyle(const [], false);
        controller.text = 'plain text';

        // When
        final span = controller.buildTextSpan(
          context: null,
          style: const TextStyle(color: Colors.black),
          withComposing: false,
        );

        // Then
        final children = span.children ?? <InlineSpan>[];
        expect(children, hasLength(1));
        expect((children.first as TextSpan).text, 'plain text');
      },
    );

    test(
      'GIVEN matching and non-matching text WHEN building text span THEN keeps segment boundaries',
      () {
        // Given
        final controller = RegexPatternTextEditingController();
        controller.setRegexPatternStyle(const [
          RegexPatternTextStyle<Object?>(
            type: 'custom',
            regexPattern: r'%+([a-zA-Z]+)',
            textStyle: TextStyle(color: Colors.red),
          ),
        ], false);
        controller.text = 'mail %token tail';

        // When
        final span = controller.buildTextSpan(
          context: null,
          style: const TextStyle(color: Colors.black),
          withComposing: false,
        );

        // Then
        final children = span.children ?? <InlineSpan>[];
        expect(children, hasLength(3));
        expect((children[0] as TextSpan).text, 'mail ');
        expect((children[1] as TextSpan).text, '%token');
        expect((children[2] as TextSpan).text, ' tail');
        expect((children[1] as TextSpan).style?.color, Colors.red);
      },
    );

    test(
      'GIVEN composing range WHEN buildTextSpan called with withComposing true THEN underlines composing range and preserves existing decorations',
      () {
        // Given
        final controller = RegexPatternTextEditingController.fromValue(
          const TextEditingValue(
            text: 'go %tok tail',
            selection: TextSelection.collapsed(offset: 7),
            composing: TextRange(start: 1, end: 7),
          ),
          regexPatternStyles: const [
            RegexPatternTextStyle<String>(
              type: 'custom',
              regexPattern: r'%+([a-zA-Z]+)',
              textStyle: TextStyle(
                color: Colors.blue,
                decoration: TextDecoration.lineThrough,
                decorationColor: Colors.blue,
              ),
            ),
          ],
        );

        // When
        final span = controller.buildTextSpan(
          context: null,
          style: const TextStyle(color: Colors.black),
          withComposing: true,
        );

        // Then
        final children = (span.children ?? <InlineSpan>[]).cast<TextSpan>();
        expect(children.map((c) => c.text).toList(), [
          'g',
          'o ',
          '%tok',
          ' tail',
        ]);
        expect(children[0].style?.decoration, isNull);
        expect(children[1].style?.decoration, TextDecoration.underline);
        expect(children[2].style?.color, Colors.blue);
        expect(
          children[2].style?.decoration?.contains(TextDecoration.underline),
          isTrue,
        );
        expect(
          children[2].style?.decoration?.contains(TextDecoration.lineThrough),
          isTrue,
        );
        expect(children[3].style?.decoration, isNull);
      },
    );

    test(
      'GIVEN setRegexPatternStyle WHEN notify true vs false THEN controls listener notifications and invalidates cache',
      () {
        // Given
        final controller = RegexPatternTextEditingController(text: '%token');
        var notifyCount = 0;
        controller.addListener(() => notifyCount++);

        // When
        controller.setRegexPatternStyle(
          const [customStyle],
          false,
          notify: false,
        );

        // Then
        expect(notifyCount, 0);
        expect(controller.regexPatternMatchedList, hasLength(1));

        // When
        controller.setRegexPatternStyle(const [], false, notify: true);

        // Then
        expect(notifyCount, 1);
        expect(controller.regexPatternMatchedList, isEmpty);
      },
    );

    test(
      'GIVEN RegexPatternMatched and RegexPatternTextStyle WHEN using value semantics THEN equality, hashCode, copyWith, and toString work',
      () {
        // Given
        final patternA = RegExp(r'%[a-z]+', caseSensitive: false);
        final patternB = RegExp(r'%[a-z]+', caseSensitive: false);
        final matchA = RegexPatternMatched<String>(
          type: 'tag',
          text: '%abc',
          start: 0,
          end: 4,
          pattern: patternA,
        );
        final matchB = RegexPatternMatched<String>(
          type: 'tag',
          text: '%abc',
          start: 0,
          end: 4,
          pattern: patternB,
        );

        expect(matchA, equals(matchB));
        expect(matchA.hashCode, equals(matchB.hashCode));
        expect(matchA.copyWith(type: null).type, isNull);
        expect(matchA.copyWith(start: 2).start, 2);
        expect(matchA.toString(), contains('%abc'));

        const styleA = RegexPatternTextStyle<String>(
          type: 'tag',
          regexPattern: r'%[a-z]+',
          textStyle: TextStyle(color: Colors.red),
        );
        final styleB = styleA.copyWith(dotAll: true);
        expect(styleA, equals(styleA.copyWith()));
        expect(styleA.hashCode, equals(styleA.copyWith().hashCode));
        expect(styleB.dotAll, isTrue);
        expect(styleB, isNot(equals(styleA)));
        expect(styleA.toString(), contains('RegexPatternTextStyle'));
      },
    );

    test(
      'GIVEN enhanced constructors with callbacks and styles WHEN initialized THEN callbacks and unmodifiable styles work',
      () {
        // Given
        RegexPatternMatched<Object?>? matched;
        String? nonMatched;

        final controller = RegexPatternTextEditingController(
          text: '%init',
          regexPatternStyles: const [customStyle],
          defaultRegexPatternStyles: true,
          onMatch: (m) => matched = m,
          onNonMatch: (t) => nonMatched = t,
        );

        expect(controller.regexPatternMatchedList, hasLength(1));
        expect(controller.regexPatternStyles, hasLength(5));
        expect(
          () => controller.regexPatternStyles.clear(),
          throwsUnsupportedError,
        );

        controller.value = const TextEditingValue(
          text: 'plain',
          selection: TextSelection.collapsed(offset: 5),
        );
        expect(nonMatched, 'plain');
        expect(matched, isNull);

        RegexPatternMatched<Object?>? fromValueMatched;
        final fromValueController = RegexPatternTextEditingController.fromValue(
          const TextEditingValue(
            text: '%alpha',
            selection: TextSelection.collapsed(offset: 6),
          ),
          regexPatternStyles: const [customStyle],
          onMatch: (m) => fromValueMatched = m,
        );

        expect(fromValueController.regexPatternMatchedList, hasLength(1));
        fromValueController.value = const TextEditingValue(
          text: '%beta',
          selection: TextSelection.collapsed(offset: 5),
        );
        expect(fromValueMatched?.text, '%beta');
      },
    );
  });
}
