import 'package:material_ui/material_ui.dart';

import 'screens/main_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/app_preferences.dart';
import 'services/notification_service.dart';
import 'theme/paw_pulse_theme.dart';

/// Global theme mode notifier synced with AppPreferences.
final ValueNotifier<ThemeMode> pawPulseThemeMode = ValueNotifier<ThemeMode>(
  ThemeMode.system,
);

ThemeMode themeModeFromKey(String key) => switch (key) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

String themeModeToKey(ThemeMode mode) => switch (mode) {
  ThemeMode.light => 'light',
  ThemeMode.dark => 'dark',
  ThemeMode.system => 'system',
};

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await AppPreferences.load();
  pawPulseThemeMode.value = themeModeFromKey(prefs.themeMode);
  await NotificationService.instance.init();
  runApp(PawPulseApp(showOnboarding: !prefs.onboardingComplete, prefs: prefs));
}

/// Root PawPulse application.
class PawPulseApp extends StatelessWidget {
  const PawPulseApp({super.key, this.showOnboarding = false, this.prefs});

  final bool showOnboarding;
  final AppPreferences? prefs;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: pawPulseThemeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'PawPulse',
          debugShowCheckedModeBanner: false,
          theme: PawPulseTheme.light,
          darkTheme: PawPulseTheme.dark,
          themeMode: mode,
          home: showOnboarding && prefs != null
              ? OnboardingScreen(prefs: prefs!)
              : const MainShell(),
        );
      },
    );
  }
}
