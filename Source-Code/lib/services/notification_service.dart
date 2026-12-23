import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/medication.dart';
import '../models/pet.dart';
import 'app_preferences.dart';
import 'db_service.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'pawpulse_med_reminders';
  static const _channelName = 'Medication reminders';
  static const _channelDesc = 'Reminders for your pet medications';

  Future<void> init() async {
    if (_initialized) return;
    if (kIsWeb) {
      _initialized = true;
      return;
    }
    tz.initializeTimeZones();
    try {
      final dynamic localName = await FlutterTimezone.getLocalTimezone();
      final name = localName is String ? localName : localName.toString();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    await init();
    if (kIsWeb) return false;
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final granted = await androidPlugin?.requestNotificationsPermission();
    return granted ?? true;
  }

  Future<bool> areNotificationsEnabled() async {
    await init();
    if (kIsWeb) return false;
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final enabled = await androidPlugin?.areNotificationsEnabled();
    return enabled ?? true;
  }

  Future<void> scheduleForMedication(Medication medication, {Pet? pet}) async {
    await init();
    if (kIsWeb || medication.id == null) return;
    await cancelForMedication(medication.id!);
    if (medication.status != 'active') return;

    final prefs = await AppPreferences.load();
    if (!prefs.remindersEnabled) return;
    final leadMinutes = prefs.reminderLeadMinutes;

    final now = tz.TZDateTime.now(tz.local);
    final start = DateTime.tryParse(medication.startDate);
    if (start == null) return;
    final end = medication.endDate == null
        ? null
        : DateTime.tryParse(medication.endDate!);
    final times = medication.scheduleTimes;
    if (times.isEmpty) return;
    final days = medication.scheduleDays
        .map(_weekdayFromShort)
        .whereType<int>()
        .toSet();

    final petName = pet?.name ?? 'your pet';
    final body = '$petName: ${medication.name} (${medication.dosageLabel})';

    // Schedule next 30 days worth of occurrences (bounded) to avoid infinite scheduling.
    for (var dayOffset = 0; dayOffset < 30; dayOffset++) {
      final date = DateTime(
        start.year,
        start.month,
        start.day,
      ).add(Duration(days: dayOffset));
      if (date.isBefore(DateTime(now.year, now.month, now.day))) continue;
      if (end != null && date.isAfter(DateTime(end.year, end.month, end.day))) {
        continue;
      }

      final weekdayOk = switch (medication.frequencyType) {
        'weekly' || 'custom' => days.contains(date.weekday),
        _ => true,
      };
      if (!weekdayOk) continue;

      for (var i = 0; i < times.length; i++) {
        final parts = times[i].split(':');
        if (parts.length != 2) continue;
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        if (hour == null || minute == null) continue;
        final scheduled = tz.TZDateTime(
          tz.local,
          date.year,
          date.month,
          date.day,
          hour,
          minute,
        ).subtract(Duration(minutes: leadMinutes));
        if (!scheduled.isAfter(now)) continue;
        final id = _notificationId(medication.id!, dayOffset, i);
        await _plugin.zonedSchedule(
          id: id,
          title: 'PawPulse medication reminder',
          body: leadMinutes > 0 ? '$body (in $leadMinutes min)' : body,
          scheduledDate: scheduled,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _channelId,
              _channelName,
              channelDescription: _channelDesc,
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    }
  }

  Future<void> cancelForMedication(int medicationId) async {
    await init();
    // Cancel the bounded set of IDs used by scheduleForMedication.
    for (var dayOffset = 0; dayOffset < 30; dayOffset++) {
      for (var i = 0; i < 10; i++) {
        await _plugin.cancel(id: _notificationId(medicationId, dayOffset, i));
      }
    }
  }

  Future<void> cancelAll() async {
    await init();
    if (kIsWeb) return;
    await _plugin.cancelAll();
  }

  Future<void> rescheduleAllActiveMedications() async {
    await init();
    if (kIsWeb) return;
    final prefs = await AppPreferences.load();
    // Clear existing scheduled reminders, then reschedule based on current settings.
    await cancelAll();
    if (!prefs.remindersEnabled) return;

    final db = await DbService.instance.database;
    final rows = await db.rawQuery('''
      SELECT m.*, p.name AS pet_name
      FROM medications m
      LEFT JOIN pets p ON p.id = m.pet_id
      WHERE (m.status IS NULL OR m.status = 'active')
    ''');
    for (final row in rows) {
      final med = Medication.fromMap(row);
      final petName = row['pet_name'] as String?;
      final pet = petName == null
          ? null
          : Pet(
              id: med.petId,
              userId: med.userId,
              name: petName,
              type: '',
              breed: '',
              gender: '',
              createdAt: '',
            );
      await scheduleForMedication(med, pet: pet);
    }
  }

  int _notificationId(int medId, int dayOffset, int timeIndex) {
    // Stable, bounded positive int.
    return (medId % 100000) * 1000 + (dayOffset % 100) * 10 + (timeIndex % 10);
  }

  int? _weekdayFromShort(String day) {
    switch (day) {
      case 'Mon':
        return DateTime.monday;
      case 'Tue':
        return DateTime.tuesday;
      case 'Wed':
        return DateTime.wednesday;
      case 'Thu':
        return DateTime.thursday;
      case 'Fri':
        return DateTime.friday;
      case 'Sat':
        return DateTime.saturday;
      case 'Sun':
        return DateTime.sunday;
    }
    return null;
  }
}
