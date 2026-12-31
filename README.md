# تَدَبُّر — Offline Quran App

A production-oriented, Arabic-first Flutter app for reading the 604-page Madani Mushaf completely offline. It bundles the Mushaf, searchable Quran index, tafsir, athkar, prayer times, qibla compass, tasbih counter, bookmarks, and local user data. No backend, account, cloud sync, or runtime network access is used.

## Features

### Mushaf reader

- Full 604-page, 15-line Madani Mushaf rendered offline with `quran_mushaf`.
- Two Mushaf editions: Classic 1405H and Modern 1421H.
- Three reading themes: light, sepia (default), and dark.
- Optional tajweed colors for both editions.
- Horizontal page swiping with page navigation arrows and direct page jump.
- Surah index with page and ayah counts.
- Automatic reading-progress saving and resume from the last page.
- Page bookmarks and ayah bookmarks.
- Long-press an ayah to open its actions sheet: text, bookmark toggle, and offline Tafsir Al-Muyassar.
- Search result, bookmark, and note navigation opens the target page with the ayah highlighted.

### Search

- Search across all 6,236 ayahs using the bundled SQLite index.
- Offline Arabic normalization ignores diacritics and tatweel and folds common variants such as hamza forms, alef variants, ya/alef maqsura, ta marbuta/ha, and Arabic/Indic digits.
- Debounced search with up to 100 results.
- Selecting a result opens its Mushaf page and highlights the ayah.

### Library

- Ayah bookmarks and page bookmarks, sorted by newest first.
- Notes are stored locally in SQLite and can be opened and deleted from the library.
- Tapping a saved item returns to the correct page/ayah.
- User data stays on the device.

### Athkar

- Offline Arabic athkar from `muslim_data_flutter`.
- 11 categories covering daily remembrance, clothing/home/family, food/drink, joy/sorrow/fear, travel, wudu/prayer, tasbih/istighfar, Hajj/Umrah, etiquette, wind/rain/moon phases, and illness/funerals.
- Browse categories → chapters → selectable athkar text with references when available.

### Tasbih

- Eight phrases: SubhanAllah, Alhamdulillah, Allahu Akbar, La ilaha illa Allah, Astaghfirullah, La hawla wa la quwwata illa billah, SubhanAllahi wa bihamdih, and SubhanAllah al-Azim.
- Target counts of 33, 99, or 100 with circular progress.
- Haptic feedback on each tap and on reaching the target.
- Reset control; counter state is in-memory only.

### Prayer times

- Offline calculation with `adhan_dart`.
- Location by GPS or manual choice from 24 Tunisian cities.
- Seven calculation methods: Tunisia (default), Algeria, Morocco, Egypt, Muslim World League, Umm Al-Qura, and Turkey.
- Today's Fajr, Sunrise, Dhuhr, Asr, Maghrib, and Isha, plus the current prayer, next prayer, and live countdown.
- 12-hour times formatted with Arabic `ص`/`م` markers, for example `06:07 ص`.
- Manual Tunisian city mode uses Africa/Tunis for civil dates and display; automatic location mode uses the device timezone.
- Notifications for each obligatory prayer, optional 10-minute pre-prayer reminders, and a foreground notice banner.
- Schedules the next 6 civil days, reschedules after settings or permission changes, and handles Android boot/reinstall receivers.
- Uses exact alarms when permitted and falls back to inexact alarms otherwise.
- Location and prayer settings are stored locally with `SharedPreferences`.

### Qibla

- Uses GPS and the device magnetometer; no location data is sent anywhere.
- WGS-84 Vincenty initial bearing to the Kaaba, with spherical fallback when Vincenty does not converge.
- True-north conversion using the World Magnetic Model (WMM2025) on Android; iOS heading is treated as true north.
- Adaptive circular smoothing that dampens sensor noise while moving, and reduces response under poor compass accuracy.
- Accuracy-aware alignment with hysteresis: aligned below 3°, stays aligned until 5°.
- Alignment is suppressed when compass accuracy is worse than ±15° or the WMM reports unreliable compass conditions.
- Shows bearing, offset direction, compass accuracy, calibration (“figure 8”) hint, and polar/weak-field warnings.
- Gracefully reports missing compass hardware or location failures.

