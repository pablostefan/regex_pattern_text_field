<div align="center">

![Regex Pattern Text Field — Real-time inline regex highlighting & typed callbacks for Flutter](https://raw.githubusercontent.com/pablostefan/regex_pattern_text_field/master/readme_contents/hero_banner.png)

[![pub package](https://img.shields.io/pub/v/regex_pattern_text_field?style=flat-square&logo=dart&logoColor=white&color=0175C2)](https://pub.dev/packages/regex_pattern_text_field)
[![pub points](https://img.shields.io/pub/points/regex_pattern_text_field?style=flat-square&color=22C55E)](https://pub.dev/packages/regex_pattern_text_field/score)
[![CI](https://img.shields.io/github/actions/workflow/status/pablostefan/regex_pattern_text_field/ci.yml?branch=master&label=CI&logo=github&style=flat-square)](https://github.com/pablostefan/regex_pattern_text_field/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.44.0-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-6366F1?style=flat-square)](https://github.com/pablostefan/regex_pattern_text_field/blob/master/LICENSE)

[🇧🇷 Português (Brasil)](https://github.com/pablostefan/regex_pattern_text_field/blob/master/README.pt-BR.md) •
[Features](#features) •
[Quick Start](#quick-start) •
[Patterns](#built-in-patterns) •
[Recipes](#practical-recipes) •
[API](#api-reference) •
[Migration](#migrating-from-1x-to-20)

![RegexPatternTextField Material 3 preview showing real-time highlighted mentions, emails, URLs, hashtags, dates, and custom tokens](https://raw.githubusercontent.com/pablostefan/regex_pattern_text_field/master/readme_contents/regex_pattern_text_field_image.png)

</div>

## Features

A drop-in `TextField` widget and `TextEditingController` that style regex matches as the user types without boilerplate `TextSpan` splitting:

- 🎨 **Familiar `TextField` API** — forwards standard Material 3 props, backed by Flutter's standalone [`material_ui`](https://pub.dev/packages/material_ui).
- 🏷️ **Typed rule metadata (`<T>`)** — attach enums, strings, or models to each rule so callbacks know *which* rule matched.
- ⚙️ **Per-rule regex flags** — `caseSensitive`, `multiLine`, `dotAll`, and `unicode` are evaluated per rule with cached, non-overlapping spans.
- 🎯 **Accurate cursor & aggregate callbacks** — `onMatch` delivers full-text `start`/`end` offsets; `onChanged` and `onSubmitted` emit all active matches.
- ⚡ **IME & composing safe** — preserves keyboard composing underlines (`withComposing`) across styled and unstyled segments.
- 🧩 **Standalone controller** — `RegexPatternTextEditingController` depends only on `package:flutter/widgets.dart` and works in any `TextField` or `TextFormField`.

## Compatibility

| Package | Material library | Dart SDK | Flutter SDK |
|---|---|---|---|
| **`^2.0.1`** | `package:material_ui/material_ui.dart` | `^3.12.0` | `>=3.44.0` (tested `3.50.0`) |
| `^1.1.0` | `package:flutter/material.dart` | `>=3.8.0 <4.0.0` | `>=3.35.0` |

> **Still using `package:flutter/material.dart`?** Keep `regex_pattern_text_field: ^1.1.0` until your app migrates to `material_ui`.

## Installation

```bash
flutter pub add material_ui regex_pattern_text_field
```

Or add both packages to your `pubspec.yaml`:

```yaml
dependencies:
  material_ui: ^1.0.0
  regex_pattern_text_field: ^2.0.1
```

## Quick Start

```dart
import 'package:material_ui/material_ui.dart';
import 'package:regex_pattern_text_field/regex_pattern_text_field.dart';

class ComposerField extends StatefulWidget {
  const ComposerField({super.key});

  @override
  State<ComposerField> createState() => _ComposerFieldState();
}

class _ComposerFieldState extends State<ComposerField> {
  final _controller = RegexPatternTextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RegexPatternTextField(
      regexPatternController: _controller,
      maxLines: null,
      defaultRegexPatternStyles: true,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        labelText: 'Message & inline patterns',
        hintText: 'Try @alice, #flutter, alice@flutter.dev, https://flutter.dev, %priority',
      ),
      regexPatternStyles: const [
        RegexPatternTextStyle<String>(
          type: 'custom',
          regexPattern: r'%+([a-zA-Z]+)',
          textStyle: TextStyle(
            color: Colors.pink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
      onMatch: (model) {
        debugPrint('Matched "${model.text}" (${model.type}) at ${model.start}..${model.end}');
      },
      onNonMatch: (token) {
        debugPrint('Plain token at cursor: "$token"');
      },
      onChanged: (matches, text) {
        debugPrint('${matches.length} match(es) across ${text.length} chars');
      },
    );
  }
}
```

<details>
<summary><strong>Using <code>RegexPatternTextEditingController</code> standalone (e.g., with <code>TextFormField</code>)</strong></summary>

```dart
final controller = RegexPatternTextEditingController(
  text: 'Ping @alice about #release',
  defaultRegexPatternStyles: true,
  regexPatternStyles: const [
    RegexPatternTextStyle<String>(
      type: 'ticket',
      regexPattern: r'#[0-9]+',
      textStyle: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold),
    ),
  ],
  onMatch: (match) => debugPrint('Cursor on ${match.text}'),
);
```

</details>

## Built-in Patterns

When `defaultRegexPatternStyles` is `true` (default on `RegexPatternTextField`), four patterns from `RegexPatternType` are enabled after your custom rules:

| Type (`RegexPatternType`) | Example | Default style |
|---|---|---|
| `RegexPatternType.email` | `alice@flutter.dev` | Bold `Colors.blueGrey` |
| `RegexPatternType.url` | `https://flutter.dev` | Underlined `Colors.blue` |
| `RegexPatternType.hashtag` | `#flutter` | Bold `Colors.blueAccent` |
| `RegexPatternType.mention` | `@alice` | Bold `Colors.cyan` |

`RegexPatternHelper` also exports ready-to-use regex strings for common formats:

| Constant | Matches | Example |
|---|---|---|
| `RegexPatternHelper.github` | Git HTTPS/SSH `.git` repository URLs | `git@github.com:user/repo.git` |
| `RegexPatternHelper.dateTime` | Day-month-year date strings | `08 Jan 2026` |
| `RegexPatternHelper.phone` | International phone numbers | `+55 11 99999-9999` |
| `RegexPatternHelper.twitter` | Prefixed Twitter/X handles | `tw: @flutterdev` |
| `RegexPatternHelper.facebook` | Prefixed Facebook handles | `fb: @flutterdev` |
| `RegexPatternHelper.instagram` | Prefixed Instagram handles | `insta: @flutterdev` |

## Practical Recipes

### 1. Typed metadata with an `enum`

Combine your own `enum` rules with built-in defaults and switch cleanly in `onMatch`:

```dart
enum TokenKind { ticket, command }

RegexPatternTextField(
  defaultRegexPatternStyles: true,
  regexPatternStyles: const [
    RegexPatternTextStyle<TokenKind>(
      type: TokenKind.ticket,
      regexPattern: r'\b[A-Z]{2,5}-\d+\b',
      textStyle: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.w700),
      caseSensitive: true,
    ),
    RegexPatternTextStyle<TokenKind>(
      type: TokenKind.command,
      regexPattern: r'\/[a-zA-Z_]+',
      textStyle: TextStyle(color: Colors.teal, fontWeight: FontWeight.w600),
    ),
  ],
  onMatch: (match) {
    switch (match.type) {
      case TokenKind.ticket:
        debugPrint('Open issue ${match.text}');
      case TokenKind.command:
        debugPrint('Suggest slash command ${match.text}');
      case RegexPatternType.mention:
        debugPrint('Show mention picker for ${match.text}');
      default:
        break;
    }
  },
);
```

### 2. Mention autocomplete using full-text offsets

Because `onMatch` provides `start` and `end` relative to the entire string, replacing the active token at the cursor takes just a few lines:

```dart
void applyMentionSuggestion(
  RegexPatternTextEditingController controller,
  RegexPatternMatched<Object?> match,
  String selectedUsername,
) {
  final replacement = '@$selectedUsername ';
  final updatedText = controller.text.replaceRange(
    match.start,
    match.end,
    replacement,
  );
  final nextOffset = match.start + replacement.length;

  controller.value = controller.value.copyWith(
    text: updatedText,
    selection: TextSelection.collapsed(offset: nextOffset),
    composing: TextRange.empty,
  );
}
```

## API Reference

### Core types

| Symbol | Role |
|---|---|
| `RegexPatternTextField` | Drop-in `TextField` widget with inline highlighting and lifecycle handling |
| `RegexPatternTextEditingController` | `TextEditingController` exposing `regexPatternMatchedList`, `regexPatternStyles`, `onMatch`, and `onNonMatch` |
| `RegexPatternTextStyle<T>` | Immutable rule pairing `regexPattern`, `textStyle`, typed `<T>` payload, and regex flags |
| `RegexPatternMatched<T>` | Immutable match payload containing `text`, `start`, `end`, `pattern`, and `type` |
| `RegexPatternHelper` | Static collection of ready-to-use regex strings (`email`, `url`, `hashtag`, `mention`, `github`, `dateTime`, `phone`, social) |
| `RegexPatternType` | Enum of the four built-in default rules (`email`, `url`, `hashtag`, `mention`) |

### Callbacks

| Callback | Signature | When it fires |
|---|---|---|
| `onMatch` | `void Function(RegexPatternMatched<Object?> model)` | When the cursor sits within a matched pattern after `value` updates |
| `onNonMatch` | `void Function(String token)` | When the non-whitespace token at the cursor matches no rule |
| `onChanged` | `void Function(List<RegexPatternMatched<Object?>> matches, String text)` | On every user edit, with all active non-overlapping matches |
| `onSubmitted` | `void Function(List<RegexPatternMatched<Object?>> matches, String text)` | When editing is submitted, with all active non-overlapping matches |

## Migrating from 1.x to 2.0

1. **Migrate to `material_ui`** in your app:
   ```bash
   flutter pub add material_ui
   dart fix --apply --code=migrate_design_widgets
   ```
2. **Update `regex_pattern_text_field`** in `pubspec.yaml` to `^2.0.1` (requires Dart `^3.12.0` / Flutter `>=3.44.0`).
3. **Check `caseSensitive` / `multiLine` rules**: v2.x evaluates each `RegexPatternTextStyle` using its own flags instead of merging all rules into a single `caseSensitive: false, multiLine: true` pattern.
4. **Update `onMatch` offset consumers**: `model.start` and `model.end` now reflect full-text indices after `controller.value` is updated (no longer token-relative `0..len`).

## Example & Tests

```bash
# Run the interactive demo app
cd example
flutter run

# Run the package test suite (37 tests)
flutter test
```

The [example app](https://github.com/pablostefan/regex_pattern_text_field/blob/master/example/lib/main.dart) demonstrates toggling built-in patterns at runtime, combining custom rules (`github`, `dateTime`, `phone`, social handles, `%custom`), and inspecting live `RegexPatternMatched` ranges.

<details>
<summary><strong>Automated Publish (Maintainers)</strong></summary>

1. In pub.dev package settings, enable **Publishing from GitHub Actions**.
2. Tag and push a release (`vX.Y.Z`) to trigger [`.github/workflows/publish.yml`](https://github.com/pablostefan/regex_pattern_text_field/blob/master/.github/workflows/publish.yml):

```bash
git tag v2.0.1
git push origin v2.0.1
```

</details>

## License

MIT License — see [LICENSE](https://github.com/pablostefan/regex_pattern_text_field/blob/master/LICENSE). Issues and pull requests are welcome at [pablostefan/regex_pattern_text_field](https://github.com/pablostefan/regex_pattern_text_field).
