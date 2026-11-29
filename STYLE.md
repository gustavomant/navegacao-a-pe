# Guia de estilo do app (Flutter)

O `analysis_options.yaml` checa as regras de formatação e tipagem. Este guia
reúne as regras que o analyzer não cobre. Antes de abrir PR ou mandar o
código, rode:

```bash
dart format lib
flutter analyze
```

## Pastas: por feature

```text
lib/
  main.dart, app.dart
  core/        tokens.dart, theme.dart, router.dart
  l10n/        app_pt.arb, app_en.arb  (generated/ é gerado; não editar)
  shared/      widgets e helpers usados por mais de uma feature
  features/<feature>/
    <feature>_screen.dart
    <feature>_providers.dart
    <nome>_model.dart
    widgets/
```

Algo usado por uma feature só fica dentro dela. Quando duas features passam a
usar, vai para `shared/`.

## Imports

Use sempre `package:` (sem import relativo). O lint `directives_ordering` organiza os grupos `dart:` > `package:` e, dentro de `package:`, exige ordem alfabética. Por isso `package:caminhar/...` vem antes de `package:flutter...`. Rode `dart fix --apply` para ordenar.

## Material

A partir do Flutter 3.47, o Material saiu do SDK e virou o pacote
`material_ui`. Importe `package:material_ui/material_ui.dart`; o
`package:flutter/material.dart` está deprecado.

## Estado: Riverpod

- Use `flutter_riverpod` 3 com `Notifier`/`NotifierProvider`. Os providers
  ficam em `<feature>_providers.dart`.
- Nada de estado global fora de providers: sem singletons mutáveis nem
  `ValueNotifier` global.
- No `build`, use `ref.watch`; em callbacks, `ref.read`.
- `StatefulWidget` puro só para estado efêmero de UI, como
  `AnimationController` e foco.

## Extração de widgets

- Quando o `build()` crescer, extraia partes em **classes widget privadas**
  (`_Header`, `_CriteriaChips`) no mesmo arquivo.
- Não use métodos `Widget _buildX()`.
- Widget reutilizado dentro da feature vai para `widgets/`; entre features,
  para `shared/widgets/`.

## Tokens de design

- Espaçamento, raio, duração, curva e spring ficam em `core/tokens.dart`
  (`Space`, `Radii`, `Motion`).
- Cor vem de `Theme.of(context).colorScheme` ou da extensão `MapsColors`
  (`core/theme.dart`). Fora de `core/`, não use `Color(0x...)` nem números
  mágicos.
- Tipografia vem de `Theme.of(context).textTheme`.

## Modelos

Escreva classes `@immutable` à mão: construtor `const`, campos `final` e
`copyWith` só quando precisar. Sem freezed nem codegen.

## Idioma

- Código e comentários em inglês.
- Texto de UI só via `AppLocalizations.of(context)` (`context.l10n`). Ao criar
  uma chave, adicione-a em `app_pt.arb` e `app_en.arb`.

## Ordem dos membros

1. construtores
2. campos
3. getters
4. ciclo de vida (`initState`, `didUpdateWidget`, `dispose`)
5. `build`
6. helpers privados

## Ordem dos argumentos

`key` primeiro, depois a configuração e `child`/`children` por último:

```dart
AnimatedContainer(
  key: ValueKey(route.id),
  duration: Motion.fast,
  curve: Motion.emphasized,
  padding: const EdgeInsets.all(Space.md),
  child: RouteSummary(route: route),
)
```
