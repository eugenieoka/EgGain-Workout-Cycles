# App Store submission package

Draft materials for EgGain — Workout Cycles `1.0.0` (build `1`), iPhone only,
free, English (U.S.) and Russian.

## Contents

| Path | Purpose |
|---|---|
| `metadata/en-US.md` | Ready-to-paste English (U.S.) App Store metadata. |
| `metadata/ru.md` | Ready-to-paste Russian App Store metadata. |
| `review-notes.md` | Notes for App Review. |
| `screenshots/en/` | Seven English App Store screenshots. |
| `screenshots/ru/` | Seven Russian App Store screenshots. |

## Screenshots

- Device: iPhone 17 Pro (iOS 26.3), light appearance, status bar overridden to
  `9:41`, full battery, Wi-Fi and cellular bars. The Simulator keyboard language
  does not affect the app language.
- Size: `1206 × 2622` px, RGB PNG without an alpha channel. This matches Apple's
  **iPhone with Dynamic Island (medium display)** size, which is the required
  iPhone screenshot size in App Store Connect (verified December 2026).
- Maximum 10 screenshots per size and language; this set has 7 per language.

| Order | File | Screen shown |
|---|---|---|
| 1 | `01-profiles.png` | Profiles tab with the current demo profile |
| 2 | `02-profile.png` | Profile details and calculated metrics |
| 3 | `03-catalog.png` | Exercise catalog with search and filters |
| 4 | `04-exercise.png` | Exercise details with RepDB illustrations |
| 5 | `05-generator.png` | Generated weekly plan in the Generator |
| 6 | `06-plan-detail.png` | Saved plan with days, warm-up, and exercises |
| 7 | `07-about.png` | About screen with support, privacy, and disclaimer |

Demo data: profile `Alex` with default parameters, and a three-day hypertrophy
plan named `Weekly Strength Plan` (English) / `Силовой план на неделю`
(Russian). The data is kept in sync between languages by the UI test.

### Regenerating screenshots

`AppStoreScreenshotTests` in `ios/WorkoutPlannerUITests` drives the app on a
clean data set, captures both languages, and attaches the images to the test
result. Use a booted iPhone 17 Pro simulator with a clean install of the app:

```bash
cd ios
xcodegen generate
xcrun simctl status_bar <UDID> override \
  --time "9:41" --batteryState charged --batteryLevel 100 \
  --wifiBars 3 --cellularBars 4
xcrun simctl ui <UDID> appearance light
xcrun simctl uninstall <UDID> com.workoutplanner.WorkoutPlanner || true
rm -rf /tmp/eggain-screenshots.xcresult /tmp/eggain-screenshots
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

`manifest.json` in the export directory maps each attachment's
`suggestedHumanReadableName` (`en-01-profiles_0_….png`,
`ru-07-about_0_….png`, and so on) to its exported file.

## App Store Connect checklist

### Blocked until Apple Developer Program is active

- [ ] Enroll in the Apple Developer Program as an Individual and accept the
  agreements.
- [ ] Register a final Bundle ID (the current
  `com.workoutplanner.WorkoutPlanner` is temporary) and update
  `ios/project.yml`, then run `xcodegen generate`.
- [ ] Set the distribution Team ID in Xcode / `project.yml` (the free Personal
  Team ID `7SBAC9YDPH` is not a distribution team).
- [ ] Archive the app with distribution signing, upload it to App Store Connect,
  and test it in TestFlight on a physical iPhone.

### App record and version information

- [ ] Create the app in App Store Connect: iOS, primary language English
  (U.S.), name `EgGain — Workout Cycles`, the registered Bundle ID, and SKU
  (suggested `EGGAIN-IOS-001`).
- [ ] Pricing: **Free**; availability: all territories (or the chosen set).
- [ ] Category: **Health & Fitness** (choose a secondary category only if
  desired).
- [ ] Copyright: `2026 <your legal name>`.
- [ ] Content rights: the app shows RepDB exercise illustrations under the
  RepDB Free Tier License v1.0 and bundles `nlohmann/json` under MIT. Answer the
  third-party content question accordingly after confirming the license terms.
- [ ] Age rating questionnaire: the app has no objectionable content. Complete
  the questionnaire truthfully; if the calculated rating is below 13+, use
  **Override to Higher Age Rating → 13+** to match the in-app notice and Privacy
  Policy.
- [ ] App Privacy: **Data Not Collected**, no tracking, and use the live Privacy
  Policy URL below. `PrivacyInfo.xcprivacy` already declares UserDefaults
  `CA92.1` and no collected data.
- [ ] Export compliance: `ITSAppUsesNonExemptEncryption = NO` is already in the
  Info.plist; confirm the export compliance answer in App Store Connect.
- [ ] App Information / Version Information: paste the files from `metadata/`
  for English (U.S.) and Russian, and upload the matching screenshots.
- [ ] App Review Information: paste `review-notes.md`.

### Public URLs (checked live)

- Support: `https://eugenieoka.github.io/EgGain-Workout-Cycles/support.html`
- Privacy Policy: `https://eugenieoka.github.io/EgGain-Workout-Cycles/privacy.html`
- Marketing: `https://eugenieoka.github.io/EgGain-Workout-Cycles/`

### Naming note

English (U.S.) uses `EgGain — Workout Cycles`; Russian uses the localized name
`EgGain — Планы тренировок`. To use the same brand name in both locales, replace
the Russian App Name with `EgGain — Workout Cycles` (the Russian subtitle and
keywords still carry the Russian search terms).
