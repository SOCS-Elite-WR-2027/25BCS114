import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pawpulse/main.dart';
import 'package:pawpulse/models/medication.dart';
import 'package:pawpulse/models/pet.dart';
import 'package:pawpulse/models/side_effect.dart';
import 'package:pawpulse/models/veterinarian.dart';
import 'package:pawpulse/screens/main_shell.dart';
import 'package:pawpulse/screens/onboarding_screen.dart';
import 'package:pawpulse/services/app_preferences.dart';
import 'package:pawpulse/services/report_service.dart';
import 'package:pawpulse/services/side_effect_service.dart';
import 'package:pawpulse/theme/paw_pulse_colors.dart';
import 'package:pawpulse/theme/paw_pulse_theme.dart';
import 'package:pawpulse/widgets/paw_pulse_logo.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    pawPulseThemeMode.value = ThemeMode.system;
  });

  testWidgets('App launches into main navigation shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PawPulseApp());

    expect(find.byType(MainShell), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('My Pets'), findsOneWidget);
    expect(find.text('Medications'), findsWidgets);
    expect(find.text('History'), findsWidgets);
    expect(find.text('Profile'), findsWidgets);
  });

  testWidgets('Onboarding shows and Get Started completes to shell', (
    WidgetTester tester,
  ) async {
    final prefs = await AppPreferences.load();
    await tester.pumpWidget(PawPulseApp(showOnboarding: true, prefs: prefs));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text('Care for every pet'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Never miss a dose'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Track health history'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(MainShell), findsOneWidget);
    expect(prefs.onboardingComplete, isTrue);
  });

  testWidgets('Onboarding Skip completes and opens shell', (
    WidgetTester tester,
  ) async {
    final prefs = await AppPreferences.load();
    await tester.pumpWidget(PawPulseApp(showOnboarding: true, prefs: prefs));

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(MainShell), findsOneWidget);
    expect(prefs.onboardingComplete, isTrue);
  });

  testWidgets('Bottom navigation switches sections', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PawPulseApp());

    await tester.tap(find.text('My Pets'));
    await tester.pumpAndSettle();
    expect(find.text('No pets yet'), findsOneWidget);

    await tester.tap(find.text('Medications'));
    await tester.pumpAndSettle();
    expect(find.text('No medications yet'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pump(); // HistoryScreen loads from local DB; in tests it may error without sqflite.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('History'), findsWidgets);

    await tester.tap(find.text('Profile'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Profile'), findsWidgets);
  });

  testWidgets('PawPulse branding and soft teal theme are applied', (
    WidgetTester tester,
  ) async {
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
    expect(
      PawPulseTheme.light.colorScheme.primaryContainer,
      PawPulseColors.tealSoft,
    );
  });

  test('Medication labels and low-stock detection are accurate', () {
    const med = Medication(
      id: 1,
      userId: 1,
      petId: 1,
      name: 'Amoxicillin',
      category: 'Antibiotic',
      dosage: 250,
      dosageUnit: 'mg',
      administrationMethod: 'Oral',
      startDate: '2026-12-01',
      frequency: 'Twice daily',
      frequencyType: 'multiple_daily',
      scheduleTimes: ['08:00', '20:00'],
      totalQuantity: 14,
      remainingQuantity: 3,
      lowStockThreshold: 4,
      createdAt: '2026-12-01T08:00:00',
    );
    expect(med.dosageLabel, '250 mg');
    expect(med.scheduleSummary, 'Daily at 08:00, 20:00');
    expect(med.isLowStock, isTrue);
    expect(med.inventoryLabel, '3 / 14 left');
  });

  test('Theme mode preference persists via AppPreferences', () async {
    final prefs = await AppPreferences.load();
    expect(prefs.themeMode, 'system');
    await prefs.setThemeMode('dark');
    expect(prefs.themeMode, 'dark');
    expect(themeModeFromKey('dark'), ThemeMode.dark);
    expect(themeModeFromKey('light'), ThemeMode.light);
    expect(themeModeToKey(ThemeMode.system), 'system');
  });

  test('Side-effect disclaimer matches required medical warning', () {
    expect(
      SideEffectService.disclaimer,
      'PawPulse does not diagnose medical conditions or replace veterinary advice. '
      'Contact a veterinarian immediately if your pet experiences concerning or serious symptoms.',
    );
  });

  test('ReportService generates a valid PDF document', () async {
    final service = ReportService();
    final data = MedicationReportData(
      generatedAt: DateTime(2026, 12, 23, 14, 0),
      pets: const [
        Pet(
          id: 1,
          userId: 1,
          name: 'Milo',
          type: 'Dog',
          breed: 'Beagle',
          gender: 'Male',
          weightKg: 11.5,
          allergies: 'None',
          createdAt: '2026-12-01T08:00:00',
        ),
      ],
      medications: const [
        Medication(
          id: 1,
          userId: 1,
          petId: 1,
          name: 'Carprofen',
          category: 'Pain relief',
          dosage: 25,
          dosageUnit: 'mg',
          administrationMethod: 'Oral',
          startDate: '2026-12-20',
          frequency: 'Once daily',
          frequencyType: 'once_daily',
          scheduleTimes: ['09:00'],
          totalQuantity: 10,
          remainingQuantity: 8,
          lowStockThreshold: 3,
          createdAt: '2026-12-20T08:00:00',
        ),
      ],
      logs: const [
        {
          'scheduled_date': '2026-12-22',
          'scheduled_time': '09:00',
          'pet_name': 'Milo',
          'medication_name': 'Carprofen',
          'status': 'given',
          'notes': 'Given with breakfast',
        },
      ],
      sideEffects: const [
        SideEffect(
          id: 1,
          userId: 1,
          petId: 1,
          medicationId: 1,
          symptoms: 'Mild drowsiness',
          observedAt: '2026-12-22T11:30:00',
          severity: 'Mild',
          petName: 'Milo',
          medicationName: 'Carprofen',
        ),
      ],
      veterinarians: const [
        Veterinarian(
          id: 1,
          userId: 1,
          petId: 1,
          name: 'Dr. Patel',
          clinicName: 'City Paws Clinic',
          phone: '555-0100',
          email: 'clinic@example.com',
          createdAt: '2026-12-01T08:00:00',
        ),
      ],
    );

    final bytes = await service.buildPdf(data);
    expect(bytes.length, greaterThan(500));
    expect(utf8.decode(bytes.sublist(0, 5)), '%PDF-');
  });
}