### Settings and onboarding

- First-launch welcome screen introduces offline reading, search, and bookmarks, then opens the home screen.
- Reader settings: theme, Mushaf edition, and tajweed toggle.
- Dedicated prayer-times settings screen.
- Arabic-only UI (`ar`) with RTL layout.
- UI uses Western digits (`1 2 3`) outside the Mushaf experience; Arabic-Indic digits are retained in the Mushaf reader, page-jump dialog, and ayah actions sheet.

## Architecture

Feature-first structure with repositories separating UI from data sources. State is handled with Flutter primitives (`StatefulWidget`, `FutureBuilder`, `StreamBuilder`, `ChangeNotifier`) rather than an external state-management package.

```text
lib/
├── main.dart
├── app/                 # Bootstrap, app shell, dependencies, locale, themes, licenses
├── core/                # Drift databases and DAOs, location service, Arabic/search utils
├── features/
│   ├── quran/           # Mushaf reader, index, ayah sheet, Quran repository
│   ├── search/          # Search UI
│   ├── bookmarks/       # Ayah/page bookmarks and library UI
│   ├── notes/           # Note entity, repository, storage
│   ├── reading_progress/# Last-page persistence
│   ├── athkar/          # Categories, chapters, items
│   ├── tasbih/          # Tasbih counter
│   ├── prayer_times/    # Calculation, scheduling, notifications, audio, UI
│   ├── qibla/           # Geodesic bearing, compass filtering, compass UI
│   ├── settings/        # Reader preferences and settings UI
│   ├── welcome/         # First-launch screen
│   └── home/            # Home dashboard
└── shared/widgets/      # Shared status views
```

### Data and storage

- **Quran content:** `assets/database/quran.sqlite` is copied to application support storage on first use and opened read-only (`PRAGMA query_only = ON`). Tables: `surahs`, `ayahs`, `pages`, `page_ayahs`, and `meta`. Mushaf rendering itself uses the page text/geometry from `quran_mushaf`; the SQLite copy is only for index lookup, search, and references.
- **User data:** a separate Drift database (`quran_user`, schema version 4) stores `bookmarks`, `page_bookmarks`, `notes`, and `reading_progress`.
- **Preferences:** `SharedPreferences` stores reader preferences, welcome-seen state, and prayer settings.
- **Tafsir:** `quran_with_tafsir` supplies offline Arabic Tafsir Al-Muyassar lookup by surah/ayah.
- **Athkar:** `muslim_data_flutter` supplies Arabic athkar categories, chapters, items, and references.
- **Network:** no API clients, backend, authentication, analytics, or runtime network permissions are used.

### Startup flow

`main()` → `QuranBootstrap` loads dependencies, copies/opens the bundled content database, opens the user database and preferences, restores the last reading page (clamped to 1–604), checks whether the welcome screen was seen, and builds `QuranApp`. If initialization fails, an Arabic retry screen is shown instead of crashing.

## Requirements

- Flutter SDK with Dart SDK `^3.10.8` (see `pubspec.yaml`).
- Android SDK and JDK 17 for Android builds.
- macOS with Xcode for iOS builds.
- Python 3 only if regenerating the bundled SQLite database.

## Getting started

```bash
flutter pub get
flutter run
```

For meaningful qibla and notification testing, use a physical device. Android needs location and notification permissions; exact alarm scheduling depends on the device/OS permission state.

### Code generation

Drift generated files (`*.g.dart`) are committed. Regenerate after changing database tables or DAOs:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### Regenerate the Quran SQLite database

The database is built locally from the installed `quran_mushaf` package asset and verifies expected counts of 114 surahs, 6,236 ayahs, and 604 pages:

