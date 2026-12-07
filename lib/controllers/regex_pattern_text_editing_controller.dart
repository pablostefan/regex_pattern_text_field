import 'package:flutter/widgets.dart';
import 'package:regex_pattern_text_field/helpers/regex_pattern_text_style_helper.dart';
import 'package:regex_pattern_text_field/models/regex_pattern_matched.dart';
import 'package:regex_pattern_text_field/models/regex_pattern_text_style.dart';

/// A [TextEditingController] that highlights substrings matching configured
/// [RegexPatternTextStyle] rules and notifies listeners on cursor matches.
class RegexPatternTextEditingController extends TextEditingController {
  static final RegExp _tokenSeparator = RegExp(r'\s+');
  static const String _emptyString = '';

  List<RegexPatternTextStyle<Object?>> _textPartStyleList = const [];
  List<_CompiledPatternRule> _compiledRules = const [];
  ValueChanged<RegexPatternMatched<Object?>>? _onMatch;
  ValueChanged<String>? _onNonMatch;

  String? _cachedText;
  List<_ResolvedMatch> _cachedMatches = const [];

  /// Creates a controller with optional initial [text], style rules, and
  /// match/non-match callbacks.
  RegexPatternTextEditingController({
    super.text,
    List<RegexPatternTextStyle<Object?>>? regexPatternStyles,
    bool defaultRegexPatternStyles = false,
    this._onMatch,
    this._onNonMatch,
  }) {
    setRegexPatternStyle(
      regexPatternStyles,
      defaultRegexPatternStyles,
      notify: false,
    );
  }

  /// Creates a controller from an initial [TextEditingValue], with optional
  /// style rules and match/non-match callbacks.
  RegexPatternTextEditingController.fromValue(
    super.value, {
    List<RegexPatternTextStyle<Object?>>? regexPatternStyles,
    bool defaultRegexPatternStyles = false,
    this._onMatch,
    this._onNonMatch,
  }) : super.fromValue() {
    setRegexPatternStyle(
      regexPatternStyles,
      defaultRegexPatternStyles,
      notify: false,
    );
  }

  /// Callback invoked when the text at the cursor matches a configured rule.
  ValueChanged<RegexPatternMatched<Object?>>? get onMatch => _onMatch;

  /// Callback invoked when the non-whitespace token at the cursor does not
  /// match any configured rule.
  ValueChanged<String>? get onNonMatch => _onNonMatch;

  /// Unmodifiable view of the currently active pattern style rules.
  List<RegexPatternTextStyle<Object?>> get regexPatternStyles =>
      List<RegexPatternTextStyle<Object?>>.unmodifiable(_textPartStyleList);

  /// Sets or clears the [onMatch] callback.
  void setOnMatch(ValueChanged<RegexPatternMatched<Object?>>? onMatch) =>
      _onMatch = onMatch;

  /// Sets or clears the [onNonMatch] callback.
  void setOnNonMatch(ValueChanged<String>? onNonMatch) =>
      _onNonMatch = onNonMatch;

  /// All non-overlapping matches currently found in [text], ordered from start
  /// to end.
  List<RegexPatternMatched<Object?>> get regexPatternMatchedList =>
      _resolveMatches(text).map((item) => item.toModel()).toList();

  @override
  set value(TextEditingValue newValue) {
    super.value = newValue;

    final fullText = newValue.text;
    if (fullText.isEmpty) {
      return;
    }

    final cursor = newValue.selection.baseOffset.clamp(0, fullText.length);
    for (final match in _resolveMatches(fullText)) {
      if (match.start <= cursor && cursor <= match.end) {
        _onMatch?.call(match.toModel());
        return;
      }
    }

    final token = _extractTokenAtCursor(newValue);
    if (token.isNotEmpty) {
      _onNonMatch?.call(token);
    }
  }

  /// Configures the pattern rules used for matching and styling.
  ///
  /// When [defaultRegexPatternStyles] is `true`, built-in rules from
  /// [RegexPatternTextStyleHelper.defaultTextPartStyleList] are appended after
  /// [regexPatternStyles] so custom rules take priority on identical starts.
  ///
  /// Set [notify] to `false` when calling during widget initialization or
  /// updates to avoid triggering listeners mid-build.
  void setRegexPatternStyle(
    List<RegexPatternTextStyle<Object?>>? regexPatternStyles,
    bool defaultRegexPatternStyles, {
    bool notify = true,
  }) {
    _textPartStyleList = defaultRegexPatternStyles
        ? [
            ...?regexPatternStyles,
            ...RegexPatternTextStyleHelper.defaultTextPartStyleList,
          ]
        : [...?regexPatternStyles];

    _compiledRules = _textPartStyleList
        .where((style) => style.regexPattern.isNotEmpty)
        .map(
          (style) =>
              _CompiledPatternRule(style: style, regExp: style.toRegExp()),
        )
        .toList(growable: false);

    _cachedText = null;
    _cachedMatches = const [];

    if (notify) {
      notifyListeners();
    }
  }

