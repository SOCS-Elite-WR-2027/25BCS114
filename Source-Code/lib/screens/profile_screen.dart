import 'package:material_ui/material_ui.dart';

import '../widgets/paw_pulse_components.dart';

/// User profile and app settings entry point.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PawPulseCard(
            icon: Icons.person_rounded,
            title: 'PawPulse account',
            subtitle: 'Sign in to keep your pet records safe',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Profile, authentication, and settings will be completed in upcoming steps.'),
                const SizedBox(height: 12),
                PawPulsePrimaryButton(
                  label: 'Sign in / Sign up',
                  icon: Icons.login_rounded,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Authentication will be available in an upcoming step.')),
                    );
                  },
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
