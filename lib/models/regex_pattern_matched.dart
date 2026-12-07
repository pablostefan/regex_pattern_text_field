import 'package:flutter/foundation.dart';

const Object _unset = Object();

/// Metadata describing a single regex match found in a text field.
///
/// The optional type parameter [T] carries custom rule metadata associated with
/// the matching [RegexPatternTextStyle].
@immutable
class RegexPatternMatched<T> {
  /// Optional typed metadata associated with the matched pattern rule.
  final T? type;

  /// The pattern instance that produced this match.
  final Pattern pattern;

  /// The matched substring.
  final String text;

  /// The inclusive start index of [text] in the full input string.
  final int start;

  /// The exclusive end index of [text] in the full input string.
  final int end;

  /// Creates a [RegexPatternMatched] entry for a matched substring.
  const RegexPatternMatched({
    required this.text,
    required this.start,
    required this.end,
    required this.pattern,
    this.type,
  });

  /// Returns a copy of this match with the provided fields replaced.
  RegexPatternMatched<T> copyWith({
    Object? type = _unset,
    Pattern? pattern,
    String? text,
    int? start,
    int? end,
  }) {
    return RegexPatternMatched<T>(
      type: identical(type, _unset) ? this.type : type as T?,
      pattern: pattern ?? this.pattern,
      text: text ?? this.text,
      start: start ?? this.start,
      end: end ?? this.end,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is RegexPatternMatched<T> &&
        other.type == type &&
        other.text == text &&
        other.start == start &&
        other.end == end &&
        _patternsEqual(other.pattern, pattern);
  }

  @override
  int get hashCode =>
      Object.hash(type, text, start, end, _patternHash(pattern));

  @override
  String toString() {
    return 'RegexPatternMatched<$T>(type: $type, text: $text, '
        'start: $start, end: $end, pattern: $pattern)';
  }
}

bool _patternsEqual(Pattern a, Pattern b) {
  if (identical(a, b)) {
    return true;
  }
  if (a is RegExp && b is RegExp) {
    return a.pattern == b.pattern &&
        a.isCaseSensitive == b.isCaseSensitive &&
        a.isMultiLine == b.isMultiLine &&
        a.isDotAll == b.isDotAll &&
        a.isUnicode == b.isUnicode;
  }
  return a == b;
}

int _patternHash(Pattern pattern) {
  if (pattern is RegExp) {
    return Object.hash(
      pattern.pattern,
      pattern.isCaseSensitive,
      pattern.isMultiLine,
      pattern.isDotAll,
      pattern.isUnicode,
    );
  }
  return pattern.hashCode;
}
