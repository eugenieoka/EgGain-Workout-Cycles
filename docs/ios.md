# iOS app

The iOS client is a SwiftUI application that targets iOS 18 and later. It uses
the existing C++ `WorkoutService` through an Objective-C++ bridge, so the
database schema, migrations, plan generation, and validation logic stay shared
with the console application.

The UI is localized into English, Russian, Spanish, Kazakh, Ukrainian, and
Polish. Source code, comments, and documentation are in English. Canonical
exercise and plan-day names remain English in the database and are localized
only for display.

## Requirements

- macOS with Xcode 26 or later (iOS 26 SDK); the deployment target is iOS 18.
- [XcodeGen](https://github.com/yonaskolb/XcodeGen): `brew install xcodegen`.
- The repository `data/` directory, which is bundled into the app.

## Project layout

| Path | Purpose |
|---|---|
| `ios/project.yml` | XcodeGen project definition; source of truth for targets and build settings. |
| `ios/WorkoutPlanner.xcodeproj` | Generated Xcode project, committed for convenience. |
| `ios/ThirdParty/nlohmann/json.hpp` | Vendored JSON dependency used by the C++ core. |
| `ios/WorkoutPlanner/App` | App entry point, `AppContainer`, `AppPaths`, `SessionStore`, and root tabs. |
| `ios/WorkoutPlanner/Bridge` | Objective-C++ bridge and bridge DTOs. |
| `ios/WorkoutPlanner/Models` | Swift domain models, enums, and form data. |
| `ios/WorkoutPlanner/Services` | `WorkoutClient`, client protocol, mappings, and the test mock. |
| `ios/WorkoutPlanner/Features` | Profiles, catalog, plan generator, and saved-plan screens. |
| `ios/WorkoutPlanner/Localization` | Localized strings, exercise catalog localization, and day recommendations. |
| `ios/WorkoutPlanner/Support` | Shared formatting and small SwiftUI helpers. |
| `ios/WorkoutPlanner/Resources/Assets.xcassets` | App icon asset catalog. |
| `ios/WorkoutPlanner/Resources/ExerciseMedia` | RepDB exercise illustrations and `manifest.json`. |
| `ios/WorkoutPlanner/Resources/PrivacyInfo.xcprivacy` | Privacy manifest: no tracking or collected data, UserDefaults reason `CA92.1`. |
| `ios/WorkoutPlannerTests` | Bridge, client, view-model, media, localization, and UI smoke tests. |
| `ios/WorkoutPlannerUITests` | UI test target with the App Store screenshot generator. |
| `docs/app-store` | App Store metadata drafts (`en-US`, `ru`), screenshots, review notes, and the App Store Connect checklist. |

## Architecture

The app follows MVVM:

```text
SwiftUI View
    -> ViewModel (@MainActor, @Observable)
    -> WorkoutClientProtocol
    -> WorkoutClient (async/await)
    -> WorkoutBridge (Objective-C++)
    -> WorkoutService (C++ / SQLite)
```

- The `WorkoutCore` static library compiles `src/core`, `src/db`, and `src/app`
  (excluding `AppOptions.cpp`) and links `libsqlite3.tbd`.
- `WorkoutBridge` serializes all C++ and SQLite calls on one queue and delivers
  completion handlers on the main queue.
- `WorkoutClient` converts bridge DTOs into Swift models and maps
  `ServiceError` values to `WorkoutError`.
- View models own screen state and call `WorkoutClientProtocol`; views do not
  access the bridge or database directly.
- `MockWorkoutClient` provides an in-memory implementation for tests and UI
  smoke coverage.
- `ExerciseMediaCatalog` loads the bundled `ExerciseMedia/manifest.json` and
  resolves the canonical exercise name to decoded square illustrations.

## Database and resources

- `data/` is added to the app bundle as a folder reference, preserving
  `migrations/`.
- `WorkoutPlanner/Resources/Assets.xcassets/AppIcon.appiconset/` contains the
  1024×1024 opaque app icon.
- `WorkoutPlanner/Resources/ExerciseMedia/` is added as a folder reference,
  preserving `manifest.json` and 110 WebP illustrations (512×512) in the app
  bundle.
- `manifest.json` maps all 58 canonical exercise names to a `start` + `peak`
  frame pair, or a single `main` frame for `Plank`, `Treadmill Run`,
  `Side Plank`, `Stationary Bike`, `90/90 Hold`, and `Cat-Cow`.
- Missing or corrupt manifests, missing image files, and images that cannot be
  decoded as squares are treated as unavailable media without crashing; the
  detail screen simply omits the media section.
- The live database is created at
  `Application Support/Workout/workout.db`. `AppPaths.prepareStorage` creates the
  `Workout` directory before SQLite opens the database, excludes it from iCloud
  Backup, and applies complete file protection to the directory and existing
  database files.
- On first launch the app creates the schema, applies migrations, and loads the
  seed data.
- Paths are injected through `AppContainer` and `WorkoutBridge`; tests use
  `:memory:` databases and do not touch the user database.
- The iOS target is iPhone-only (`TARGETED_DEVICE_FAMILY = 1`), has version
  `1.0.0` (build `1`), and declares `ITSAppUsesNonExemptEncryption = NO`.
- The iOS target does not modify the database layer or the C++ service.

## Screens

- **Profiles**: list, create, edit, delete, select the current profile, and
  manage one-rep maximum values. Only reps-based exercises are available for
  1RM entry; duration-based exercises are excluded.
- **Catalog**: browse exercises, search by canonical or localized names, filter
  by muscle group, equipment, kind, structure, and difficulty, and open an
  exercise detail screen. The detail screen shows the measurement mode
  (repetitions or duration), square RepDB `start`/`peak` illustrations (or one
  `main` illustration) with localized accessibility labels and pose captions.
  The 1RM section is hidden for duration-based exercises, and the media section
  is hidden when the illustration is unavailable.
- **Generator**: choose a profile and specialization focus, generate a weekly
  plan, review warmup/cooldown recommendations, reps or durations, and
  approximate weights for reps-based exercises, and save multiple plans.
- **Plans**: view saved plans for the selected profile, inspect plan details,
  activate or delete a plan, and edit one exercise: replace it from the full
  searchable catalog, then set reps, rest, and optional working weight for
  reps-based exercises, or per-set duration and rest for duration-based
  exercises. Replacement keeps sets and rest, keeps reps or duration when the
  measurement mode is unchanged, resets weight, and clears the old exercise's
  notes. Switching measurement mode uses defaults of 10 reps or 30 seconds.
  Duplicate exercises, including within one day, are allowed.
- **About**: opened from the information button on the Profiles tab. Shows the
  app version, support links and email, the Privacy Policy link, a local-storage
  note, the medical disclaimer, the RepDB attribution, and open-source licenses
  (MIT notice for nlohmann/json).
- Medical and safety disclaimers also appear in the profile health section and
  in generated and saved plan summaries.

The interface uses standard SwiftUI navigation, forms, lists, pickers,
steppers, toggles, alerts, confirmation dialogs, SF Symbols, system colors, and
Dynamic Type. The only bundled image assets are the app icon in
`Resources/Assets.xcassets/` and the RepDB exercise illustrations in
`Resources/ExerciseMedia/`.

## Localization and formatting

- `WorkoutStrings` contains localized UI text, enum labels, validation
  messages, and plan/status wording, including exercise media captions,
  measurement labels, duration validation, unsupported 1RM errors, and
  accessibility labels.
- `ExerciseCatalog` maps all 58 seeded exercise names to localized display
  names and supports localized/canonical search with `ё`/`е` normalization.
- `DayLocalization` maps plan-day names and provides warmup/cooldown
  recommendations.
- `WorkoutFormat` centralizes units and plan formatting, including approximate
  weights, duration prescriptions such as `3 × 45 сек · отдых 60 сек`, and
  days per week.

## Build and run

```bash
cd ios
xcodegen generate
open WorkoutPlanner.xcodeproj
```

Select the `WorkoutPlanner` scheme and an iOS 18 or later simulator, then run
the app.

After adding or removing source files, or after changing `project.yml`, run
`xcodegen generate` again and commit the regenerated project.

`AppInfo` in `ios/WorkoutPlanner/Support` centralizes the public support email,
the Privacy Policy and Support URLs, and the RepDB attribution. The public pages
are `docs/privacy.html` and `docs/support.html`, intended to be published with
GitHub Pages from the `docs/` directory on `main`:

- `https://eugenieoka.github.io/EgGain-Workout-Cycles/privacy.html`
- `https://eugenieoka.github.io/EgGain-Workout-Cycles/support.html`

App Store submission materials live in `docs/app-store/`. See
`docs/app-store/README.md` for the metadata drafts, screenshot specifications
and regeneration steps, App Review notes, and the App Store Connect checklist.

## Tests

```bash
cd ios
xcodebuild test \
  -project WorkoutPlanner.xcodeproj \
  -scheme WorkoutPlanner \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  CODE_SIGNING_ALLOWED=NO
```

The test target is hosted in the app and covers:

- app storage preparation: creating the missing storage directory, excluding it
  from backup, protecting existing database files, and failing on invalid paths;
- `AppInfo` links, contact details, version string, and open-source license text;
- bridge initialization, profile/1RM/catalog/plan operations, error mapping,
  and serialized concurrent calls, including measurement/duration DTOs,
  duration plan editing, and exercise replacement;
- `WorkoutClient` mappings and in-memory plan flows, including duration-aware
  mock generation/validation, exercise replacement, and unsupported 1RM errors;
- session state, profile/catalog/generator/plan view models, and plan exercise
  editing and replacement for reps- and duration-based exercises;
- exercise media: manifest coverage of all 58 canonical exercises, existence
  and 512×512 decoding of all 110 WebP files, graceful handling of missing or
  corrupt manifests/files, and media lookup for every exercise;
- localization and formatting, including media captions, accessibility labels,
  measurement labels, duration prescriptions, and unsupported-measurement
  errors;
- UI smoke coverage for the root screen, all feature screens, About and
  Licenses, and the exercise detail media section with and without available
  media.

## App Store screenshots

`ios/WorkoutPlannerUITests/AppStoreScreenshotTests.swift` runs the app on a
clean install, creates a demo profile and plan, switches between English and
Russian, and attaches seven screenshots per language to the test result. The
screenshots are committed under `docs/app-store/screenshots/{en,ru}/`.

The UI test target has its own `WorkoutPlannerUITests` scheme and is not part
of the default `WorkoutPlanner` scheme or CI run. Run it manually on a booted
iPhone 17 Pro simulator (portrait, light appearance, overridden status bar):

```bash
cd ios
xcrun simctl terminate <UDID> com.workoutplanner.WorkoutPlanner 2>/dev/null || true
xcrun simctl uninstall <UDID> com.workoutplanner.WorkoutPlanner 2>/dev/null || true
xcodebuild test \
  -project WorkoutPlanner.xcodeproj \
  -scheme WorkoutPlannerUITests \
  -destination 'platform=iOS Simulator,id=<UDID>' \
  -only-testing:WorkoutPlannerUITests/AppStoreScreenshotTests \
  -resultBundlePath /tmp/eggain-screenshots.xcresult \
  CODE_SIGNING_ALLOWED=NO
xcrun xcresulttool export attachments \
  --path /tmp/eggain-screenshots.xcresult \
  --output-path /tmp/eggain-screenshots
```

The test requires a clean app install because the demo profile and saved plan
persist between launches. The full simulator setup and attachment naming are
documented in `docs/app-store/README.md`.

## CI

`.github/workflows/ci.yml` runs two jobs:

- **C++ (Linux)**: configures, builds, and runs the C++/console test suite.
- **iOS (macOS)**: installs XcodeGen, regenerates the project, chooses an
  available iPhone simulator, and runs the iOS test suite with code signing
  disabled.
