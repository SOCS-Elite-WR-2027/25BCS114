import 'package:material_ui/material_ui.dart';

import '../models/medication.dart';
import '../models/pet.dart';
import '../services/medication_service.dart';
import '../services/notification_service.dart';
import '../services/pet_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'add_medication_screen.dart';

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
                  subtitle: Text('$petName ? ${med.dosageLabel} ? ${med.scheduleSummary}'),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') _openAdd(med);
                      if (v == 'delete') _delete(med);
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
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

