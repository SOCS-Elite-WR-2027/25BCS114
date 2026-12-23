import 'package:material_ui/material_ui.dart';

import '../services/app_preferences.dart';
import '../services/notification_service.dart';
import '../widgets/paw_pulse_components.dart';

class ReminderSettingsScreen extends StatefulWidget {
  const ReminderSettingsScreen({super.key});

  @override
  State<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends State<ReminderSettingsScreen> {
  bool _loading = true;
  bool _saving = false;
  bool _enabled = true;
  int _leadMinutes = 0;
  bool? _permissionGranted;

  static const _leadOptions = <int>[0, 5, 10, 15, 30, 60];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await AppPreferences.load();
    final permission = await NotificationService.instance
        .areNotificationsEnabled();
    if (!mounted) return;
    setState(() {
      _enabled = prefs.remindersEnabled;
      _leadMinutes = prefs.reminderLeadMinutes;
      _permissionGranted = permission;
      _loading = false;
    });
  }

  Future<void> _requestPermission() async {
    final granted = await NotificationService.instance.requestPermission();
    if (!mounted) return;
    setState(() => _permissionGranted = granted);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          granted
              ? 'Notification permission granted.'
              : 'Notification permission not granted.',
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final prefs = await AppPreferences.load();
      await prefs.setRemindersEnabled(_enabled);
      await prefs.setReminderLeadMinutes(_leadMinutes);
      await NotificationService.instance.rescheduleAllActiveMedications();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reminder settings saved.')));
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save settings: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _leadLabel(int minutes) {
    if (minutes == 0) return 'At dose time';
    if (minutes == 60) return '1 hour before';
    return '$minutes minutes before';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reminder settings')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PawPulseCard(
                  icon: Icons.notifications_active_outlined,
                  title: 'Medication reminders',
                  subtitle: 'Control how PawPulse notifies you',
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Enable reminders'),
                        subtitle: const Text(
                          'Turn medication reminder notifications on or off',
                        ),
                        value: _enabled,
                        onChanged: (v) => setState(() => _enabled = v),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        initialValue: _leadMinutes,
                        decoration: const InputDecoration(
                          labelText: 'Reminder timing',
                          prefixIcon: Icon(Icons.schedule_outlined),
                        ),
                        items: _leadOptions
                            .map(
                              (m) => DropdownMenuItem<int>(
                                value: m,
                                child: Text(_leadLabel(m)),
                              ),
                            )
                            .toList(),
                        onChanged: _enabled
                            ? (v) => setState(() => _leadMinutes = v ?? 0)
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Timing applies when schedules are rescheduled (including when you save these settings).',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PawPulseCard(
                  icon: Icons.security_outlined,
                  title: 'Notification permission',
                  subtitle: 'Required for reminders on Android',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _permissionGranted == null
                            ? 'Permission status: unknown'
                            : _permissionGranted == true
                            ? 'Permission status: allowed'
                            : 'Permission status: not allowed',
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _requestPermission,
                        icon: const Icon(Icons.notifications_outlined),
                        label: const Text('Request / check permission'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_saving ? 'Saving...' : 'Save settings'),
                ),
              ],
            ),
    );
  }
}
