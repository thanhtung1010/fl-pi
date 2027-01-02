# GEMINI.md — Project Rules (`fl-pi`)

## 1. Workspace & Read-Only Reference Boundary (`ng-pi`)

- **`fl-pi` is the ONLY writable repository in this workspace.**
  - All file creations, edits, deletions, terminal commands (`dart`, `flutter`), and `git` operations must run **exclusively** inside `fl-pi`.
- **`../ng-pi` (`ng-pi`) is attached strictly as a read-only UI/UX, token, and behavior reference.**
  - NEVER edit, create, or delete files inside `../ng-pi`.
  - NEVER run shell commands or `git` commands inside `../ng-pi`.
  - Ignore Angular-specific rules in `../ng-pi/GEMINI.md` (Angular signals, standalone components, HTML templates, CSS rules, etc. do not apply to `fl-pi`).
- **Parity-First Workflow:**
  - Before implementing tokens, presets, density rules, or widgets in `fl-pi`, inspect the corresponding implementation in `../ng-pi/projects/*` so visual tokens, interactive states, keyboard behavior, accessibility, and edge-case guards match `@ng-pi` parity.

## 2. Dart Pub Workspace Monorepo

- Root `pubspec.yaml` declares the Dart Pub Workspace (`workspace:`) covering all packages under `packages/*` and apps under `apps/*`.
- Planned package architecture mirroring `@ng-pi`:
  - `packages/fl_pi` (umbrella re-export package)
  - `packages/fl_pi_base` (theme engine, tokens, core primitives — zero internal package deps)
  - `packages/fl_pi_navigation` (depends on `fl_pi_base`)
  - `packages/fl_pi_data_entry` (depends on `fl_pi_base`)
  - `packages/fl_pi_data_display` (depends on `fl_pi_base`, `fl_pi_data_entry`)
  - `packages/fl_pi_feedback` (depends on `fl_pi_base`)
  - `packages/fl_pi_geo` (depends on `fl_pi_base`, `fl_pi_data_entry`)
  - Standalone `packages/fl_pi_*` packages as needed
  - `apps/docs` (interactive showcase and documentation app)
- Every package under `packages/*` and `apps/*` MUST specify:
  - `resolution: workspace`
  - SDK constraints: `sdk: ^3.14.0` and `flutter: ^3.50.0` (for Flutter packages/apps)

## 3. File Organization & Naming

- Use `snake_case.dart` for all Dart files, prefixed with `pi_` (e.g., `pi_button.dart`, `pi_theme.dart`, `pi_theme_constants.dart`, `pi_card.dart`).
- Prefix all public widgets, theme models, enums, and extensions with `Pi` (e.g., `PiButton`, `PiBadge`, `PiCard`, `PiDivider`, `PiText`, `PiTheme`, `PiPreset`, `PiDensity`).
- **Strict Constants vs. Utilities Separation:**
  - Define static constants, regex patterns, default values, and token maps in `*_constants.dart` **ONLY**.
  - NEVER place top-level static constants, regexes, or lookup maps inside `*_utils.dart`.
  - Pure helper functions belong in `*_utils.dart`; only create a `*_utils.dart` file when there are actual helpers to extract.
- **Clean Barrel Exports:**
  - Every package's entry barrel (`lib/fl_pi_base.dart`, etc.) cleanly exports public widgets, theme models, utilities, and constants without leaking private implementation details.

## 4. Design System Discipline

- **Widget Layer Independence:**
  - Build all UI primitives directly on `package:flutter/widgets.dart` (avoiding Material/Cupertino widget dependencies in `build()` trees) so `PiPreset.modern` and `PiPreset.pixel` render identically across iOS, Android, macOS, Windows, Linux, and Web.
  - `PiTheme` extends `ThemeExtension<PiTheme>` for optional Material `ThemeData` interoperability while providing `PiThemeScope` (`InheritedWidget`) so apps can run purely on `WidgetsApp`.
- **4px Grid & Semantic Tokens:**
  - Enforce the strict **4px spacing scale** (`4, 8, 12, 16, 24, 32`, scaled by density: `compact` 3.5px, `default` 4.0px, `comfortable` 4.5px).
  - Read all colors, border radii, border widths, shadows, typography, and density metrics via `context.piTheme`.
  - NEVER hardcode raw hex colors (e.g., `Color(0xFF...)`) inside widget `build()` methods—always resolve through `context.piTheme`.
- **Presets & Themes:**
  - Support both `PiPreset.modern` and `PiPreset.pixel` across `Brightness.light` and `Brightness.dark`, plus `PiDensity.compact`, `PiDensity.standard` (`default`), and `PiDensity.comfortable`.

## 5. Performance, Typing & Disposal Safety

- Prefer `const` constructors, `const` widgets, and `const` collections wherever possible.
- Avoid `dynamic`; keep `strict-casts`, `strict-inference`, and `strict-raw-types` enabled in `analysis_options.yaml`.
- Dispose **every** `AnimationController`, `FocusNode`, `TextEditingController`, `ScrollController`, `Timer`, and `StreamSubscription` inside `State.dispose()`.
- Guard focus/hover/press interactions cleanly and support keyboard activation (`Enter` / `Space`) with visible focus rings on interactive primitives.

## 6. Git & File Policy

- **NEVER** run `git push` unless explicitly instructed by the user.
- **NEVER** read or modify `.pen` files.
- Keep commits scoped to `fl-pi` with Conventional Commit messages (e.g., `feat(base): ...`, `fix(docs): ...`).

## 7. Release & CI Commit Rules

1. **Separate Feature/Docs Commits from Release Bumps:** Commit feature, bugfix, or docs changes first (`feat(...)`, `fix(...)`, `docs(...)`) so `Deploy Docs to Cloudflare` builds and deploys the updated site. Never bundle functional code or docs changes inside a `chore(release):` commit.
2. **Prefix Version Bumps with `chore(release):`:** Every `pubspec.yaml` / `CHANGELOG.md` / version-string bump commit **must** use the `chore(release): ...` prefix (e.g., `chore(release): bump <pkg> to <version>`) so `deploy-cloudflare.yml` skips redundant Cloudflare builds during `pub.dev` releases.
3. **Manual Push Policy:** Agents must commit locally only and never run `git push origin master`.
