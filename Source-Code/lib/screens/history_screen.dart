import 'package:material_ui/material_ui.dart';

import '../widgets/paw_pulse_components.dart';

/// Medication history and reports.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          PawPulseCard(
            icon: Icons.history_rounded,
            title: 'No history yet',
            subtitle: 'Given, missed, and side-effect records will appear here',
            child: Text(
              'Once you start tracking doses, you can review medication history and share reports with your veterinarian.',
            ),
          ),
        ],
      ),
    );
  }
}
