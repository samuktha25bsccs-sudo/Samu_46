# Autiroutine — Flutter Android Application

**App ID:** `com.autiroutine.app`  
**Version:** `1.0.0+1`  
**Purpose:** Calm, predictable visual daily schedules for autistic children and their caregivers — with illustrated picture cards, small step-by-step checklists, transition countdown timers, and a Star Jar reward system.

## Architecture

Clean layered architecture under `lib/`:

- **`lib/core/`** — Sensory-friendly color palette (`AppColors`), Material 3 light & calm dark themes (`AppTheme`), 24-icon `PictureCatalog`, formatting helpers, and haptic/TTS `FeedbackHelper`.
- **`lib/data/`**
  - **`models/`** — Immutable `Routine`, `ActivityCard`, `StepItem`, `RewardItem`, `CompletionLog`, and `AppSettings` models with SQLite serialization.
  - **`database/`** — Offline-first SQLite database (`DatabaseHelper`, `autiroutine.db`, foreign keys with `ON DELETE CASCADE`, indexed queries, batch-seeded default Morning/After School/Bedtime routines & rewards).
  - **`preferences/`** — `SharedPreferences` persistence (`SettingsStorage`) for child name, sensory toggles, star balance, lifetime stars, daily streak, and active routine.
  - **`repositories/`** — `RoutineRepository` facade uniting SQLite and preferences.
- **`lib/state/`** — `RoutineProvider` (routines, cards, steps, rewards, streak, full CRUD) and `TimerProvider` (visual countdown timer, warning callbacks, `+1 min`, presets, fullscreen focus).
- **First launch** — Branded splash screen followed by three onboarding pages for picture schedules, countdown timers, and rewards. Skip or finish onboarding; completion is persisted locally so later launches continue to the app.
- **Accessibility & responsive layout** — Caregivers can enable a persisted high-contrast theme; controls have larger touch targets, and main content stays comfortably readable on phone and tablet widths.
- **`lib/presentation/`**
  - **`widgets/`** — Reusable `PictureCardArt`, `ProgressRing` (`CustomPainter`), `StarJarWidget` (`CustomPainter`), `StepChecklistTile`, `CelebrationDialog`, `CaregiverLockCard`, `RoutinePillBar`, `EmptyStateCard`.
  - **`screens/`** — `HomeShell` (4-tab `NavigationBar`), `ScheduleScreen` (Now & Next + Full Strip), `TimerScreen`, `RewardsScreen`, `CaregiverScreen`, `CardEditorScreen`, `RoutineEditorSheet`, `RewardEditorSheet`.

## Database Schema (`autiroutine.db`)

- `routines` — named daily routines ordered by `sort_order`
- `activity_cards` — picture cards linked to `routines(id) ON DELETE CASCADE`
- `step_items` — micro-step checklist rows linked to `activity_cards(id) ON DELETE CASCADE`
- `rewards` — caregiver-defined reward goals & redemption counts
- `completion_logs` — daily trophy history indexed by `date_iso`

## Build Android APK

Once Flutter SDK (3.2+) and Android SDK (API 34 + Java 17) are installed:

```powershell
cd Common-Template\Source-Code
flutter pub get
flutter analyze
flutter test
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\autiroutine-1.0.0.apk
```

For Google Play Store bundles:

```powershell
flutter build appbundle --release
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\autiroutine-1.0.0.aab
```

> **Release signing note:** `android/app/build.gradle` uses debug signing by default so `flutter build apk --release` produces an installable APK immediately. Add your keystore via `android/key.properties` before publishing to the Play Store.
