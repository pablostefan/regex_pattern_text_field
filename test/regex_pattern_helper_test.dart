import 'package:flutter_test/flutter_test.dart';
import 'package:regex_pattern_text_field/helpers/regex_pattern_helper.dart';

void main() {
  group('RegexPatternHelper', () {
    group('email', () {
      final emailRegex = RegExp(
        RegexPatternHelper.email,
        multiLine: true,
        caseSensitive: false,
      );

      test(
        'GIVEN valid emails in various contexts WHEN matched THEN captures exact email substrings',
        () {
          final cases = <String, List<String>>{
            'user@example.com': ['user@example.com'],
            'Contact me at user@example.com': ['user@example.com'],
            'alice.bob+tag@sub.domain.co.uk': [
              'alice.bob+tag@sub.domain.co.uk',
            ],
            'first_last-123@my-domain.dev': ['first_last-123@my-domain.dev'],
            'a@b.co': ['a@b.co'],
            'user@127.0.0.1': ['user@127.0.0.1'],
            '(user@example.com).': ['user@example.com'],
            'Email: "user@example.com", thanks!': ['user@example.com'],
            'foo@bar.com and baz@qux.org': ['foo@bar.com', 'baz@qux.org'],
            'Try: #flutter @user user@mail.com https://flutter.dev %token': [
              'user@mail.com',
            ],
          };

          for (final entry in cases.entries) {
            final matches = emailRegex
                .allMatches(entry.key)
                .map((m) => m.group(0))
                .toList();
            expect(matches, equals(entry.value), reason: 'Input: ${entry.key}');
          }
        },
      );

      test(
        'GIVEN non-email tokens and malformed emails WHEN matched THEN returns empty',
        () {
          const invalidInputs = <String>[
            'plain text with no email',
            'hello @user #flutter',
            'invalid@nodot',
            'not-an-email@.com',
            'not-an-email@domain-.com',
            'not-an-email@-domain.com',
          ];

          for (final input in invalidInputs) {
            expect(
              emailRegex.allMatches(input),
              isEmpty,
              reason: 'Input should not match: $input',
            );
          }
        },
      );
    });

    test(
      'GIVEN built-in url, hashtag, and mention patterns WHEN matched THEN captures expected tokens',
      () {
        final urlRegex = RegExp(RegexPatternHelper.url, caseSensitive: false);
        final hashtagRegex = RegExp(RegexPatternHelper.hashtag);
        final mentionRegex = RegExp(RegexPatternHelper.mention);

        expect(
          urlRegex
              .allMatches(
                'Visit (https://flutter.dev) or www.google.com and https://example.com/path?a=1&b=2#sec',
              )
              .map((m) => m.group(0))
              .toList(),
          [
            'https://flutter.dev',
            'www.google.com',
            'https://example.com/path?a=1&b=2#sec',
          ],
        );

        expect(
          hashtagRegex
              .allMatches('Love #flutter and #código_2026!')
              .map((m) => m.group(0))
              .toList(),
          ['#flutter', '#código_2026'],
        );

        expect(
          mentionRegex
              .allMatches('Hello @alice and @joão_silva!')
              .map((m) => m.group(0))
              .toList(),
          ['@alice', '@joão_silva'],
        );
      },
    );

    test(
      'GIVEN built-in social, github, phone, and dateTime patterns WHEN matched THEN matches canonical formats',
      () {
        expect(
          RegExp(RegexPatternHelper.github).hasMatch(
            'https://github.com/pablostefan/regex_pattern_text_field.git',
          ),
          isTrue,
        );
        expect(
          RegExp(RegexPatternHelper.github).hasMatch('git@github.com:u/r.git'),
          isTrue,
        );
        expect(
          RegExp(RegexPatternHelper.twitter).hasMatch('tw: @flutterdev'),
          isTrue,
        );
        expect(
          RegExp(RegexPatternHelper.facebook).hasMatch('fb: @flutterdev'),
          isTrue,
        );
        expect(
          RegExp(RegexPatternHelper.instagram).hasMatch('insta: @flutterdev'),
          isTrue,
        );
        expect(
          RegExp(RegexPatternHelper.phone).hasMatch('+55 11 99999-9999'),
          isTrue,
        );
        expect(
          RegExp(RegexPatternHelper.dateTime).hasMatch('08 Jan 2026'),
          isTrue,
        );
      },
    );
  });
}
