import 'package:material_ui/material_ui.dart';

import '../models/side_effect.dart';
import '../services/dose_log_service.dart';
import '../services/side_effect_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'add_side_effect_screen.dart';

/// Medication history and reports.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _service = DoseLogService();
  final _sideEffectService = SideEffectService();
  late Future<_HistoryData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HistoryData> _load() async {
    final logs = await _service.getRecentLogs(limit: 100);
    final sideEffects = await _sideEffectService.getRecent(limit: 100);
    return _HistoryData(logs: logs, sideEffects: sideEffects);
  }

  Future<void> _editSideEffect(SideEffect effect) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddSideEffectScreen(sideEffect: effect)),
    );
    if (saved == true) await _refresh();
  }

  Future<void> _deleteSideEffect(SideEffect effect) async {
    if (effect.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete side effect?'),
        content: const Text('Remove this side effect record? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await _sideEffectService.deleteSideEffect(effect.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Side effect deleted.')));
    await _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: FutureBuilder<_HistoryData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data ?? const _HistoryData(logs: [], sideEffects: []);
          final logs = data.logs;
          final sideEffects = data.sideEffects;
          if (logs.isEmpty && sideEffects.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                PawPulseCard(
                  icon: Icons.history_rounded,
                  title: 'No history yet',
                  subtitle: 'Dose records and side effects will appear here',
                  child: Text('Once you log doses or record side effects, you can review medication history for each pet.'),
                ),
              ],
            );
          }
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const PawPulseSectionHeader(title: 'Dose history'),
                const SizedBox(height: 8),
                if (logs.isEmpty)
                  const PawPulseCard(
                    icon: Icons.history_rounded,
                    title: 'No dose records yet',
                    subtitle: 'Given, missed, and skipped doses will appear here',
                    child: Text('Dose logs will show here after you log medications.'),
                  )
                else
                  ...logs.map((row) {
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
                      margin: const EdgeInsets.only(bottom: 10),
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
                  }),
                const SizedBox(height: 12),
                const PawPulseSectionHeader(title: 'Side effects'),
                const SizedBox(height: 8),
                Card(
                  color: scheme.tertiaryContainer,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(SideEffectService.disclaimer),
                  ),
                ),
                const SizedBox(height: 10),
                if (sideEffects.isEmpty)
                  const PawPulseCard(
                    icon: Icons.sick_outlined,
                    title: 'No side effects recorded',
                    subtitle: 'Side effect records will appear here',
                    child: Text('Record side effects from a pet profile to track them here.'),
                  )
                else
                  ...sideEffects.map((s) => _SideEffectTile(
                        effect: s,
                        onEdit: () => _editSideEffect(s),
                        onDelete: () => _deleteSideEffect(s),
                      )),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SideEffectTile extends StatelessWidget {
  const _SideEffectTile({required this.effect, this.onEdit, this.onDelete});
  final SideEffect effect;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (effect.severity) {
      'Severe' => scheme.error,
      'Moderate' => Colors.orange,
      _ => Colors.amber.shade800,
    };
    final dt = DateTime.tryParse(effect.observedAt);
    final when = dt == null
        ? effect.observedAt
        : '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(Icons.report_outlined, color: color),
        title: Text('${effect.petName ?? 'Pet'} • ${effect.medicationName ?? 'Medication'}'),
        subtitle: Text([
          '${effect.severity} • $when',
          'Symptoms: ${effect.symptoms}',
          if (effect.notes.trim().isNotEmpty) 'Note: ${effect.notes}',
        ].join('\n')),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit') onEdit?.call();
            if (v == 'delete') onDelete?.call();
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}

class _HistoryData {
  const _HistoryData({required this.logs, required this.sideEffects});
  final List<Map<String, Object?>> logs;
  final List<SideEffect> sideEffects;
}
