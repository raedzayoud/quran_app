# AGENTS.md — Quran Flutter Application

## Authorized Exceptions (2026-12-26)

- `quran_mushaf` (`^0.2.1`) is authorized for offline Mushaf rendering. Earlier authorization for `quran_library` is revoked; the app must not depend on GetX or `quran_library`.
- `quran_with_tafsir` (`1.0.1`) is authorized for offline Arabic Tafsir Al-Muyassar lookup only. Its Quran text and other datasets must not replace `quran_mushaf` or the local content database.
- External Quran APIs (including UmmahAPI) and runtime network access remain prohibited.
- Audio, translations, cloud sync, and authentication remain out of scope.

## 1. Project Overview

You are working on a production-quality Quran mobile application built with:

- **Flutter** — Mobile application framework.
- **Dart** — Programming language.
- **SQLite** — Local database.
- **Drift** — Type-safe SQLite database layer.
- **SharedPreferences** — Lightweight application preferences.

### Core Requirements

The application must be:

- 100% offline after installation.
- Fast and responsive, including on low-end devices.
- Scalable and maintainable.
- Reliable and respectful of Quranic text integrity.
- Designed using clean architecture.
- Free from unnecessary dependencies.
- Suitable for production and Google Play deployment.

The application is a Mushaf reader with 604 pages (depending on the selected Mushaf edition).

There is:

- No backend.
- No cloud synchronization.
- No authentication.
- No audio playback.
- No Firebase.
- No internet dependency.

**Your primary responsibility is to preserve these requirements throughout development.**

---

## 2. STRICT RULES — NEVER VIOLATE

### State Management

DO NOT install or use external state management packages.

Forbidden:

- Riverpod
- Provider
- Bloc / Cubit
- GetX
- MobX
- Redux

Use Flutter's built-in capabilities:

- `StatefulWidget`
- `setState`
- `FutureBuilder`
- `StreamBuilder`
- `ValueNotifier` when appropriate
- `InheritedWidget` only when genuinely necessary

Do not introduce a state management architecture without explicit permission.

### Database

- SQLite is the only persistent database.
- Drift is the database access layer.
- Never use Firebase, Supabase, Hive, Isar, ObjectBox, or another database.
- Never execute SQL directly inside UI widgets.
- All database access must go through DAOs and repositories.
- Use transactions for operations that modify multiple related records.
- Add indexes for frequently queried columns.
- Use migrations when changing the database schema.
- Never delete existing user data during a migration.
- Never recreate the database on every application launch.

### Offline-First

- All Quran content must be available locally.
- Do not add HTTP clients or remote API dependencies.
- Do not fetch Quran verses from external APIs.
- Do not introduce internet requirements for core features.
- Do not add unnecessary Android or iOS internet permissions.
- Verify offline functionality on a real device or emulator.

### Quranic Text Integrity

This is a critical requirement.

- Never invent, rewrite, paraphrase, or modify Quranic verses.
- Never generate Quranic text using an AI model.
- Never automatically modify Uthmani Arabic text.
- Never remove diacritics from canonical Quranic text.
- Never change verse ordering or references.
- Never assume that page boundaries are identical across Mushaf editions.
- Preserve the original source and edition metadata.
- Verify imported data against the selected trusted Quran dataset.
- Arabic normalization is allowed only in a separate search representation.
- Never use normalized search text for Mushaf display.

If the Quran dataset or its correctness is uncertain, stop and report the uncertainty instead of inventing data.

---

## 3. Approved Dependencies

Only use the following dependencies unless explicitly authorized.

### Production

| Package              | Purpose                       |
| -------------------- | ----------------------------- |
| `drift`              | Type-safe SQLite database     |
| `drift_flutter`      | Flutter database integration  |
| `path_provider`      | Access application storage    |
| `shared_preferences` | Small application preferences |
| `quran_with_tafsir`  | Offline Arabic tafsir lookup  |
| `go_router`          | Navigation, if needed         |
| `flutter_svg`        | SVG assets, if needed         |

### Development

