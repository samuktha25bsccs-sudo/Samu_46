# AutiRoutine — Project README

> **Tagline:** *"My Day, My Way"*  
> **Live APK Download:** https://github.com/samuktha25bsccs-sudo/Test-48/releases/download/v1.0.0/Autiroutine.apk  
> **GitHub Repository:** https://github.com/samuktha25bsccs-sudo/Test-48/tree/autiroutine  
> **Web Domain:** https://autiroutine.vercel.app *(connect via Vercel dashboard on branch `autiroutine`)*

---

## 1. App Name
**AutiRoutine** (`com.autiroutine.app` — Version `1.0.0`)

---

## 2. Description
**AutiRoutine** is a calm, child-friendly **visual daily schedule application** designed for **autistic children and their caregivers**. Using colourful pastel **picture cards**, it breaks everyday routines (Morning, Afternoon, Evening, and Night) into small, manageable steps. Built-in **visual countdown timers** gently prepare children for transitions, while **stars, badges, and rewards** celebrate every completed activity.

The app works **100% offline-first** on Android using local Room SQLite storage and DataStore preferences, protecting children's privacy with no unnecessary data collection.

---

## 3. Top 5 Features
1. **Visual Picture Card Schedules & Step-by-Step Checklists**  
   Organises daily routines into **Morning, Afternoon, Evening, and Night** sections with illustrated picture cards, custom photo uploads, category filters (*Food, School, Play, Hygiene, Sleep*), live search, and small checkable steps (e.g., *Brush Teeth → Take toothbrush → Apply toothpaste → Brush teeth → Rinse mouth*).
2. **Visual Countdown Timer & Gentle Transitions**  
   Displays an easy-to-follow radial countdown ring with **Start, Pause, Resume, Reset, and Complete** controls, plus optional gentle chimes, soft vibration, and customizable transition warnings before an activity ends.
3. **Rewards, Stars & Progress Tracking**  
   Awards stars for every finished activity, unlocks badges and caregiver-defined rewards with redemption tracking, and shows daily progress rings, weekly charts, a calendar of completed days, and timestamped history.
4. **Parent Dashboard & Child Profiles**  
   Secure parent registration/login (PBKDF2 hashed passwords + reset code), multiple child profiles, reusable routine templates, visual communication cards (*Food, Water, Break, Help, Toilet, Play*), and local daily reminder notifications via `AlarmManager`.
5. **Sensory-Friendly Themes & Accessibility**  
   Includes **7 calm themes** (*Pastel Blue, Soft Lavender, Mint Breeze, Soft Pink, Sunny Yellow, Calm Dark, High Contrast*), larger text, reduced motion, hide clock times option, and a consistent custom pastel logo (`"My Day, My Way"`).

---

