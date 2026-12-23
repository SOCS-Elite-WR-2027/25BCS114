import 'package:material_ui/material_ui.dart';

import '../models/medication.dart';
import '../models/pet.dart';
import '../services/medication_service.dart';
import '../services/notification_service.dart';
import '../services/pet_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'add_medication_screen.dart';
import 'log_dose_sheet.dart';

/// Medication list and management entry point.
class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({super.key});

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen> {
  final _medService = MedicationService();
  final _petService = PetService();
  late Future<_MedsData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_MedsData> _load() async {
    final pets = await _petService.getPetsForCurrentUser();
    final meds = await _medService.getMedications();
    return _MedsData(pets: pets, meds: meds);
  }

  void _reload() => setState(() => _future = _load());

  Future<void> _openAdd([Medication? med]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddMedicationScreen(medication: med)),
    );
    if (changed == true) _reload();
  }

  Future<void> _logDose(Medication med) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => LogDoseSheet(medication: med),
    );
    if (saved == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dose logged.')));
      _reload();
    }
  }

  Future<void> _updateStock(Medication med) async {
    if (med.id == null) return;
    final totalCtrl = TextEditingController(text: med.totalQuantity?.toString() ?? '');
    final remainingCtrl = TextEditingController(text: med.remainingQuantity?.toString() ?? '');
    final thresholdCtrl = TextEditingController(text: med.lowStockThreshold?.toString() ?? '');
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update stock: ${med.name}'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: totalCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Total quantity'),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return null;
                  final n = double.tryParse(t);
                  if (n == null || n < 0) return 'Invalid total';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: remainingCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Remaining quantity *'),
                validator: (v) {
                  final n = double.tryParse((v ?? '').trim());
                  if (n == null || n < 0) return 'Invalid remaining';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: thresholdCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Low stock warning at'),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return null;
                  final n = double.tryParse(t);
                  if (n == null || n < 0) return 'Invalid threshold';
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              final total = totalCtrl.text.trim().isEmpty ? null : double.parse(totalCtrl.text.trim());
              final remaining = double.parse(remainingCtrl.text.trim());
              if (total != null && remaining > total) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Remaining cannot exceed total.')));
                return;
              }
              Navigator.pop(context, true);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved != true) return;
    try {
      final total = totalCtrl.text.trim().isEmpty ? null : double.parse(totalCtrl.text.trim());
      final remaining = double.parse(remainingCtrl.text.trim());
      final threshold = thresholdCtrl.text.trim().isEmpty ? null : double.parse(thresholdCtrl.text.trim());
      await _medService.updateInventory(
        medicationId: med.id!,
        remainingQuantity: remaining,
        totalQuantity: total,
        lowStockThreshold: threshold,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Inventory updated.')));
      _reload();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not update inventory: $e')));
    }
  }

  Future<void> _delete(Medication med) async {
    if (med.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete medication?'),
        content: Text('Delete ${med.name}? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    await NotificationService.instance.cancelForMedication(med.id!);
    await _medService.deleteMedication(med.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Medication deleted.')));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Medications')),
      body: FutureBuilder<_MedsData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data;
          final meds = data?.meds ?? const <Medication>[];
          final pets = data?.pets ?? const <Pet>[];
          final petNames = {for (final p in pets) p.id: p.name};
          if (meds.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PawPulseCard(
                  icon: Icons.medication_rounded,
                  title: 'No medications yet',
                  subtitle: 'Add a medication to schedule reminders',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Track medicine names, dosages, schedules, and refill status for every pet.'),
                      const SizedBox(height: 12),
                      PawPulsePrimaryButton(label: 'Add medication', icon: Icons.add_rounded, onPressed: () => _openAdd()),
                    ],
                  ),
                ),
              ],
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: meds.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final med = meds[index];
              final petName = petNames[med.petId] ?? 'Pet';
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(Icons.medication_rounded, color: Theme.of(context).colorScheme.primary),
                  ),
                  title: Text(med.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$petName ? ${med.dosageLabel} ? ${med.scheduleSummary}'),
                      const SizedBox(height: 4),
                      Text(
                        'Inventory: ${med.inventoryLabel}${med.isLowStock ? ' ? Low stock' : ''}',
                        style: TextStyle(
                          color: med.isLowStock ? Theme.of(context).colorScheme.error : null,
                          fontWeight: med.isLowStock ? FontWeight.w600 : null,
                        ),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'log') _logDose(med);
                      if (v == 'edit') _openAdd(med);
                      if (v == 'stock') _updateStock(med);
                      if (v == 'delete') _delete(med);
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'log', child: Text('Log dose')),
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(value: 'stock', child: Text('Update stock')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                  onTap: () => _openAdd(med),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-medication-fab',
        onPressed: () => _openAdd(),
        tooltip: 'Add medication',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _MedsData {
  const _MedsData({required this.pets, required this.meds});
  final List<Pet> pets;
  final List<Medication> meds;
}

