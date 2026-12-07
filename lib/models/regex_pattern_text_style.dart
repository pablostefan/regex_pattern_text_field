import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

const Object _unset = Object();

/// Associates a regular expression pattern with a [TextStyle] and optional
/// typed metadata [T].
@immutable
class RegexPatternTextStyle<T> {
  /// Optional typed metadata attached to matches produced by this rule.
  final T? type;

  /// The regular expression source string used to match text segments.
  final String regexPattern;

  /// The [TextStyle] applied to text matching [regexPattern].
  final TextStyle textStyle;

  /// Whether matching is case-sensitive. Defaults to `false`.
  final bool caseSensitive;

  /// Whether `^` and `$` match line boundaries. Defaults to `true`.
  final bool multiLine;

  /// Whether `.` matches line terminators. Defaults to `false`.
  final bool dotAll;

  /// Whether Unicode mode is enabled on the compiled [RegExp]. Defaults to `false`.
  final bool unicode;

  /// Creates a pattern styling rule.
  const RegexPatternTextStyle({
    required this.regexPattern,
    required this.textStyle,
    this.type,
    this.caseSensitive = false,
    this.multiLine = true,
    this.dotAll = false,
    this.unicode = false,
  });

  /// Compiles this rule into a [RegExp] using its configured flags.
  RegExp toRegExp() {
    return RegExp(
      regexPattern,
      caseSensitive: caseSensitive,
      multiLine: multiLine,
      dotAll: dotAll,
      unicode: unicode,
    );
  }

  /// Returns `true` if [value] contains a match for [regexPattern].
  ///
  /// Returns `false` when [value] or [regexPattern] is empty.
  bool matches(String value) {
    if (value.isEmpty || regexPattern.isEmpty) {
      return false;
    }

    return toRegExp().hasMatch(value);
  }

  /// Returns a copy of this style rule with the provided fields replaced.
  RegexPatternTextStyle<T> copyWith({
    Object? type = _unset,
    String? regexPattern,
    TextStyle? textStyle,
    bool? caseSensitive,
    bool? multiLine,
    bool? dotAll,
    bool? unicode,
  }) {
    return RegexPatternTextStyle<T>(
      type: identical(type, _unset) ? this.type : type as T?,
      regexPattern: regexPattern ?? this.regexPattern,
      textStyle: textStyle ?? this.textStyle,
      caseSensitive: caseSensitive ?? this.caseSensitive,
      multiLine: multiLine ?? this.multiLine,
      dotAll: dotAll ?? this.dotAll,
      unicode: unicode ?? this.unicode,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is RegexPatternTextStyle<T> &&
        other.type == type &&
        other.regexPattern == regexPattern &&
        other.textStyle == textStyle &&
        other.caseSensitive == caseSensitive &&
        other.multiLine == multiLine &&
        other.dotAll == dotAll &&
        other.unicode == unicode;
  }

  @override
  int get hashCode => Object.hash(
    type,
    regexPattern,
    textStyle,
    caseSensitive,
    multiLine,
    dotAll,
    unicode,
  );

  @override
  String toString() {
    return 'RegexPatternTextStyle<$T>(type: $type, regexPattern: $regexPattern, '
        'textStyle: $textStyle, caseSensitive: $caseSensitive, '
        'multiLine: $multiLine, dotAll: $dotAll, unicode: $unicode)';
  }
}
