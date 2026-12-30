# Regex Pattern Text Field

Pacote Flutter publicado no pub.dev: campo de texto que destaca trechos por expressão regular. Vale para Claude Code, Codex e Antigravity.

## Módulos
- Todo plano ou especificação diz, antes do código, quais módulos muda, que decisão cada módulo novo esconde e que dependência nova cria.
- O plano também diz onde fica a regra de negócio, o que é detalhe externo (tela, rede, banco, arquivos) e por que cada interface nova existe.
- A regra de negócio não importa tela, rede, banco nem arquivos; eles é que dependem dela. Interface ou camada nova só para fronteira externa, segunda implementação real ou teste que precise dela.
- Antes de criar módulo ou funcionalidade, diga em uma linha que decisão ele esconde dos outros. Organize por funcionalidade: o que muda junto fica junto.
- Um módulo usa outro só pela entrada pública, sem ciclo. Entre partes distantes (pacote, serviço, sistema externo), use contrato. Não abstraia o que quase nunca muda.
- Se o projeto tem `modulos.json`, siga-o. Dependência nova entre módulos exige mudar o mapa com o motivo; me mostre antes de terminar.

## Comandos
- Testes: `flutter test`
- Análise: `flutter analyze`
- Nota do pub.dev (a CI exige 150 ou mais): `dart pub global run pana`
