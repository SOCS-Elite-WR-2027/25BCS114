import 'package:material_ui/material_ui.dart';

import '../services/dose_log_service.dart';
import '../widgets/paw_pulse_components.dart';

/// Medication history and reports.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _service = DoseLogService();
  late Future<List<Map<String, Object?>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.getRecentLogs(limit: 100);
  }

  Future<void> _refresh() async {
    setState(() => _future = _service.getRecentLogs(limit: 100));
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: FutureBuilder<List<Map<String, Object?>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final logs = snapshot.data ?? const [];
          if (logs.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                PawPulseCard(
                  icon: Icons.history_rounded,
                  title: 'No history yet',
                  subtitle: 'Given, missed, and skipped records will appear here',
                  child: Text('Once you log doses, you can review medication history for each pet.'),
                ),
              ],
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: logs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final row = logs[index];
                final pet = (row['pet_name'] as String?) ?? 'Pet';
                final med = (row['medication_name'] as String?) ?? 'Medication';
                final status = (row['status'] as String?) ?? 'unknown';
                final date = (row['scheduled_date'] as String?) ?? '';
                final time = (row['scheduled_time'] as String?) ?? '';
                final notes = (row['notes'] as String?) ?? '';
                final icon = status == 'given'
                    ? Icons.check_circle_rounded
                    : status == 'missed'
                        ? Icons.error_rounded
                        : Icons.remove_circle_outline_rounded;
                final color = status == 'given' ? Colors.green : status == 'missed' ? scheme.error : Colors.orange;
                return Card(
                  child: ListTile(
                    leading: Icon(icon, color: color),
                    title: Text('$pet • $med'),
                    subtitle: Text([
                      '${status[0].toUpperCase()}${status.substring(1)} • $date $time',
                      if (notes.trim().isNotEmpty) 'Note: $notes',
                    ].join('\n')),
                    isThreeLine: notes.trim().isNotEmpty,
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