## 4. Sequence of Coding
1. **Project Setup & Architecture Planning** — Configured the native Android Kotlin + Jetpack Compose project (`native/`), Gradle build setup, `com.autiroutine.app` package ID, and clean folder structure (`data/`, `domain/`, `notifications/`, `ui/`).
2. **Database & Persistent Storage Layer** — Created Room entities (`UserAccount`, `ChildProfile`, `PictureCard`, `ActivityEntity`, `ActivityCompletion`, `RewardEntity`, `RoutineTemplate`, `CareNote`), DAOs, `AppDatabase`, and `DataStore` `SettingsRepository`.
3. **Repository & Validation Logic** — Built `AppRepository` (offline-first CRUD, backup JSON export, PBKDF2 password hashing) and `AuthValidator` for form validation.
4. **State Management (`ViewModel`)** — Implemented `MainViewModel` using `StateFlow` / coroutines to connect Room & DataStore reactively to the UI.
5. **Branding, Themes & Reusable Components** — Created the pastel logo illustration (`autiroutine_logo.jpg`), 7 color palettes (`Color.kt`, `Theme.kt`), typography (`Type.kt`), and shared UI components (`AutiroutineLogo`, `BrandHeader`, `SoftCard`, `PictureArt`, `AppScaffold`, `SectionChip`).
6. **App Screens & Navigation** — Built and wired all screens in `MainActivity.kt` (`NavHost`): `SplashScreen`, `OnboardingScreen`, `AuthScreens`, `ParentHomeScreen`, `ChildDashboardScreen`, `ChildEditorScreen`, `ScheduleScreen` (with search & categories), `ActivityEditorScreen`, `ActivityDetailScreen`, `TimerScreen`, `PictureLibraryScreen`, `RewardsScreen`, `ProgressScreen`, `CalendarHistoryScreen`, `CommunicationScreen`, `RoutineBuilderScreen`, and `SettingsScreen`.
7. **Notifications & Background Reminders** — Implemented `ReminderScheduler` and `ReminderReceiver` using Android `AlarmManager` for optional daily routine reminders.
8. **Web Version & CI/CD Setup** — Built the companion browser/PWA version (`src/`, `index.html`, `manifest.json`, `vercel.json`, `docs/`) and added `.github/workflows/build-apk.yml` for automated GitHub Actions APK builds.
9. **Signing, Release Build & Testing** — Generated the release keystore (`native/release/autiroutine.jks`), compiled signed `Autiroutine.apk` and `Autiroutine.aab` via Gradle 8.7, verified checksums, and published to GitHub Releases.

---

## 5. Technical Aspects
| Category | Technology / Details |
| :--- | :--- |
| **Platform** | Native Android (Min SDK `26` / Android 8.0, Target SDK `34` / Android 14) |
| **Language** | Kotlin (JVM 17) |
| **UI Framework** | Jetpack Compose + Material 3 + Navigation Compose |
| **Architecture** | Clean MVVM (`data/` → `domain/` → `ui/viewmodel/` → `ui/screens/`) |
| **Local Database** | Room (SQLite) + KSP annotation processing |
| **Preferences** | Jetpack DataStore (`datastore-preferences`) |
| **Async / Reactive** | Kotlin Coroutines + `StateFlow` |
| **Security & Privacy** | PBKDF2 password hashing with random salt, offline-first local storage |
| **Notifications** | Android `AlarmManager` + `BroadcastReceiver` (`POST_NOTIFICATIONS`) |
| **Optional Cloud Sync** | Family-scoped Firebase adapter (`native/firebase/`) |
| **Companion Web / PWA** | HTML5, CSS3, ES Modules, `manifest.json`, `vercel.json`, GitHub Pages (`docs/`) |
| **Build & CI/CD** | Gradle 8.7, JDK 21/17, GitHub Actions (`.github/workflows/build-apk.yml`), GitHub Releases |
| **App Size** | `Autiroutine.apk` — 7,290,558 bytes (~6.95 MB) · `Autiroutine.aab` — 6,950,635 bytes (~6.63 MB) |
| **APK SHA-256** | `603D820CF798B160211F8F252868A507648CEBCBA71DCD39C339C5BCF42C0A8F` |

---

## 6. Outcomes
- Autistic children follow **predictable, calm daily routines** using clear picture cards instead of stressful text-heavy lists.
- **Visual countdown timers** reduce anxiety during transitions between activities.
- **Immediate positive reinforcement** (stars, badges, and rewards) motivates children and builds confidence and independence.
- Caregivers can **fully customise** schedules, steps, custom photos, reminders, themes, and accessibility settings from one dashboard.
- The app works **reliably offline** without mandatory internet access, protecting children's privacy.
- Delivered as a **real, signed, installable Android APK** (`Autiroutine.apk`) and Play Store-ready bundle (`Autiroutine.aab`).

---

## 7. End User Ku Epadi Poi Seruthu (How It Reaches the End User)
AutiRoutine end users (parents, caregivers, and autistic children) can receive and use the app in **3 simple ways**:

