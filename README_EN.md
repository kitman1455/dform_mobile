# dform_mobile

English | [简体中文](./README.md)

A mobile form component library built on the [dform_core](https://github.com/kitman1455/dform_core) engine — a mobile-first adaptation of the [Formily](https://github.com/alibaba/formily) component system. **Zero third-party UI dependencies**: sheets, icons, calendars, wheels and grids are all drawn with Flutter primitives; the only dependencies are `flutter` and `dform_core`.

[![License: Apache-2.0](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](./LICENSE)

## Features

- 🧩 **Formily-parity components**: 22 field widgets + 10 layout containers + 16 popup scenarios covering the full mobile form pipeline
- 🎨 **Dual-theme tokens**: light / dark share one semantic color palette (zero hardcoded colors inside widgets — re-skin without touching component code); dark mode lifts surfaces and uses borders instead of shadows
- 📐 **Enterprise blue · grouped cells**: grouped cards, label-left / value-right, 52 dp row height — an information density built for long enterprise forms
- 🧷 **Draft-decoupled popups**: multi-select, range and sub-form edits stay as local draft inside the sheet; only tapping Confirm writes back to the binding once — Cancel never dirties data
- 🔌 **Drop-in protocol support**: `DMMapperFactory` takes over every Formily component name (including `Select` multiple, `DatePicker` range variants); unknown types cascade back to the core defaults
- 🧪 **Engine reuse**: value binding, validation, reactions and the path system all come from dform_core — this library only renders the visible layer, keeping protocol behavior identical to the core

## Getting Started

```yaml
dependencies:
  dform_mobile:
    git:
      url: https://github.com/kitman1455/dform_mobile.git
```

```dart
import 'package:dform_core/dform_core.dart';
import 'package:dform_mobile/dform_mobile.dart';

void main() {
  DMFeedback.install(); // Route submit failures to Toast (optional)
  runApp(const MyApp());
}

// One schema + one mapper factory = a complete mobile form
final controller = DFormController();

DMTheme(
  data: DMThemeData.light, // or dark; omit to follow system brightness
  child: DForm(
    jsonSchema: schema,
    controller: controller,
    mapperFactory: const DMMapperFactory(),
  ),
);

final ok = await controller.submit(); // Failures mark fields inline + summary bar
```

## Components

| Category | Widgets |
|---|---|
| Input | `DMTextField` / `DMPasswordField` / `DMTextAreaField` / `DMNumberField` / `DMSwitchField` / `DMPreviewTextField` / `DMEditableField` |
| Selection | `DMSingleSelectField` / `DMMultiSelectField` / `DMRadioGroupField` (flat chips) / `DMCheckboxGroupField` (flat chips) / `DMCascaderField` / `DMTreeSelectField` (tri-state) / `DMTransferField` / `DMListSelectField` |
| Date & time | `DMDateField` / `DMDateRangeField` / `DMTimeField` / `DMTimeRangeField` / `DMMonthYearField` |
| Value & attachment | `DMSliderField` / `DMRateField` (half stars) / `DMUploadField` (injectable picker) / `DMSignatureField` |
| Layout | `DMFormLayout` / `DMFormGrid` (clamped to ≤2 columns on narrow screens) / `DMFormStep` / `DMFormTab` / `DMFormCollapse` (unified card) / `DMFormDetail` |
| Array / sub-form | `DMArrayCardsField` / `DMArrayItemsField` / `DMObjectField` (reuses the core aggregation engine) |
| Popup & feedback | `showDMSheet` / single & multi / cascade / tree / calendar / time-wheel pickers / `showDMActionSheet` / `showDMImagePreview` / `showDMFullscreenEditor` / `DMToast` / `showDMConfirm` / `DMLoading` / `DMErrorSummary` |

## Gallery Example

See [`example/`](./example) for a complete demo of every component and three ways to organize a form:

```bash
cd example && flutter run
```

- **Basic components**: six detail pages — inputs / selection / date & time / values & attachments / popups & feedback / validation
- **Dynamic form**: one schema renders the whole form; submitted `controller.value` is echoed below
- **Custom form**: `DForm(builder:)` hands-on composition of Grid / Collapse / Step / Detail

## Theming

```dart
DMThemeData(
  brightness: Brightness.dark,
  colors: DMColorTokens.dark,          // or your own color tokens
  rowHeight: 52,                       // row height / radii / button height are all adjustable
  strings: DFormStrings(confirm: 'OK'), // replace the whole string table for i18n
)
```

Hard-coded colors are only allowed in `dm_tokens.dart`; widgets consume semantic tokens only — enforceable with a grep in CI.

## Environment & Tests

| Item | Value |
|---|---|
| Flutter | >= 3.35.0 (baseline 3.35.7 / Dart 3.9) |
| Tests | 31 widget cases + 4 gallery cases (`flutter test`) |
| Static analysis | `flutter analyze` clean |
| Dependencies | `flutter` + `dform_core`, nothing else |

## Related Repositories

| Repo | Role |
|---|---|
| [dform_core](https://github.com/kitman1455/dform_core) | Engine core: schema parsing / binding / validation / reactions (Gitee mirror [→](https://gitee.com/kitman/dform_core)) |
| Gitee mirror of this repo | [gitee.com/kitman/dform_mobile](https://gitee.com/kitman/dform_mobile) |

## License

[Apache-2.0](./LICENSE) © 2026 kitman