  List<_ResolvedMatch> _resolveMatches(String input) {
    if (_cachedText == input) {
      return _cachedMatches;
    }

    if (input.isEmpty || _compiledRules.isEmpty) {
      _cachedText = input;
      _cachedMatches = const [];
      return _cachedMatches;
    }

    final candidates = <_MatchCandidate>[];
    for (var ruleIndex = 0; ruleIndex < _compiledRules.length; ruleIndex++) {
      final rule = _compiledRules[ruleIndex];
      for (final match in rule.regExp.allMatches(input)) {
        if (match.start < match.end) {
          candidates.add(
            _MatchCandidate(ruleIndex: ruleIndex, rule: rule, match: match),
          );
        }
      }
    }

    if (candidates.isEmpty) {
      _cachedText = input;
      _cachedMatches = const [];
      return _cachedMatches;
    }

    candidates.sort((a, b) {
      final startComparison = a.match.start.compareTo(b.match.start);
      if (startComparison != 0) {
        return startComparison;
      }
      final ruleComparison = a.ruleIndex.compareTo(b.ruleIndex);
      if (ruleComparison != 0) {
        return ruleComparison;
      }
      return b.match.end.compareTo(a.match.end);
    });

    final resolved = <_ResolvedMatch>[];
    var cursor = 0;
    for (final candidate in candidates) {
      if (candidate.match.start >= cursor) {
        resolved.add(
          _ResolvedMatch(
            rule: candidate.rule,
            text: candidate.match.group(0) ?? _emptyString,
            start: candidate.match.start,
            end: candidate.match.end,
          ),
        );
        cursor = candidate.match.end;
      }
    }

    _cachedText = input;
    _cachedMatches = List<_ResolvedMatch>.unmodifiable(resolved);
    return _cachedMatches;
  }

  String _extractTokenAtCursor(TextEditingValue value) {
    final fullText = value.text;
    if (fullText.isEmpty) {
      return _emptyString;
    }

    final cursor = value.selection.baseOffset.clamp(0, fullText.length);

    var tokenStart = cursor;
    while (tokenStart > 0 && !_isTokenSeparator(fullText[tokenStart - 1])) {
      tokenStart--;
    }

    var tokenEnd = cursor;
    while (tokenEnd < fullText.length &&
        !_isTokenSeparator(fullText[tokenEnd])) {
      tokenEnd++;
    }

    if (tokenStart >= tokenEnd) {
      return _emptyString;
    }

    return fullText.substring(tokenStart, tokenEnd);
  }

  bool _isTokenSeparator(String char) {
    return _tokenSeparator.hasMatch(char);
  }

  @override
  TextSpan buildTextSpan({
    BuildContext? context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final currentText = text;
    if (currentText.isEmpty) {
      return TextSpan(style: style, children: const []);
    }

    final matches = _resolveMatches(currentText);
    final segments = <_StyledSegment>[];

    var cursor = 0;
    for (final match in matches) {
      if (match.start > cursor) {
        segments.add(_StyledSegment(cursor, match.start, style));
      }
      segments.add(
        _StyledSegment(match.start, match.end, match.rule.style.textStyle),
      );
      cursor = match.end;
    }
    if (cursor < currentText.length) {
      segments.add(_StyledSegment(cursor, currentText.length, style));
    }

    final composing = value.composing;
    final applyComposing =
        withComposing &&
        value.isComposingRangeValid &&
        !composing.isCollapsed &&
        composing.end <= currentText.length;

    final children = <TextSpan>[];
    for (final segment in segments) {
      if (!applyComposing ||
          segment.end <= composing.start ||
          segment.start >= composing.end) {
        children.add(
          TextSpan(
            text: currentText.substring(segment.start, segment.end),
            style: segment.style,
          ),
        );
        continue;
      }

      final overlapStart = segment.start > composing.start
          ? segment.start
          : composing.start;
      final overlapEnd = segment.end < composing.end
          ? segment.end
          : composing.end;

      if (segment.start < overlapStart) {
        children.add(
          TextSpan(
            text: currentText.substring(segment.start, overlapStart),
            style: segment.style,
          ),
        );
      }

      final baseDecoration = segment.style?.decoration;
      final composingDecoration = baseDecoration == null
          ? TextDecoration.underline
          : TextDecoration.combine([baseDecoration, TextDecoration.underline]);
      final composingStyle = (segment.style ?? const TextStyle()).copyWith(
        decoration: composingDecoration,
      );

      children.add(
        TextSpan(
          text: currentText.substring(overlapStart, overlapEnd),
          style: composingStyle,
        ),
      );

      if (overlapEnd < segment.end) {
        children.add(
          TextSpan(
            text: currentText.substring(overlapEnd, segment.end),
            style: segment.style,
          ),
        );
      }
    }

    return TextSpan(style: style, children: children);
  }
}

final class _CompiledPatternRule {
  final RegexPatternTextStyle<Object?> style;
  final RegExp regExp;

  const _CompiledPatternRule({required this.style, required this.regExp});
}

final class _MatchCandidate {
  final int ruleIndex;
  final _CompiledPatternRule rule;
  final Match match;

  const _MatchCandidate({
    required this.ruleIndex,
    required this.rule,
    required this.match,
  });
}

final class _ResolvedMatch {
  final _CompiledPatternRule rule;
  final String text;
  final int start;
  final int end;

  const _ResolvedMatch({
    required this.rule,
    required this.text,
    required this.start,
    required this.end,
  });

  RegexPatternMatched<Object?> toModel() {
    return RegexPatternMatched<Object?>(
      type: rule.style.type,
      text: text,
      start: start,
      end: end,
      pattern: rule.regExp,
    );
  }
}

final class _StyledSegment {
  final int start;
  final int end;
  final TextStyle? style;

  const _StyledSegment(this.start, this.end, this.style);
}
