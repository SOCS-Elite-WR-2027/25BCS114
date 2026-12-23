# PawPulse – Pet Medicine Reminder

PawPulse is an offline-first Flutter pet medication management app built inside the Common Template (`Source-Code/`).

## Features Implemented

- **Branding & Theme:** Material 3 PawPulse teal/mint palette with light, dark, and system theme switching persisted via `SharedPreferences`.
- **Navigation:** Five-tab `NavigationBar` (`Dashboard`, `My Pets`, `Medications`, `History`, `Profile`) using `IndexedStack` to keep state.
- **Onboarding & Authentication:** Intro slides with Skip/Get Started, local SQLite registration/login with per-user salted SHA-256 password hashing, validation, password visibility toggle, profile editing (name & optional photo), and logout.
- **Multi-Pet Management:** Add, view, edit, delete (with confirmation), search, and filter multiple pets (name, photo, type, breed, gender, DOB/age, weight, allergies, conditions, notes).
- **Medications & Scheduling:** Full CRUD with dosage/unit, administration method, start/end dates, once-daily/multiple-daily/weekly/custom schedules, status (Active/Completed), medication detail screen, and inventory/low-stock tracking.
- **Daily Schedule & Dose Tracking:** Date-navigable daily schedule grouped by time slot, quick Given/Skip/Log actions, automatic overdue missed-dose detection with safe veterinary guidance, and accurate stock decrement/restoration on status transitions.
- **Notifications & Reminder Settings:** Android local notifications (`flutter_local_notifications` + `timezone`/`flutter_timezone`), permission checks, global enable/disable toggle, and lead-time offset settings that reschedule/cancel active reminders.
- **Side-Effect Monitoring:** Record, edit, delete, and review side effects linked to the pet and medication with severity levels (`Mild`, `Moderate`, `Severe`) and medical disclaimer.
- **History, Search & Filtering:** Search across pets, medications, dose logs, side effects, and notes with pet, medication, dose status, severity, and date-range filters plus summary counts.
- **Veterinarians:** Add, edit, delete, and associate veterinarian/clinic contacts with pets.
- **PDF Reports & Sharing:** Multi-section A4 PDF report generation (`pdf` + `printing`) covering pet profiles, vet contacts, medication schedules, dose history, side effects, and disclaimer, with in-app preview, print, and share.

## Local Setup & Commands

Run all commands from `Source-Code/`:

```powershell
flutter pub get
dart format .
flutter analyze
flutter test
```

### Running the App

```powershell
# Chrome (web preview)
flutter run -d chrome --web-port=8080

# Android (requires Android SDK + connected device/emulator)
flutter run

# Build Android Release APK / App Bundle
flutter build apk --release
flutter build appbundle --release
```

## Storage & Architecture

- **Database (`sqflite` v8, `pawpulse.db`):** `users`, `pets`, `medications`, `dose_records`, `side_effects`, `veterinarians` with foreign-key cascading and user-scoped queries.
- **Preferences (`shared_preferences`):** Onboarding flag, selected dashboard pet per user, reminder enable/lead-time preferences, theme mode, and active session ID.
- **Project Layout:** `lib/models/`, `lib/services/`, `lib/screens/`, `lib/theme/`, `lib/widgets/`.

## Verification Completed

- `flutter pub get` - dependencies resolved.
- `dart format .` - all 43 Dart files formatted.
- `flutter analyze` - **No issues found**.
- `flutter test` - **10/10 tests passed** (navigation, onboarding, branding/theme, medication labels & low stock, preferences, disclaimer, PDF generation).
- `flutter build apk --debug` - attempted; blocked by missing Android SDK on this machine (see below).

## Known Environment Limitations

- On this machine, **Android SDK** and **Visual Studio C++ build tools** are not installed (`flutter doctor`), so Android APK/AAB release builds and native Windows desktop builds cannot run here yet.
- Local notifications (`flutter_local_notifications`) and `dart:io` image paths are mobile-only; web skips notification scheduling and local file thumbnails safely.
- **Important:** `sqflite` is native to Android/iOS/macOS; web execution requires `sqflite_common_ffi_web` worker assets (`sqlite3.wasm` / `sqflite_sw.js`) if full database CRUD is used in Chrome.
