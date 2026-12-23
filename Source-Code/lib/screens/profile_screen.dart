import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'reminder_settings_screen.dart';

/// User profile and app settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AppUser? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await AuthService.instance.getCurrentUser();
    if (!mounted) return;
    setState(() {
      _user = user;
      _loading = false;
    });
  }

  Future<void> _openLogin() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => LoginScreen(onAuthSuccess: _load)));
    await _load();
  }

  Future<void> _openRegister() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => RegisterScreen(onAuthSuccess: _load)));
    await _load();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You can log back in to access your account on this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Log out')),
        ],
      ),
    );
    if (confirm != true) return;
    await AuthService.instance.logout();
    if (!mounted) return;
    setState(() => _user = null);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logged out.')));
  }

  @override
  Widget build(BuildContext context) {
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
                        const Text('Create an account or log in to manage your profile on this device.'),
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
                                icon: const Icon(Icons.person_add_alt_1_rounded),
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
                        Text('Signed in on this device.'),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _logout,
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Log out'),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                PawPulseCard(
                  icon: Icons.notifications_active_outlined,
                  title: 'Reminder settings',
                  subtitle: 'Manage medication notifications',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Enable or disable reminders, adjust reminder timing, and manage notification permission.'),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const ReminderSettingsScreen()),
                          );
                        },
                        icon: const Icon(Icons.tune_rounded),
                        label: const Text('Open reminder settings'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const PawPulseCard(
                  icon: Icons.info_outline_rounded,
                  title: 'About PawPulse',
                  subtitle: 'Pet medicine reminders made simple',
                  child: Text(
                    'PawPulse helps pet owners manage medicines, schedules, dose history, side effects, and vet records. It does not replace veterinary advice.',
                  ),
                ),
              ],
            ),
    );
  }
}

