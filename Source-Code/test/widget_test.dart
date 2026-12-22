// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pawpulse/main.dart';
import 'package:pawpulse/theme/paw_pulse_colors.dart';
import 'package:pawpulse/theme/paw_pulse_theme.dart';
import 'package:pawpulse/widgets/paw_pulse_logo.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that our counter starts at 0.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap the '+' icon and trigger a frame.
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify that our counter has incremented.
    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('PawPulse branding and soft teal theme are applied', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, PawPulseColors.teal);
    expect(theme.scaffoldBackgroundColor, PawPulseColors.background);
    expect(find.byType(PawPulseLogo), findsWidgets);
    expect(find.text('Paw'), findsWidgets);
    expect(find.text('Pulse'), findsWidgets);
  });

  testWidgets('PawPulse dark theme keeps the teal identity', (WidgetTester tester) async {
    expect(PawPulseTheme.dark.brightness, Brightness.dark);
    expect(PawPulseTheme.dark.colorScheme.primary, PawPulseColors.mint);
    expect(PawPulseTheme.light.colorScheme.primaryContainer, PawPulseColors.tealSoft);

    await tester.pumpWidget(
      MaterialApp(
        theme: PawPulseTheme.light,
        darkTheme: PawPulseTheme.dark,
        home: const MyHomePage(title: 'PawPulse Home Page'),
      ),
    );
    expect(find.byType(PawPulseLogo), findsWidgets);
  });
}
