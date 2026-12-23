import 'package:material_ui/material_ui.dart';

import 'screens/main_shell.dart';
import 'theme/paw_pulse_theme.dart';

void main() {
  runApp(const PawPulseApp());
}

/// Root PawPulse application.
class PawPulseApp extends StatelessWidget {
  const PawPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PawPulse',
      debugShowCheckedModeBanner: false,
      theme: PawPulseTheme.light,
      darkTheme: PawPulseTheme.dark,
      themeMode: ThemeMode.system,
      home: const MainShell(),
    );
  }
}

