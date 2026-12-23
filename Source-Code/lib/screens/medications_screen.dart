import 'package:material_ui/material_ui.dart';

import '../widgets/paw_pulse_components.dart';

/// Medication list and management entry point.
class MedicationsScreen extends StatelessWidget {
  const MedicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Medications')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PawPulseCard(
            icon: Icons.medication_rounded,
            title: 'No medications yet',
            subtitle: 'Add a medication to schedule reminders',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Track medicine names, dosages, schedules, and refill status for every pet.',
                ),
                const SizedBox(height: 12),
                PawPulsePrimaryButton(
                  label: 'Add medication',
                  icon: Icons.add_rounded,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Medication setup will be available in an upcoming step.')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-medication-fab',
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Medication setup will be available in an upcoming step.')),
          );
        },
        tooltip: 'Add medication',
        child: const Icon(Icons.add),
      ),
    );
  }
}