| Package         | Purpose                  |
| --------------- | ------------------------ |
| `drift_dev`     | Drift code generation    |
| `build_runner`  | Code generation          |
| `flutter_lints` | Dart and Flutter linting |

### Dependency Rules

- Do not add a package without a clear technical reason.
- Prefer Flutter and Dart standard libraries.
- Check whether an existing dependency already solves the problem.
- Avoid duplicate packages with overlapping functionality.
- Explain the purpose of any proposed new dependency before adding it.
- Do not upgrade or downgrade dependencies without checking compatibility.
- Never add a forbidden state management package.

---

## 4. Architecture

Use **Feature-First Clean Architecture**.

Recommended structure:

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── router/
│   └── theme/
│
├── core/
│   ├── database/
│   │   ├── app_database.dart
│   │   ├── tables/
│   │   ├── daos/
│   │   └── migrations/
│   ├── constants/
│   ├── errors/
│   ├── utils/
│   └── services/
│
├── features/
│   ├── quran/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   ├── models/
│   │   │   ├── repositories/
│   │   │   └── daos/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   └── presentation/
│   │       ├── screens/
│   │       ├── widgets/
│   │       └── controllers/
│   │
│   ├── bookmarks/
│   ├── reading_progress/
│   ├── search/
│   ├── notes/
│   └── settings/
│
└── shared/
    ├── widgets/
    └── extensions/
