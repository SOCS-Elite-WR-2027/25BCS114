import 'package:material_ui/material_ui.dart';

import '../models/medication.dart';
import '../models/pet.dart';
import '../models/side_effect.dart';
import '../services/dose_log_service.dart';
import '../services/medication_service.dart';
import '../services/notification_service.dart';
import '../services/pet_service.dart';
import '../services/side_effect_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'add_medication_screen.dart';
import 'add_side_effect_screen.dart';
import 'log_dose_sheet.dart';

/// Displays complete details, dose history, and side effects for one medication.
class MedicationDetailScreen extends StatefulWidget {
  const MedicationDetailScreen({super.key, required this.medicationId});

  final int medicationId;

  @override
  State<MedicationDetailScreen> createState() => _MedicationDetailScreenState();
}

class _MedicationDetailScreenState extends State<MedicationDetailScreen> {
  final _medService = MedicationService();
  final _petService = PetService();
  final _doseService = DoseLogService();
  final _sideEffectService = SideEffectService();

  Medication? _med;
  Pet? _pet;
  List<Map<String, Object?>> _logs = const [];
  List<SideEffect> _sideEffects = const [];
  bool _loading = true;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final med = await _medService.getById(widget.medicationId);
    Pet? pet;
    List<Map<String, Object?>> logs = const [];
    List<SideEffect> sideEffects = const [];
    if (med != null) {
      pet = await _petService.getPetById(med.petId);
      logs = await _doseService.getRecentLogs(medicationId: med.id, limit: 50);
      sideEffects = await _sideEffectService.getForMedication(
        med.id!,
        limit: 50,
      );
    }
    if (!mounted) return;
    setState(() {
      _med = med;
      _pet = pet;
      _logs = logs;
      _sideEffects = sideEffects;
      _loading = false;
    });
  }

  Future<void> _edit() async {
    final med = _med;
    if (med == null) return;
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddMedicationScreen(medication: med)),
    );
    if (updated == true) {
      _changed = true;
      await _load();
    }
  }

  Future<void> _toggleStatus() async {
    final med = _med;
    if (med == null || med.id == null) return;
    final nextStatus = med.status == 'completed' ? 'active' : 'completed';
    final updated = Medication(
      id: med.id,
      userId: med.userId,
      petId: med.petId,
      name: med.name,
      category: med.category,
      dosage: med.dosage,
      dosageUnit: med.dosageUnit,
      administrationMethod: med.administrationMethod,
      startDate: med.startDate,
      endDate: med.endDate,
      frequency: med.frequency,
      frequencyType: med.frequencyType,
      scheduleTimes: med.scheduleTimes,
      scheduleDays: med.scheduleDays,
      instructions: med.instructions,
      veterinarianName: med.veterinarianName,
      totalQuantity: med.totalQuantity,
      remainingQuantity: med.remainingQuantity,
      lowStockThreshold: med.lowStockThreshold,
      status: nextStatus,
      createdAt: med.createdAt,
    );
    await _medService.updateMedication(updated);
    if (nextStatus == 'completed') {
      await NotificationService.instance.cancelForMedication(med.id!);
    } else {
      await NotificationService.instance.scheduleForMedication(
        updated,
        pet: _pet,
      );
    }
    _changed = true;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nextStatus == 'completed'
              ? 'Marked as completed.'
              : 'Marked as active.',
        ),
      ),
    );
    await _load();
  }

  Future<void> _delete() async {
    final med = _med;
    if (med == null || med.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete medication?'),
        content: Text(
          'Delete ${med.name}? Associated dose history and side effects will also be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await NotificationService.instance.cancelForMedication(med.id!);
    await _medService.deleteMedication(med.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Medication deleted.')));
    Navigator.pop(context, true);
  }

  Future<void> _logDose() async {
    final med = _med;
    if (med == null) return;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => LogDoseSheet(medication: med),
    );
    if (saved == true) {
      _changed = true;
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Dose logged.')));
      await _load();
    }
  }

  Future<void> _addSideEffect() async {
    final med = _med;
    if (med == null) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) =>
            AddSideEffectScreen(pet: _pet, initialMedicationId: med.id),
      ),
    );
    if (saved == true) {
      _changed = true;
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final med = _med;
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _changed);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(med?.name ?? 'Medication details'),
          actions: [
            if (med != null) ...[
              IconButton(
                tooltip: 'Edit medication',
                onPressed: _edit,
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete medication',
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : med == null
            ? const Center(child: Text('Medication not found.'))
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    PawPulseCard(
                      icon: Icons.medication_rounded,
                      title: med.name,
                      subtitle: '${_pet?.name ?? 'Pet'} • ${med.dosageLabel}',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Chip(
                                label: Text(
                                  med.status == 'completed'
                                      ? 'Completed'
                                      : 'Active',
                                ),
                                avatar: Icon(
                                  med.status == 'completed'
                                      ? Icons.check_circle_outline
                                      : Icons.play_circle_outline,
                                  size: 18,
                                ),
                              ),
                              if (med.isLowStock)
                                Chip(
                                  backgroundColor: scheme.errorContainer,
                                  label: Text(
                                    'Low stock',
                                    style: TextStyle(
                                      color: scheme.onErrorContainer,
                                    ),
                                  ),
                                  avatar: Icon(
                                    Icons.warning_amber_rounded,
                                    size: 18,
                                    color: scheme.onErrorContainer,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _row(
                            'Category',
                            med.category.isEmpty ? 'General' : med.category,
                          ),
                          _row(
                            'Method',
                            med.administrationMethod.isEmpty
                                ? 'Not specified'
                                : med.administrationMethod,
                          ),
                          _row('Schedule', med.scheduleSummary),
                          _row('Start date', med.startDate),
                          _row(
                            'End date',
                            (med.endDate == null || med.endDate!.isEmpty)
                                ? 'Ongoing'
                                : med.endDate!,
                          ),
                          _row('Inventory', med.inventoryLabel),
                          if (med.lowStockThreshold != null)
                            _row(
                              'Low-stock alert',
                              'At ${med.lowStockThreshold} left',
                            ),
                          _row(
                            'Veterinarian',
                            med.veterinarianName.isEmpty
                                ? 'Not specified'
                                : med.veterinarianName,
                          ),
                          if (med.instructions.trim().isNotEmpty)
                            _row('Instructions', med.instructions.trim()),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: _logDose,
                                icon: const Icon(Icons.check_rounded),
                                label: const Text('Log dose'),
                              ),
                              OutlinedButton.icon(
                                onPressed: _toggleStatus,
                                icon: Icon(
                                  med.status == 'completed'
                                      ? Icons.replay_rounded
                                      : Icons.done_all_rounded,
                                ),
                                label: Text(
                                  med.status == 'completed'
                                      ? 'Reactivate'
                                      : 'Mark completed',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    PawPulseCard(
                      icon: Icons.history_rounded,
                      title: 'Dose history',
                      subtitle: _logs.isEmpty
                          ? 'No doses recorded yet'
                          : '${_logs.length} record(s)',
                      child: _logs.isEmpty
                          ? const Text(
                              'Logged doses for this medication will appear here.',
                            )
                          : Column(
                              children: _logs.map((row) {
                                final status =
                                    (row['status'] as String?) ?? 'unknown';
                                final date =
                                    (row['scheduled_date'] as String?) ?? '';
                                final time =
                                    (row['scheduled_time'] as String?) ?? '';
                                final notes = (row['notes'] as String?) ?? '';
                                final icon = status == 'given'
                                    ? Icons.check_circle_rounded
                                    : status == 'missed'
                                    ? Icons.error_rounded
                                    : Icons.remove_circle_outline_rounded;
                                final color = status == 'given'
                                    ? Colors.green
                                    : status == 'missed'
                                    ? scheme.error
                                    : Colors.orange;
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(icon, color: color),
                                  title: Text(
                                    '${status[0].toUpperCase()}${status.substring(1)} • $date $time',
                                  ),
                                  subtitle: notes.trim().isEmpty
                                      ? null
                                      : Text(notes),
                                );
                              }).toList(),
                            ),
                    ),
                    const SizedBox(height: 16),
                    PawPulseCard(
                      icon: Icons.sick_outlined,
                      title: 'Side effects',
                      subtitle: _sideEffects.isEmpty
                          ? 'No side effects recorded'
                          : '${_sideEffects.length} record(s)',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            SideEffectService.disclaimer,
                            style: TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 8),
                          FilledButton.tonalIcon(
                            onPressed: _addSideEffect,
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Record side effect'),
                          ),
                          if (_sideEffects.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            ..._sideEffects.map(
                              (s) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.report_outlined,
                                  color: s.severity == 'Severe'
                                      ? scheme.error
                                      : s.severity == 'Moderate'
                                      ? Colors.orange
                                      : Colors.amber.shade800,
                                ),
                                title: Text(s.symptoms),
                                subtitle: Text(
                                  '${s.severity} • ${s.observedAt.replaceFirst('T', ' ').substring(0, s.observedAt.length >= 16 ? 16 : s.observedAt.length)}',
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
