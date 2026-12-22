# PawPulse — Source-Code/

The PawPulse Flutter application lives here. All `flutter` commands run from this folder.
The Common Template counter demo is preserved; PawPulse uses a Material 3 visual identity built on `material_ui`.

## Visual identity

- `lib/theme/paw_pulse_colors.dart` — soft teal, white, light surface and coral accent tokens.
- `lib/theme/paw_pulse_styles.dart` — shared radii, spacing, shadows and typography helpers.
- `lib/theme/paw_pulse_theme.dart` — `PawPulseTheme.light` and `PawPulseTheme.dark` (Material 3).
- `lib/widgets/paw_pulse_logo.dart` — paw-inspired mark and wordmark drawn with simple UI elements.
- `lib/widgets/paw_pulse_components.dart` — reusable cards, pill buttons, icon badges and care tiles.

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

