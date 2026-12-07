# AGENTS.md for PeekPub

PeekPub is a single-package Flutter app (`trelza_peekpub`) for browsing and searching pub.dev packages. It has Android, iOS, Linux, macOS, Windows, and web runners. Use `pubspec.yaml` for the SDK constraints, dependencies, and asset declarations. Read `README.md` for platform prerequisites and `analysis_options.yaml` for lints.

## Working in this repository

- Inspect the relevant code and tests before editing. Keep diffs scoped and preserve existing behavior unless the task changes it. Follow any applicable nested `AGENTS.md`.
- Use [plan-first](.agents/skills/plan-first/SKILL.md) when the user asks for a plan before implementation. Use [code-review](.agents/skills/code-review/SKILL.md) for a requested diff, branch, PR, or repository review.
- For implementation summaries, describe the changes, exact verification that ran, and material gaps or assumptions.

## Project structure

| Path | Responsibility |
| --- | --- |
| `lib/main.dart`, `lib/app/` | App bootstrap, routing, theme and locale selection, and provider setup |
| `lib/core/themes/` | Light and dark themes |
| `lib/features/home/` | Package browsing, debounced search, pagination, and list API |
| `lib/features/package_page/` | Package detail data, metadata, supported platforms, and external links |
| `lib/features/settings/` | Language selection, about screen, and app sharing |
| `lib/shared/` | Reusable widgets, extensions, shared styles, and responsive page layouts |
| `lib/l10n/`, `l10n.yaml` | ARB catalogs and localization generation |
| `assets/`, `test/` | App art and icons, and Flutter tests |

Keep feature-specific code with its feature. Put reusable UI in `lib/shared/`. Keep `lib/core/` independent of features and avoid feature dependencies in `lib/shared/`. Follow existing `package:trelza_peekpub/…` imports and use `package:material_ui/material_ui.dart` for Material widgets.

## Behavior to preserve

- **Browse and search.** Keep debounce, pagination state, and the active query coordinated. When changing async handling, check rapid query changes, query clearing, retries, and leaving the screen with a request in flight. Keep list and detail parsing in the existing services and models, and handle loading, empty, and error states.
- **Navigation and layout.** Use the named routes in `lib/app/app_router.dart`. Keep browse and search state on return from details. Reuse `context.colorScheme`, `context.textTheme`, and the shared layout and style files. Check wrapping and text scaling for long package metadata and translations on narrow screens. Dispose timers and controllers and guard widget state or context use after asynchronous gaps.
- **Localization.** Maintain the English, Spanish, Hindi, and Malayalam ARB catalogs together. Regenerate via `flutter gen-l10n` when changing translations. Keep generated `app_localizations*.dart` out of hand edits. Preserve the `language_code` preference for existing installations and use the generated locale and delegate lists.
- **Network and links.** Build pub.dev requests with encoded URI path or query components as appropriate. Before launching URLs sourced from package metadata, require an `http` or `https` scheme and a non-empty host. Handle failed fetch, open, and share actions where they affect the user. Keep credentials and sensitive payloads out of code and logs.
- **Platform compatibility.** Keep shared Dart paths web-compatible and isolate native-only APIs with conditional imports when needed. When changing plugins or SDK constraints, check the lockfile, generated registrants, and affected runner settings together. Preserve platform application identifiers and existing preference storage unless the task requires a migration.

## App logging

- Log major operations and their outcomes, including app startup, data loading, pagination, settings changes, and recoverable and unexpected failures. Record an event name, timestamp, severity, and safe diagnostic fields such as an HTTP status or error category.
- Keep personal details and secrets out of every log destination. Use an allowlist of safe fields. Exclude raw search input, credentials, tokens, request and response bodies, full URLs with query parameters, and unsanitized exception messages.
- Route application diagnostics through `AppLogger`. The debug console and bounded in-memory fallback use the same formatted entries as persistent storage.
- For HTTP diagnostics, use fixed endpoint templates, status codes, elapsed time, and process-local request numbers. For navigation, log the named screens. Keep URL parameters, authentication fields, and server trace IDs out of log lines.
- Store log files in an app-private logs directory. Rotate files daily and keep only the five newest daily log files, including the current file. Remove older log files during startup or rotation.
- Provide an **Export logs** action in Settings so users can save a copy to a folder they choose and share it. On Android, use the system Storage Access Framework picker to save the export through the returned URI. Export only after the user selects a destination. Avoid broad storage permissions, including `MANAGE_EXTERNAL_STORAGE`. [Android Storage Access Framework](https://developer.android.com/training/data-storage/shared/documents-files) and [Google Play All files access policy](https://support.google.com/googleplay/android-developer/answer/10467955).

## Verification

- Set up dependencies with `flutter pub get` and follow the SDK constraint in `pubspec.yaml`.
- Format edited hand-written Dart files with `dart format`. For a read-only check, use `dart format --output=none --set-exit-if-changed` with the relevant files.
- Run `flutter analyze` and the affected tests for Dart behavior changes. Use `flutter test` for cross-cutting changes and `flutter test test/language_page_test.dart` for a focused localization check. Keep networked tests deterministic with fixtures or mocked clients.
- Run Flutter analysis, tests, and builds sequentially in the same worktree because they share generated state. Verify platform changes with the corresponding build when the host and toolchain support it. Record checks that could not run and why.

## Plan and review files

- Plans use `docs/agentic_plans/YYYY-MM-DD_<short-subject>_plan.md`.
- Reviews use `docs/agentic_reviews/YYYY-MM-DD_<short-subject>_review.md`.
- Use the local creation date and a lowercase kebab-case subject. For separate runs with the same name, insert `_02`, `_03`, and so on before the type suffix. Keep the original name and date when updating an existing artifact. Use the user's requested path when provided.
