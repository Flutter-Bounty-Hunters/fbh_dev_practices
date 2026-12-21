---
name: flutter-app-dev
description: Architecture and code organization guidelines for structuring Flutter applications. Use when creating, structuring, or refactoring Flutter apps.
---

# Flutter App Development

## Directory Structure

Structure `lib/` around two top-level directories—`features/` and `infrastructure/`—plus root app bootstrap and entrypoint files.

```text
lib/
  main.dart
  main_gallery.dart
  main_perf.dart
  app.dart
  features/
    home/
    profile/
    deposit_check/
    compose_email/
  infrastructure/
    authentication/
    authorization/
    database/
    network/
    theming/
    ui_toolkit/
```

- **Entrypoint naming:** Name the primary entrypoint `lib/main.dart`, and prefix any additional entrypoint files with `main_` (e.g., `lib/main_gallery.dart`, `lib/main_perf.dart`).
- **No extra top-level directories:** **Do not** introduce additional top-level directories under `lib/` (such as `lib/core/`, `lib/common/`, `lib/shared/`, `lib/utils/`, `lib/models/`, `lib/services/`, `lib/screens/`, or `lib/widgets/`). Every source file outside root app bootstrap belongs in either `lib/features/` or `lib/infrastructure/`.

### `lib/features/**`

`lib/features/` contains **vertical slices organized by user goal**—what a user comes to the app to do or see, such as `home/`, `profile/`, `deposit_check/`, or `compose_email/`.

- **Organize by user goal, not technical layer.** Keep `lib/features/` mostly flat, with one directory per feature. Nest a sub-feature directory inside a parent feature only when the sub-feature is tightly scoped to that parent and has no independent life outside it.
- **Keep feature-specific code inside the feature.** UI, state, and business logic that serve a single feature belong inside that feature's directory rather than being prematurely extracted.
- **Dependencies:**
  - A feature **may** depend on `lib/infrastructure/**`.
  - A feature **may** depend on another feature **only to launch (navigate to) or embed** that other feature's entry point.
  - A feature **must not** reach into another feature's internal implementation, state, or private components.
  - When two or more features need to share domain types, state, business rules, or UI components, promote that shared code to `lib/infrastructure/` instead of importing it across features.

### `lib/infrastructure/**`

`lib/infrastructure/` contains **cross-cutting capabilities and shared foundations** that span multiple features—such as `database/`, `network/`, `authentication/`, `authorization/`, `theming/`, shared UI components (e.g., `ui_toolkit/` or `design_system/`), and shared domain capabilities (e.g., `users/`, `accounts/`).

- **Organize as flat capability directories.** Give each capability its own directory directly under `lib/infrastructure/` rather than adding `high_level/` and `low_level/` wrapper folders.
- **Dependencies:**
  - Infrastructure **must never** depend on `lib/features/**`.
  - Dependencies within `lib/infrastructure/` must form a **directed acyclic graph (DAG)** flowing strictly from higher-level capabilities to lower-level capabilities—never upward, and never in cycles.
    - Good: `infrastructure/authentication/` depends on `infrastructure/network/` and `infrastructure/database/`.
    - Good: `infrastructure/authorization/` depends on `infrastructure/authentication/`.
    - Bad: `infrastructure/network/` depends on `infrastructure/authentication/` while `infrastructure/authentication/` depends on `infrastructure/network/` (dependency cycle).
    - Bad: `infrastructure/authentication/` depends on `features/sign_in/` (infrastructure depending on a feature).

### Dependency Rules Summary

| Source | May depend on | Must not depend on |
| --- | --- | --- |
| Root bootstrap & entrypoints (`lib/main.dart`, `lib/main_*.dart`, `lib/app.dart`) | `lib/features/**`, `lib/infrastructure/**` | — |
| `lib/features/<A>/` | `lib/infrastructure/**`, entry point of `lib/features/<B>/` (only to launch or embed `<B>`) | Internals of `lib/features/<B>/` |
| `lib/infrastructure/<high>/` | Lower-level `lib/infrastructure/<low>/` (acyclic) | `lib/features/**`, higher-level or cyclic `lib/infrastructure/**` |

### Placement Quick Check

When deciding where new code belongs:

1. **App entrypoints or root bootstrap** -> place directly in `lib/` (`main.dart`, `main_*.dart`, `app.dart`).
2. **Code serving a single user goal** -> place in `lib/features/<feature_name>/`.
3. **Code spanning multiple features** (network client, database, auth, theming, reusable UI toolkit components, shared domain types) -> place in `lib/infrastructure/<capability>/`.
4. **Feature A needs something from Feature B:**
   - Launching or embedding Feature B -> depend on Feature B's entry point.
   - Sharing types, state, logic, or UI -> extract the shared piece into `lib/infrastructure/`.

## Static Analysis

Use [`fbh_lint`](https://pub.dev/packages/fbh_lint) for all static analysis and lint configuration. **Do not** substitute `flutter_lints`, `lints`, `very_good_analysis`, or a custom hand-written ruleset.

1. Add `fbh_lint` to `dev_dependencies` in `pubspec.yaml` (e.g., `flutter pub add --dev fbh_lint`):

```yaml
dev_dependencies:
  fbh_lint: ^0.1.0
```

2. Include `fbh_analysis_options.yaml` in the project's `analysis_options.yaml`:

```yaml
include: package:fbh_lint/fbh_analysis_options.yaml
```

This single `include:` inherits the org-wide Dart SDK lint rules, the configured `leancode_lint` rules, and the custom `fbh_lint` analyzer plugin rules (`prefer_guard_clauses` and `sort_statics_and_constructors_first`).

- **Keep `analysis_options.yaml` minimal.** Only add project-specific configuration (such as extra `analyzer: exclude:` entries for project-specific generated files). **Do not** disable or weaken inherited rules unless there is an explicit, justified reason.
- **Analyze one directory at a time.** Run `flutter analyze lib` and `flutter analyze test` separately (rather than a single `flutter analyze` across the repo), because analyzer plugins can silently drop diagnostics when a run spans multiple directories or nested packages.

## Shared Code Practices

@../shared-code-skills/terminology.md

@../shared-code-skills/dart_code_formatting.md

@../shared-code-skills/flutter_code_formatting.md

@../shared-code-skills/dart_and_flutter_tests.md