```bash
flutter pub get
python tool/build_quran_db.py
```

Optional output path:

```bash
python tool/build_quran_db.py --output assets/database/quran.sqlite
```

The generator performs an integrity check and writes atomically. Search normalization is stored only in `text_search`; the original Uthmani text (`text_uthmani`) is not normalized.

## Verification and builds

```bash
flutter analyze
flutter test
flutter build apk --debug
flutter build apk --release
```

Current test coverage includes widget flows, Quran content integrity, search normalization, repositories, athkar, tasbih, prayer times, and qibla orientation/UI. The app has been checked on an Android emulator, including prayer times and qibla screens; sensor and notification behavior should be verified on physical hardware.

Release APKs, when built, are written under `build/app/outputs/flutter-apk/` (and `build/app/outputs/apk/release/`).

## Platform configuration

### Android

- Permissions: coarse/fine location, notifications, vibration, boot completed, schedule exact alarm.
- Notification receivers are registered for scheduled notifications and boot/package-replaced rescheduling.
- Notification icon: `ic_stat_adhan`; notification color/icon resources are under `android/app/src/main/res/`.
- Core library desugaring is enabled for `flutter_local_notifications`; multidex is enabled.
- Application ID is currently the placeholder `com.example.quran` and release builds are signed with debug keys. Replace both with production values before publishing.

### iOS

- `Info.plist` includes a localized location usage description explaining that location is used only for qibla and prayer times and is not transmitted.
- `AppDelegate.swift` registers as the notification center delegate so prayer notifications can be presented while the app is in the foreground.
- iOS builds and runtime behavior have not been verified in this Windows workspace.

## Assets and licensing

- `assets/database/quran.sqlite` — offline searchable Quran index generated from `quran_mushaf` page data.
- `assets/legal/NOTICE.txt` — bundled third-party notices.
- App open-source licenses screen registers `quran_mushaf`, DigitalKhatt Madina font license, and `NOTICE.txt` via `license_registry.dart`.
- Third-party attribution and licenses are documented in `NOTICE.txt` and `assets/legal/NOTICE.txt`:
  - `quran_mushaf` (MIT) and DigitalKhatt Madani Quran text/geometry/tajweed rules (MIT).
  - DigitalKhatt Old Madina and New Madina fonts (SIL Open Font License 1.1).
- Do not modify or replace canonical Quranic text with normalized/search text; keep any dataset changes traceable to their source.

## Known limitations and follow-ups

- **Adhan audio is not bundled.** `assets/audio/adhan.mp3` and `assets/audio/adhan_fajr.mp3` are absent, so in-app Adhan playback is a safe no-op. Add the files and declare them in `pubspec.yaml` to enable foreground playback. Custom notification sounds are also disabled until a short (≤30 s) clip and platform resources are configured (`adhanNotificationSoundAvailable` is `false` in `device_prayer_notification_service.dart`); prayer notifications currently use the system notification sound.
- **Notes creation UI is not exposed.** The notes schema, repository, local storage, and library list/delete flow exist, but the reader currently only creates ayah bookmarks; there is no note editor yet.
- **Release signing and app ID are placeholders** (`com.example.quran`, debug signing config). Configure a production app ID and release keystore before shipping.
- **Exact alarms may be denied.** On Android, notifications fall back to inexact scheduling, which can delay them by a few minutes; the app shows a notice when this happens.
- **Qibla is sensor-dependent.** Readings can be disturbed by nearby metal/electronics and require calibration. WMM2025 is valid for 2025–2030 and is extrapolated outside that period. Alignment is intentionally suppressed for poor accuracy or unreliable fields.
- **Manual prayer cities are Tunisia-only.** Use current location for arbitrary coordinates outside the provided Tunisian city list.
- **Arabic-only interface.** No localization framework beyond the Arabic locale is configured.
- **Physical-device validation is still recommended** for compass behavior, notifications, boot rescheduling, audio, and iOS builds.