1. **Direct Android APK Download (Ready Now)**  
   - Open the GitHub Release link on any Android phone (Android 8.0+):  
     https://github.com/samuktha25bsccs-sudo/Test-48/releases/download/v1.0.0/Autiroutine.apk
   - Download `Autiroutine.apk` → enable *"Install unknown apps"* if asked → tap **Install** → open **AutiRoutine**.
   - Share the single HTTPS link via WhatsApp, email, or QR code with families, teachers, and therapy centres.
2. **Google Play Store (Future Distribution via `.aab`)**  
   - The signed Play Store bundle (`Autiroutine.aab`) is already built in this folder and ready to upload to Google Play Console so parents can install it with one tap.
3. **Browser / Web Version (No Install Needed)**  
   - Works on phones, tablets, and laptops via GitHub Pages (`docs/`) or **Vercel** (`https://autiroutine.vercel.app`) once connected on the Vercel dashboard.

*(Note: After installation, all routines, picture cards, timers, rewards, and progress stay saved directly on the family's device — internet is not required for daily use!)*

---

## 8. Workflow

```mermaid
flowchart TD
    A["Splash Screen (Logo + My Day, My Way)"] --> B{"Onboarding Done?"}
    B -- "No" --> C["3-Page Onboarding (Schedules, Timers, Rewards)"]
    C --> D["Parent Login / Register"]
    B -- "Yes" --> E{"Session Active?"}
    E -- "No" --> D
    D --> F["Parent Dashboard"]
    E -- "Yes" --> F
    F --> G["Manage Child Profiles & Routine Templates"]
    F --> H["Daily Routine Planner (Search & Categories)"]
    H --> I["Add / Edit Picture Cards & Upload Photos"]
    F --> J["Child Mode Dashboard"]
    J --> K["Tap Activity Picture Card"]
    K --> L["Follow Step-by-Step Checklist"]
    L --> M["Start Visual Countdown Timer + Transition Alerts"]
    M --> N["Mark Activity Done"]
    N --> O["Earn Stars, Badges & Rewards"]
    O --> P["Update Daily / Weekly Progress & Calendar History"]
```

---

## 9. Features Enhancement (Future Scope)
- **Live Cloud Backup & Multi-Device Sync** — Activate the optional Firebase adapter so parents and school teachers share real-time schedule updates across devices.
- **Voice Narration / Text-to-Speech in Multiple Languages** — Full spoken prompts in Tamil, English, Spanish, and French inside the native Android timer and checklists.
- **Printable PDF Visual Strips** — Export any routine directly from Android as a printable cut-out PDF chart for classrooms and home walls.
- **Smartwear / Tablet Split-Screen & Home Screen Widgets** — Glanceable *"Now & Next"* Android home screen widget for quick checking without opening the app.
- **Caregiver Analytics & Therapist Reports** — Weekly/monthly PDF summaries showing transition comfort trends and completed streaks to share with occupational/speech therapists.
- **Custom Sound Library** — Allow caregivers to record their own calm voice cues or pick soothing nature chimes for transitions.
- **Play Store Publishing & Auto-Updates** — Upload `Autiroutine.aab` to Google Play Store with automated releases via GitHub Actions.

---

## Rebuild Signed APK / AAB Locally

The signed release APK (`Autiroutine.apk`) and Play Store AAB (`Autiroutine.aab`) in this folder are built from [`../native/`](../native/).

Rebuild from the `autiroutine/` folder:

```powershell
$env:ANDROID_SDK_ROOT = ""
$env:ANDROID_HOME = "C:\Users\samuktha\ArtiRoti-tools\android-sdk"
& "C:\Users\samuktha\ArtiRoti-tools\gradle\gradle-8.7\bin\gradle.bat" -p native assembleRelease bundleRelease --offline
Copy-Item "native\app\build\outputs\apk\release\app-release.apk" "apk\Autiroutine.apk" -Force
Copy-Item "native\app\build\outputs\bundle\release\app-release.aab" "apk\Autiroutine.aab" -Force
```

> **Note:** The signing keystore is stored at `native/release/autiroutine.jks` (gitignored) — keep it safe for future app updates.
