# PawPulse — Source-Code/

The PawPulse Flutter application lives here. All `flutter` commands run from this folder.
The Common Template counter demo and Material theme are kept as the starting point.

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

