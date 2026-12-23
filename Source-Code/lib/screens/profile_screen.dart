import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../main.dart';
import '../models/app_user.dart';
import '../services/app_preferences.dart';
import '../services/auth_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'reminder_settings_screen.dart';
import 'report_screen.dart';
import 'veterinarians_screen.dart';

/// User profile, veterinarian contacts, reports, and app settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AppUser? _user;
  ThemeMode _themeMode = pawPulseThemeMode.value;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await AuthService.instance.getCurrentUser();
    final prefs = await AppPreferences.load();
    final mode = themeModeFromKey(prefs.themeMode);
    pawPulseThemeMode.value = mode;
    if (!mounted) return;
    setState(() {
      _user = user;
      _themeMode = mode;
      _loading = false;
    });
  }

  Future<void> _setThemeMode(ThemeMode mode) async {
    final prefs = await AppPreferences.load();
    await prefs.setThemeMode(themeModeToKey(mode));
    pawPulseThemeMode.value = mode;
    if (!mounted) return;
    setState(() => _themeMode = mode);
  }

  Future<void> _openLogin() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => LoginScreen(onAuthSuccess: _load)),
    );
    await _load();
  }

  Future<void> _openRegister() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RegisterScreen(onAuthSuccess: _load)),
    );
    await _load();
  }

  Future<void> _editProfile() async {
    final user = _user;
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.name);
    String? photoPath = user.photoPath;
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Edit profile'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!kIsWeb) ...[
                  CircleAvatar(
                    radius: 32,
                    backgroundImage:
                        (photoPath != null &&
                            photoPath!.isNotEmpty &&
                            File(photoPath!).existsSync())
                        ? FileImage(File(photoPath!))
                        : null,
                    child:
                        (photoPath == null ||
                            photoPath!.isEmpty ||
                            !File(photoPath!).existsSync())
                        ? const Icon(Icons.person_rounded, size: 32)
                        : null,
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      try {
                        final picked = await ImagePicker().pickImage(
                          source: ImageSource.gallery,
                        );
                        if (picked != null) {
                          setDialogState(() => photoPath = picked.path);
                        }
                      } catch (_) {
                        if (!ctx.mounted) return;
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Could not pick image on this device.',
                            ),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(
                      photoPath == null || photoPath!.isEmpty
                          ? 'Add photo'
                          : 'Change photo',
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Display name *',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Name is required.'
                      : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx, true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != true) return;
    try {
      final updated = await AuthService.instance.updateProfile(
        name: nameCtrl.text,
        photoPath: photoPath,
      );
      if (!mounted) return;
      setState(() => _user = updated);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Profile updated.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update profile: $e')));
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You can log back in to access your account on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await AuthService.instance.logout();
    if (!mounted) return;
    setState(() => _user = null);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Logged out.')));
  }

  bool _hasLocalPhoto(String? path) =>
      !kIsWeb && path != null && path.isNotEmpty && File(path).existsSync();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (_user == null) ...[
                  PawPulseCard(
                    icon: Icons.person_rounded,
                    title: 'PawPulse account',
                    subtitle: 'Sign in to keep your pet records safe',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Create an account or log in to manage your pets, medications, and reports on this device.',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _openLogin,
                                icon: const Icon(Icons.login_rounded),
                                label: const Text('Log in'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _openRegister,
                                icon: const Icon(
                                  Icons.person_add_alt_1_rounded,
                                ),
                                label: const Text('Sign up'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  PawPulseCard(
                    icon: Icons.account_circle_rounded,
                    title: _user!.name,
                    subtitle: _user!.email,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: scheme.primaryContainer,
                              backgroundImage: _hasLocalPhoto(_user!.photoPath)
                                  ? FileImage(File(_user!.photoPath!))
                                  : null,
                              child: !_hasLocalPhoto(_user!.photoPath)
                                  ? Icon(
                                      Icons.person_rounded,
                                      color: scheme.primary,
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text('Signed in locally on this device.'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.tonalIcon(
                              onPressed: _editProfile,
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Edit profile'),
                            ),
                            OutlinedButton.icon(
                              onPressed: _logout,
                              icon: const Icon(Icons.logout_rounded),
                              label: const Text('Log out'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                PawPulseCard(
                  icon: Icons.local_hospital_outlined,
                  title: 'Veterinarians & Reports',
                  subtitle: 'Clinic contacts and shareable PDF records',
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.local_hospital_rounded),
                        title: const Text('Manage veterinarians'),
                        subtitle: const Text(
                          'Add, edit, or link vet clinics to your pets',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const VeterinariansScreen(),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.picture_as_pdf_outlined),
                        title: const Text('Medication PDF report'),
                        subtitle: const Text(
                          'Preview and share records with your vet',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ReportScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PawPulseCard(
                  icon: Icons.notifications_active_outlined,
                  title: 'Reminder settings',
                  subtitle: 'Manage medication notifications',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Enable or disable reminders, adjust reminder timing, and manage notification permission.',
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ReminderSettingsScreen(),
                          ),
                        ),
                        icon: const Icon(Icons.tune_rounded),
                        label: const Text('Open reminder settings'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PawPulseCard(
                  icon: Icons.palette_outlined,
                  title: 'Appearance',
                  subtitle: 'Choose your preferred theme',
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_rounded),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_rounded),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_rounded),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {_themeMode},
                    onSelectionChanged: (set) => _setThemeMode(set.first),
                  ),
                ),
                const SizedBox(height: 16),
                const PawPulseCard(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy & Data',
                  subtitle: 'Offline-first local storage',
                  child: Text(
                    'Your account, pets, medications, dose records, side effects, and veterinarian contacts are stored locally on this device. '
                    'Passwords are salted and SHA-256 hashed. Data is never uploaded unless you explicitly share a PDF report.',
                  ),
                ),
                const SizedBox(height: 16),
                const PawPulseCard(
                  icon: Icons.info_outline_rounded,
                  title: 'About PawPulse',
                  subtitle:
                      'Version 1.0.0 • Pet medicine reminders made simple',
                  child: Text(
                    'PawPulse helps pet owners manage medicines, schedules, dose history, side effects, and vet records. '
                    'It does not diagnose medical conditions or replace veterinary advice.',
                  ),
                ),
              ],
            ),
    );
  }
}
