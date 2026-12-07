# Regex Pattern Text Field

[![CI](https://github.com/pablostefan/regex_pattern_text_field/actions/workflows/ci.yml/badge.svg)](https://github.com/pablostefan/regex_pattern_text_field/actions/workflows/ci.yml)
[![pub package](https://img.shields.io/pub/v/regex_pattern_text_field.svg)](https://pub.dev/packages/regex_pattern_text_field)
[![pub points](https://img.shields.io/pub/points/regex_pattern_text_field)](https://pub.dev/packages/regex_pattern_text_field)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

> 🇧🇷 [Leia em Português (Brasil)](README.pt-BR.md)

Highlight regex matches in real time while the user types, using a Flutter widget that keeps the standard `TextField` API. Built for `@mentions`, `#hashtags`, URLs, emails, and custom domain tokens.

![RegexPatternTextField preview showing inline highlighted mentions, hashtags, and custom patterns](readme_contents/regex_pattern_text_field_image.png)

## Why RegexPatternTextField

Styling inline tokens inside a Flutter `TextField` normally requires subclassing `TextEditingController.buildTextSpan`, manually splitting overlapping spans, and wiring separate change listeners for domain logic. `RegexPatternTextField` wraps that into a drop-in widget:

- **Typed pattern metadata**: attach a generic `<T>` payload to each `RegexPatternTextStyle<T>` rule so callbacks know *which* rule matched, not just the raw string.
- **Built-in + custom rules**: combine default patterns (`email`, `url`, `hashtag`, `mention`) with your own regex rules in one list.
- **Domain callbacks**: react cleanly via `onMatch`, `onNonMatch`, `onChanged`, and `onSubmitted`.

## Status & Compatibility

Stable release **`v1.1.0`** on [pub.dev](https://pub.dev/packages/regex_pattern_text_field).

- **Dart**: `>=3.8.0 <4.0.0`
- **Flutter**: `>=3.35.0`

## Installation

```yaml
dependencies:
  regex_pattern_text_field: ^1.1.0
```

```bash
flutter pub get
```

## Quick Start

```dart
import 'package:regex_pattern_text_field/regex_pattern_text_field.dart';

final controller = RegexPatternTextEditingController();

RegexPatternTextField(
  regexPatternController: controller,
  maxLines: null,
  defaultRegexPatternStyles: true,
  regexPatternStyles: const [
    RegexPatternTextStyle<String>(
      type: 'custom',
      regexPattern: r'%+([a-zA-Z]+)',
      textStyle: TextStyle(color: Colors.pink),
    ),
  ],
  onMatch: (model) {
    debugPrint('match: ${model.text} | type: ${model.type}');
  },
  onNonMatch: (token) {
    debugPrint('non-match token: $token');
  },
  onChanged: (matches, text) {
    debugPrint('text: ${text.length} chars | matches: ${matches.length}');
  },
);
```

## Main API

| API | Description |
|---|---|
| `RegexPatternTextField` | Text input with inline regex highlighting |
| `RegexPatternTextEditingController` | Controller exposing `regexPatternMatchedList` |
| `RegexPatternTextStyle<T>` | Pattern + `TextStyle` + typed metadata `<T>` |
| `RegexPatternMatched<T>` | Match payload returned to callbacks |

### `RegexPatternTextStyle<T>`

```dart
const RegexPatternTextStyle<String>(
  type: 'ticket',
  regexPattern: r'#[0-9]+',
  textStyle: TextStyle(fontWeight: FontWeight.bold),
  caseSensitive: false,
  multiLine: true,
)
```

### `RegexPatternMatched<T>` fields

- `text`: matched substring
- `start`: start index in text
- `end`: end index in text
- `pattern`: regex used by the matcher
- `type`: typed metadata from your style

## Default Pattern Set

When `defaultRegexPatternStyles` is `true`, the package includes:

- `email`
- `url`
- `hashtag`
- `mention`

You can combine default rules with custom `regexPatternStyles` in the same field.

## Callback Signatures

- `onMatch(RegexPatternMatched<Object?> model)`
- `onNonMatch(String token)`
- `onChanged(List<RegexPatternMatched<Object?>> matches, String text)`
- `onSubmitted(List<RegexPatternMatched<Object?>> matches, String text)`

## Example & Tests

```bash
# Run the example app
cd example
flutter run

# Run package tests
flutter test
```

## Automated Publish

1. In pub.dev package settings, enable **Publishing from GitHub Actions**.
2. Tag and push a release (`vX.Y.Z`) to trigger `.github/workflows/publish.yml`:

```bash
git tag v1.1.1
git push origin v1.1.1
```

## License

MIT. See [LICENSE](LICENSE).
