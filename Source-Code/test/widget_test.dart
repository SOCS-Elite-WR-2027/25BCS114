import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pawpulse/main.dart';
import 'package:pawpulse/screens/main_shell.dart';
import 'package:pawpulse/theme/paw_pulse_colors.dart';
import 'package:pawpulse/theme/paw_pulse_theme.dart';
import 'package:pawpulse/widgets/paw_pulse_logo.dart';

void main() {
  testWidgets('App launches into main navigation shell', (WidgetTester tester) async {
    await tester.pumpWidget(const PawPulseApp());

    expect(find.byType(MainShell), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('My Pets'), findsOneWidget);
    expect(find.text('Medications'), findsWidgets);
    expect(find.text('History'), findsWidgets);
    expect(find.text('Profile'), findsWidgets);
  });

  testWidgets('Bottom navigation switches sections', (WidgetTester tester) async {
    await tester.pumpWidget(const PawPulseApp());

    await tester.tap(find.text('My Pets'));
    await tester.pumpAndSettle();
    expect(find.text('No pets yet'), findsOneWidget);

    await tester.tap(find.text('Medications'));
    await tester.pumpAndSettle();
    expect(find.text('No medications yet'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('No history yet'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('PawPulse account'), findsOneWidget);
  });

  testWidgets('PawPulse branding and soft teal theme are applied', (WidgetTester tester) async {
    await tester.pumpWidget(const PawPulseApp());

    final theme = Theme.of(tester.element(find.byType(Scaffold).first));
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, PawPulseColors.teal);
    expect(theme.scaffoldBackgroundColor, PawPulseColors.background);
    expect(find.byType(PawPulseLogo), findsOneWidget);
  });

  test('PawPulse dark theme keeps the teal identity', () {
    expect(PawPulseTheme.dark.brightness, Brightness.dark);
    expect(PawPulseTheme.dark.colorScheme.primary, PawPulseColors.mint);
    expect(PawPulseTheme.light.colorScheme.primaryContainer, PawPulseColors.tealSoft);
  });
}

