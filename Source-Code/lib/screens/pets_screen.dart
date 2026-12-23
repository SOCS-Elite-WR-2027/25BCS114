import 'package:material_ui/material_ui.dart';

import '../widgets/paw_pulse_components.dart';

/// Pet list and management entry point.
class PetsScreen extends StatelessWidget {
  const PetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Pets')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PawPulseCard(
            icon: Icons.pets_rounded,
            title: 'No pets yet',
            subtitle: 'Add your first pet to get started',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pet profiles help you track medications, schedules, and health history for each companion.',
                ),
                const SizedBox(height: 12),
                PawPulsePrimaryButton(
                  label: 'Add a pet',
                  icon: Icons.add_rounded,
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Pet registration will be available in the next step.')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-pet-fab',
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pet registration will be available in the next step.')),
          );
        },
        tooltip: 'Add pet',
        child: const Icon(Icons.add),
      ),
    );
  }
}