```

### Architecture Rules

- Presentation must not communicate directly with SQLite.
- Domain must not depend on Flutter UI or Drift.
- Data implements domain repository interfaces.
- DAOs are responsible for database queries.
- Repositories coordinate data access and map database models to domain entities.
- Use constructor injection for dependencies.
- Avoid unnecessary abstractions.
- Keep each feature independent where practical.
- Do not put the entire application inside one file.
- Do not create giant widgets or giant service classes.

---

## 5. Database Design

Separate immutable Quran content from user-generated data logically.

### Quran Content

Potential tables:

- `surahs`
- `ayahs`
- `pages`
- `juz`
- `hizbs`
- `mushaf_pages`
- `mushaf_lines`
- `mushaf_line_items`

### User Data

Potential tables:

- `bookmarks`
- `reading_progress`
- `notes`
- `reading_history`
- `app_settings`

### Database Rules

- Use stable primary keys.
- Add foreign keys where appropriate.
- Add indexes for frequent lookups.
- Avoid unnecessary joins in frequently executed reader queries.
- Load only the required page and its associated data.
- Use database transactions for related writes.
- Keep user data safe during schema migrations.
- Validate database integrity after importing Quran content.
- Do not load all 604 pages into memory at once.

A separate user database may be considered when it improves backup and recovery safety. Do not introduce this complexity without a concrete benefit.

---

## 6. Mushaf Reader Performance

The reader is the most important feature.

### Rendering

- Use `PageView.builder` for page navigation.
- Use lazy loading.
- Render only the current page and nearby pages.
- Cache adjacent pages when useful.
- Avoid rebuilding the complete reader when changing a bookmark.
- Use `const` widgets whenever possible.
- Use localized state updates.
- Avoid unnecessary widget nesting.
- Avoid expensive operations inside `build()`.

### Quran Page Layout

Do not simulate authentic Mushaf pages using ordinary text widgets if exact page layout is required.

Use one of these approaches:

1. Verified Uthmani text with accurate page and line metadata.
2. Officially sourced page images with verified licensing.

The chosen approach must preserve the selected Mushaf edition's page layout and verse positions.

### Database Performance

- Query only the required page.
- Avoid loading the complete Quran into memory.
- Use appropriate indexes.
- Avoid repeated identical database queries.
- Use background database execution where appropriate.
- Debounce frequent reading-progress writes.
- Use isolates for genuinely CPU-intensive operations.
- Do not introduce unnecessary caching.

---

## 7. Dart and Flutter Coding Standards

- Follow official Dart and Flutter conventions.
- Use null safety correctly.
- Prefer immutable models.
- Use meaningful variable and method names.
- Avoid `dynamic` unless necessary.
- Avoid `!` unless nullability has been established.
- Handle errors explicitly.
- Do not silently swallow exceptions.
- Avoid duplicated code.
- Keep methods focused and readable.
- Document complex business logic.
- Do not add comments that merely repeat the code.
- Avoid premature optimization.

Run:

```bash
dart format .
flutter analyze
flutter test
```

Fix all errors introduced by your changes.

---

## 8. UI and UX Rules

- Build a clean, readable Quran reading experience.
- Prioritize Arabic typography and readability.
- Support right-to-left layout correctly.
- Use consistent spacing, typography, and colors.
- Support different screen sizes.
- Avoid unnecessary animations.
- Avoid excessive widget rebuilding.
- Respect accessibility and text scaling.
- Keep the reader interface simple and distraction-free.

Never sacrifice Quran text readability for decorative UI.

---

## 9. Testing Requirements

Before considering a feature complete:

- Test its normal behavior.
- Test empty states.
- Test error states.
- Test database persistence.
- Test offline operation.
- Test navigation and lifecycle behavior.
- Test different screen sizes where relevant.

For Quran content, validate:

- All 114 Surahs exist.
- The selected dataset has the expected number of Ayahs.
- Surah and Ayah references are correct.
- No duplicate or missing records exist.
- Page boundaries match the selected Mushaf edition.
- Quran text matches the original verified source.

Never claim that tests passed without actually running them.

---

## 10. AI Agent Workflow

Follow this workflow for every task.

### Step 1 — Understand

Before changing anything:

- Inspect the existing project structure.
- Read `pubspec.yaml`.
- Read relevant existing files.
- Understand the existing architecture.
- Identify dependencies and existing implementations.
- Identify potential regressions.

Do not assume the project is empty.

### Step 2 — Plan

Before implementing:

- Explain what needs to change.
- Identify affected files.
- Identify potential risks.
- Prefer the smallest solution that meets the requirement.

For large changes, divide the work into small steps.

### Step 3 — Implement

- Respect all rules in this document.
- Reuse existing code where appropriate.
- Do not rewrite unrelated features.
- Do not change public interfaces without a reason.
- Do not remove existing functionality.
- Do not introduce unnecessary packages.
- Do not generate fake Quran data.

### Step 4 — Verify

After implementation:

1. Run `dart format .`.
2. Run `flutter analyze`.
3. Run relevant tests.
4. Check database migrations if applicable.
5. Check offline behavior if applicable.
6. Report any remaining issues.

### Step 5 — Report

At the end of every task, summarize:

- What was implemented.
- Which files were modified.
- Which dependencies were added or changed.
- Which tests and checks were executed.
- Any known limitations or unresolved issues.

---

## 11. Forbidden Agent Behavior

The agent MUST NOT:

- Install a state management package.
- Replace SQLite with another database.
- Introduce Firebase or a backend.
- Add online Quran API calls.
- Invent Quranic text or metadata.
- Modify canonical Quranic text.
- Rewrite the architecture without permission.
- Delete existing project files without justification.
- Remove existing features to simplify implementation.
- Perform unrelated refactoring.
- Add dependencies for trivial functionality.
- Store large datasets in SharedPreferences.
- Execute SQL inside widgets.
- Load the complete Quran into memory unnecessarily.
- Claim successful testing without executing tests.
- Ignore errors or hide warnings.
- Make destructive database changes without migrations and safeguards.

If a requirement conflicts with these rules, stop and explain the conflict. Ask for authorization before violating a rule.

---

## 12. Priority Order

When making technical decisions, follow this priority:

1. Quranic text correctness and integrity.
2. User data safety.
3. Offline functionality.
4. Application stability.
5. Performance and memory efficiency.
6. Maintainable architecture.
7. UI/UX quality.
8. Development convenience.

A faster implementation is never acceptable if it compromises Quranic text integrity or user data safety.

**Final instruction: Preserve the existing project rules. Do not introduce new architectural decisions, dependencies, or external services without explicit authorization.**
