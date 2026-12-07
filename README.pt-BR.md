<div align="center">

# Regex Pattern Text Field

**Destaque inline por regex em tempo real, metadados tipados e callbacks de domínio para `TextField` no Flutter.**

[![CI](https://github.com/pablostefan/regex_pattern_text_field/actions/workflows/ci.yml/badge.svg)](https://github.com/pablostefan/regex_pattern_text_field/actions/workflows/ci.yml)
[![pub package](https://img.shields.io/pub/v/regex_pattern_text_field.svg)](https://pub.dev/packages/regex_pattern_text_field)
[![pub points](https://img.shields.io/pub/points/regex_pattern_text_field)](https://pub.dev/packages/regex_pattern_text_field)
[![Flutter](https://img.shields.io/badge/Flutter-%3E%3D3.44.0-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.12.0-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

[🇺🇸 Read in English](README.md) •
[Recursos](#recursos) •
[Início Rápido](#início-rápido) •
[Padrões Prontos](#padrões-prontos) •
[Receitas](#receitas-práticas) •
[API](#referência-da-api) •
[Migração](#migrando-da-1x-para-20)

![Preview Material 3 do RegexPatternTextField destacando mentions, e-mails, URLs, hashtags, datas e tokens customizados](readme_contents/regex_pattern_text_field_image.png)

</div>

---

## Recursos

Estilizar tokens inline dentro de um `TextField` normalmente exige estender `TextEditingController.buildTextSpan`, tratar sobreposições manualmente, manter o sublinhado de composição IME e duplicar regex nos listeners. O `RegexPatternTextField` resolve tudo isso em um widget pronto para uso:

- **Experiência nativa de `TextField`** — repassa as propriedades padrão do `TextField` (`decoration`, `focusNode`, `inputFormatters`, `selectAllOnFocus`, `enableInlinePrediction`, `hintLocales` e mais), integrado ao pacote standalone [`material_ui`](https://pub.dev/packages/material_ui).
- **Metadados tipados (`<T>`)** — associe enums, strings ou objetos de domínio a cada `RegexPatternTextStyle<T>` para saber exatamente *qual* regra deu match.
- **Flags por regra e spans cacheados** — `caseSensitive`, `multiLine`, `dotAll` e `unicode` funcionam individualmente por regra, com resolução sem sobreposição da esquerda para a direita e suporte a `withComposing` do teclado.
- **Offsets reais e callbacks completos** — `onMatch` entrega `start` e `end` relativos ao texto inteiro, `onNonMatch` informa tokens sem match e `onChanged`/`onSubmitted` retornam a lista consolidada de matches.
- **Controller desacoplado** — o `RegexPatternTextEditingController` importa apenas `package:flutter/widgets.dart` e pode ser usado diretamente em qualquer `TextField` ou `TextFormField`.

---

## Compatibilidade

| Versão do pacote | Import Material | Dart SDK | Flutter SDK |
|---|---|---|---|
| **`^2.0.0`** (recomendada) | `package:material_ui/material_ui.dart` | `^3.12.0` | `>=3.44.0` (validado no `3.50.0`) |
| `^1.1.0` (legado) | `package:flutter/material.dart` | `>=3.8.0 <4.0.0` | `>=3.35.0` |

> **Ainda usa `package:flutter/material.dart`?** Permaneça em `regex_pattern_text_field: ^1.1.0` até migrar o seu projeto para `material_ui`.

---

## Instalação

```bash
flutter pub add material_ui regex_pattern_text_field
```

Ou adicione manualmente ao `pubspec.yaml`:

```yaml
dependencies:
  material_ui: ^1.0.0
  regex_pattern_text_field: ^2.0.0
```

---

## Início Rápido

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
        labelText: 'Mensagem e padrões inline',
        hintText: 'Teste @alice, #flutter, user@mail.com, https://flutter.dev, %priority',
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
        debugPrint('Match "${model.text}" (${model.type}) em ${model.start}..${model.end}');
      },
      onNonMatch: (token) {
        debugPrint('Token comum no cursor: "$token"');
      },
      onChanged: (matches, text) {
        debugPrint('${matches.length} match(es) em ${text.length} caracteres');
      },
    );
  }
}
```

<details>
<summary><strong>Usando o <code>RegexPatternTextEditingController</code> de forma isolada (ex.: com <code>TextFormField</code>)</strong></summary>

```dart
final controller = RegexPatternTextEditingController(
  text: 'Fale com @alice sobre #release',
  defaultRegexPatternStyles: true,
  regexPatternStyles: const [
    RegexPatternTextStyle<String>(
      type: 'ticket',
      regexPattern: r'#[0-9]+',
      textStyle: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold),
    ),
  ],
  onMatch: (match) => debugPrint('Cursor em ${match.text}'),
);
```

</details>

---

## Padrões Prontos

Com `defaultRegexPatternStyles: true` (padrão no `RegexPatternTextField`), quatro padrões de `RegexPatternType` são ativados automaticamente após os seus `regexPatternStyles` customizados:

| Tipo (`RegexPatternType`) | Exemplo | Estilo padrão |
|---|---|---|
| `RegexPatternType.email` | `alice@flutter.dev` | Negrito `Colors.blueGrey` |
| `RegexPatternType.url` | `https://flutter.dev` | Sublinhado `Colors.blue` |
| `RegexPatternType.hashtag` | `#flutter` | Negrito `Colors.blueAccent` |
| `RegexPatternType.mention` | `@alice` | Negrito `Colors.cyan` |

O `RegexPatternHelper` também disponibiliza expressões prontas para outros formatos:

| Constante | Detecta | Exemplo |
|---|---|---|
| `RegexPatternHelper.github` | URLs HTTPS/SSH `.git` de repositórios | `git@github.com:user/repo.git` |
| `RegexPatternHelper.dateTime` | Datas no formato dia-mês-ano | `08 Jan 2026` |
| `RegexPatternHelper.phone` | Telefones internacionais | `+55 11 99999-9999` |
| `RegexPatternHelper.twitter` | Menções prefixadas do Twitter/X | `tw: @flutterdev` |
| `RegexPatternHelper.facebook` | Menções prefixadas do Facebook | `fb: @flutterdev` |
| `RegexPatternHelper.instagram` | Menções prefixadas do Instagram | `insta: @flutterdev` |

---

## Receitas Práticas

### 1. Metadados tipados com `enum`

Combine suas regras com `enum` junto dos padrões embutidos e faça o `switch` no `onMatch`:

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
        debugPrint('Abrir issue ${match.text}');
      case TokenKind.command:
        debugPrint('Sugerir comando ${match.text}');
      case RegexPatternType.mention:
        debugPrint('Exibir seletor de menções para ${match.text}');
      default:
        break;
    }
  },
);
```

### 2. Autocomplete de menções usando offsets completos

Como `onMatch` fornece `start` e `end` relativos ao texto inteiro, substituir o token ativo no cursor leva poucas linhas:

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

---

## Referência da API

### Tipos principais

| Símbolo | Função |
|---|---|
| `RegexPatternTextField` | Widget wrapper de `TextField` com destaque inline, atualização reativa de props e ciclo de vida gerenciado |
| `RegexPatternTextEditingController` | `TextEditingController` com `regexPatternMatchedList`, `regexPatternStyles`, `onMatch` e `onNonMatch` |
| `RegexPatternTextStyle<T>` | Regra imutável que associa `regexPattern`, `textStyle`, payload `<T>` e flags `caseSensitive` / `multiLine` / `dotAll` / `unicode` |
| `RegexPatternMatched<T>` | Payload imutável de match com `text`, `start`, `end`, `pattern` e `type` |
| `RegexPatternHelper` | Coleção estática de padrões regex prontos (`email`, `url`, `hashtag`, `mention`, `github`, `dateTime`, `phone`, redes sociais) |
| `RegexPatternType` | Enum dos quatro padrões padrão (`email`, `url`, `hashtag`, `mention`) |

### Callbacks

| Callback | Assinatura | Quando dispara |
|---|---|---|
| `onMatch` | `void Function(RegexPatternMatched<Object?> model)` | Quando o cursor está sobre um match após atualização de `value` |
| `onNonMatch` | `void Function(String token)` | Quando o token sem espaços no cursor não combina com nenhuma regra |
| `onChanged` | `void Function(List<RegexPatternMatched<Object?>> matches, String text)` | A cada edição do usuário, com todos os matches não sobrepostos |
| `onSubmitted` | `void Function(List<RegexPatternMatched<Object?>> matches, String text)` | Ao submeter a edição, com todos os matches não sobrepostos |

---

## Migrando da 1.x para 2.0

1. **Migre seu app para `material_ui`**:
   ```bash
   flutter pub add material_ui
   dart fix --apply --code=migrate_design_widgets
   ```
2. **Atualize `regex_pattern_text_field`** no `pubspec.yaml` para `^2.0.0` (requer Dart `^3.12.0` / Flutter `>=3.44.0`).
3. **Revise regras com `caseSensitive` ou `multiLine`**: na v2.0 cada `RegexPatternTextStyle` aplica suas próprias flags em vez de forçar `caseSensitive: false, multiLine: true` globalmente.
4. **Confira consumidores de `onMatch`**: `model.start` e `model.end` agora correspondem aos índices reais no texto completo após atualizar `controller.value`.

---

## App de Exemplo e Testes

```bash
# Rodar o app de demonstração
cd example
flutter run

# Rodar a suíte de testes do pacote (37 testes)
flutter test
```

O [app de exemplo](example/lib/main.dart) demonstra a alternância de padrões padrão em tempo real, combinação com regras customizadas (`github`, `dateTime`, `phone`, redes sociais, `%custom`) e listagem ao vivo de `RegexPatternMatched`.

---

## Licença

Licença MIT — veja [LICENSE](LICENSE). Issues e pull requests são bem-vindos em [pablostefan/regex_pattern_text_field](https://github.com/pablostefan/regex_pattern_text_field).
