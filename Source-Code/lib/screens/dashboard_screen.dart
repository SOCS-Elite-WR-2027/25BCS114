import 'package:material_ui/material_ui.dart';

import '../widgets/paw_pulse_components.dart';
import '../widgets/paw_pulse_logo.dart';

/// Dashboard overview for PawPulse.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, this.onNavigate});

  final ValueChanged<int>? onNavigate;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const PawPulseLogo(size: 30, tagline: 'Pet care companion'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Welcome to PawPulse',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Your pet medication care hub. Add a pet and medication to see today\'s schedule here.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 20),
          const PawPulseSectionHeader(title: 'At a glance'),
          const SizedBox(height: 12),
          const Row(
            children: [
              Expanded(
                child: PawPulseCareTile(
                  icon: Icons.pets_rounded,
                  label: 'Pets',
                  value: '0',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: PawPulseCareTile(
                  icon: Icons.medication_rounded,
                  label: 'Active meds',
                  value: '0',
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: PawPulseCareTile(
                  icon: Icons.alarm_rounded,
                  label: 'Due today',
                  value: '0',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          PawPulseCard(
            icon: Icons.today_rounded,
            title: 'Today\'s schedule',
            subtitle: 'No medications scheduled yet',
            child: Text(
              'When you add medications, upcoming doses will appear here with quick actions.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 16),
          PawPulseCard(
            icon: Icons.notifications_active_outlined,
            title: 'Reminders',
            subtitle: 'Stay on track',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Reminders will be available after you add a medication schedule.'),
                const SizedBox(height: 12),
                PawPulsePrimaryButton(
                  label: 'Go to Medications',
                  icon: Icons.medication_outlined,
                  onPressed: () => onNavigate?.call(2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PawPulseCard(
            icon: Icons.favorite_rounded,
            title: 'Quick actions',
            subtitle: 'Common tasks',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => onNavigate?.call(1),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add pet'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => onNavigate?.call(2),
                  icon: const Icon(Icons.add_alarm_rounded),
                  label: const Text('Add medication'),
                ),
                FilledButton.tonalIcon(
                  onPressed: () => onNavigate?.call(3),
                  icon: const Icon(Icons.history_rounded),
                  label: const Text('View history'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
