import 'package:regex_pattern_text_field/helpers/regex_pattern_type.dart';
import 'package:regex_pattern_text_field/models/regex_pattern_text_style.dart';

/// Utilities for resolving default and custom [RegexPatternTextStyle] rules.
abstract final class RegexPatternTextStyleHelper {
  static final Expando<RegExp> _compiledPatternCache = Expando<RegExp>(
    'regex_pattern_cache',
  );

  /// Unmodifiable list of built-in styles derived from [RegexPatternType.values].
  static final List<RegexPatternTextStyle<Object?>> defaultTextPartStyleList =
      List<RegexPatternTextStyle<Object?>>.unmodifiable(
        RegexPatternType.values.map(
          (type) => RegexPatternTextStyle<RegexPatternType>(
            regexPattern: type.pattern,
            textStyle: type.style,
            type: type,
          ),
        ),
      );

  /// Returns the first style in [partStyleList] whose compiled pattern matches
  /// [textPart], or `null` when no rule matches.
  ///
  /// Rules with an empty [RegexPatternTextStyle.regexPattern] are skipped.
  static RegexPatternTextStyle<T>? findMatchingTextStyle<T>(
    String textPart,
    List<RegexPatternTextStyle<T>>? partStyleList,
  ) {
    if (textPart.isEmpty || partStyleList == null || partStyleList.isEmpty) {
      return null;
    }

    for (final style in partStyleList) {
      if (style.regexPattern.isEmpty) {
        continue;
      }

      final compiledPattern = _compiledPatternCache[style] ??= style.toRegExp();

      if (compiledPattern.hasMatch(textPart)) {
        return style;
      }
    }

    return null;
  }
}
