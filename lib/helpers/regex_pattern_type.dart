import 'package:material_ui/material_ui.dart';
import 'package:regex_pattern_text_field/helpers/regex_pattern_helper.dart';

/// Built-in pattern categories enabled when `defaultRegexPatternStyles` is `true`.
enum RegexPatternType {
  /// Matches email addresses.
  email,

  /// Matches HTTP, HTTPS, and `www.` URLs.
  url,

  /// Matches `#hashtag` tokens.
  hashtag,

  /// Matches `@mention` tokens.
  mention,
}

/// Default regular expressions and text styles for each [RegexPatternType].
extension RegexPatternTypeExtension on RegexPatternType {
  /// The default regex pattern string associated with this pattern type.
  String get pattern => switch (this) {
    RegexPatternType.url => RegexPatternHelper.url,
    RegexPatternType.hashtag => RegexPatternHelper.hashtag,
    RegexPatternType.mention => RegexPatternHelper.mention,
    RegexPatternType.email => RegexPatternHelper.email,
  };

  /// The default [TextStyle] applied to matches of this pattern type.
  TextStyle get style => switch (this) {
    RegexPatternType.url => const TextStyle(
      color: Colors.blue,
      decoration: TextDecoration.underline,
      decorationColor: Colors.blue,
    ),
    RegexPatternType.hashtag => const TextStyle(
      color: Colors.blueAccent,
      fontWeight: FontWeight.bold,
    ),
    RegexPatternType.mention => const TextStyle(
      color: Colors.cyan,
      fontWeight: FontWeight.bold,
    ),
    RegexPatternType.email => const TextStyle(
      color: Colors.blueGrey,
      fontWeight: FontWeight.bold,
    ),
  };
}
