import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/pet.dart';
import '../services/pet_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'add_pet_screen.dart';

class PetProfileScreen extends StatefulWidget {
  const PetProfileScreen({super.key, required this.petId});

  final int petId;

  @override
  State<PetProfileScreen> createState() => _PetProfileScreenState();
}

class _PetProfileScreenState extends State<PetProfileScreen> {
  final _service = PetService();
  Pet? _pet;
  List<Map<String, Object?>> _activeMeds = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pet = await _service.getPetById(widget.petId);
      final meds = await _service.getActiveMedicationsForPet(widget.petId);
      if (!mounted) return;
      setState(() {
        _pet = pet;
        _activeMeds = meds;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load pet profile.';
        _loading = false;
      });
    }
  }

  Future<void> _edit() async {
    final pet = _pet;
    if (pet == null) return;
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddPetScreen(pet: pet)),
    );
    if (changed == true) await _load();
  }

  Future<void> _delete() async {
    final pet = _pet;
    if (pet == null || pet.id == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete pet?'),
        content: Text('Delete ${pet.name} and remove this profile from PawPulse? This cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await _service.deletePet(pet.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${pet.name} was deleted.')));
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not delete pet: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_pet?.name ?? 'Pet profile'),
        actions: [
          IconButton(onPressed: _pet == null ? null : _edit, icon: const Icon(Icons.edit_outlined), tooltip: 'Edit'),
          IconButton(onPressed: _pet == null ? null : _delete, icon: const Icon(Icons.delete_outline_rounded), tooltip: 'Delete'),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(_error!)))
              : _pet == null
                  ? const Center(child: Text('Pet not found.'))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _buildHeader(context, _pet!),
                          const SizedBox(height: 16),
                          PawPulseCard(
                            icon: Icons.info_outline_rounded,
                            title: 'Details',
                            subtitle: 'Basic information',
                            child: Column(
                              children: [
                                _row('Type', _pet!.type),
                                _row('Breed', _pet!.breed.isEmpty ? 'Not specified' : _pet!.breed),
                                _row('Age / DOB', _pet!.ageOrDobLabel),
                                _row('Gender', _pet!.gender),
                                _row('Weight', _pet!.weightKg == null ? 'Not specified' : '${_pet!.weightKg} kg'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          PawPulseCard(
                            icon: Icons.health_and_safety_outlined,
                            title: 'Health',
                            subtitle: 'Conditions and allergies',
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Allergies', style: Theme.of(context).textTheme.titleSmall),
                                const SizedBox(height: 4),
                                Text(_pet!.allergies.trim().isEmpty ? 'No allergies recorded.' : _pet!.allergies),
                                const SizedBox(height: 12),
                                Text('Medical conditions', style: Theme.of(context).textTheme.titleSmall),
                                const SizedBox(height: 4),
                                Text(_pet!.medicalConditions.trim().isEmpty ? 'No medical conditions recorded.' : _pet!.medicalConditions),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          PawPulseCard(
                            icon: Icons.medication_rounded,
                            title: 'Active medications',
                            subtitle: _activeMeds.isEmpty ? 'No active medications' : '${_activeMeds.length} active',
                            child: _activeMeds.isEmpty
                                ? const Text('Medications added for this pet will appear here.')
                                : Column(
                                    children: _activeMeds.map((m) {
                                      final name = (m['name'] as String?) ?? 'Medication';
                                      final dosage = m['dosage'];
                                      final unit = (m['dosage_unit'] as String?) ?? '';
                                      final freq = (m['frequency'] as String?) ?? '';
                                      final detail = [if (dosage != null) '$dosage $unit'.trim(), if (freq.isNotEmpty) freq].where((e) => e.isNotEmpty).join(' • ');
                                      return ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: Icon(Icons.medication_outlined, color: scheme.primary),
                                        title: Text(name),
                                        subtitle: detail.isEmpty ? null : Text(detail),
                                      );
                                    }).toList(),
                                  ),
                          ),
                          if (_pet!.notes.trim().isNotEmpty) ...[
                            const SizedBox(height: 16),
                            PawPulseCard(
                              icon: Icons.notes_rounded,
                              title: 'Notes',
                              child: Text(_pet!.notes),
                            ),
                          ],
                          const SizedBox(height: 20),
                          OutlinedButton.icon(
                            onPressed: _delete,
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: const Text('Delete pet'),
                            style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
                          ),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildHeader(BuildContext context, Pet pet) {
    final scheme = Theme.of(context).colorScheme;
    final hasPhoto = pet.photoPath != null && File(pet.photoPath!).existsSync();
    return PawPulseCard(
      icon: Icons.pets_rounded,
      title: pet.name,
      subtitle: [pet.type, if (pet.breed.isNotEmpty) pet.breed].join(' • '),
      child: Row(
        children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: scheme.primaryContainer,
            backgroundImage: hasPhoto ? FileImage(File(pet.photoPath!)) : null,
            child: !hasPhoto ? Icon(Icons.pets_rounded, size: 36, color: scheme.primary) : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(pet.gender, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text('Age/DOB: ${pet.ageOrDobLabel}', style: Theme.of(context).textTheme.bodySmall),
                if (pet.weightKg != null) Text('Weight: ${pet.weightKg} kg', style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
