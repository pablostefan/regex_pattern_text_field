# Regex Pattern Text Field

> 🇺🇸 [Read in English](README.md)

Destaque regex em tempo real enquanto o usuário digita, usando um widget Flutter com a mesma experiência de um `TextField` nativo. Ideal para `@mentions`, `#hashtags`, URLs, e-mails e tokens customizados.

![Preview do RegexPatternTextField destacando mentions, hashtags e padrões customizados](readme_contents/regex_pattern_text_field_image.png)

## Por que usar

Destacar padrões inline em um `TextField` normalmente exige estender `TextEditingController.buildTextSpan`, tratar índices manualmente e duplicar lógica nos listeners. O `RegexPatternTextField` resolve isso em um único widget:

- **Metadados tipados**: associe um tipo `<T>` em `RegexPatternTextStyle<T>` para saber qual regra deu match.
- **Padrões prontos + customizados**: combine `email`, `url`, `hashtag` e `mention` com suas próprias expressões regulares.
- **Callbacks de domínio**: reaja com `onMatch`, `onNonMatch`, `onChanged` e `onSubmitted`.

## Compatibilidade

Versão estável **`v1.1.0`** no [pub.dev](https://pub.dev/packages/regex_pattern_text_field).

- **Dart**: `>=3.8.0 <4.0.0`
- **Flutter**: `>=3.35.0`

## Instalação

```yaml
dependencies:
  regex_pattern_text_field: ^1.1.0
```

```bash
flutter pub get
```

## Início rápido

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
    debugPrint('token sem match: $token');
  },
  onChanged: (matches, text) {
    debugPrint('texto: ${text.length} chars | matches: ${matches.length}');
  },
);
```

## API principal

| API | Descrição |
|---|---|
| `RegexPatternTextField` | Campo de texto com destaque inline por regex |
| `RegexPatternTextEditingController` | Controller com `regexPatternMatchedList` |
| `RegexPatternTextStyle<T>` | Padrão + estilo + metadado tipado `<T>` |
| `RegexPatternMatched<T>` | Payload de match nos callbacks |

### Campos de `RegexPatternMatched<T>`

- `text`: texto encontrado
- `start`: índice inicial
- `end`: índice final
- `pattern`: regex usada no matcher
- `type`: metadado tipado definido no estilo

## Padrões padrão e callbacks

Com `defaultRegexPatternStyles: true`, a lib inclui `email`, `url`, `hashtag` e `mention`.

Assinaturas disponíveis:
- `onMatch(RegexPatternMatched<Object?> model)`
- `onNonMatch(String token)`
- `onChanged(List<RegexPatternMatched<Object?>> matches, String text)`
- `onSubmitted(List<RegexPatternMatched<Object?>> matches, String text)`

## App de exemplo e testes

```bash
cd example
flutter run

# Testes unitários e de widget
flutter test
```

## Licença

MIT. Veja [LICENSE](LICENSE).
