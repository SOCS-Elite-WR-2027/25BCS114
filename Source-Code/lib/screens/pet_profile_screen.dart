import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/pet.dart';
import '../models/side_effect.dart';
import '../models/veterinarian.dart';
import '../services/pet_service.dart';
import '../services/side_effect_service.dart';
import '../services/veterinarian_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'add_pet_screen.dart';
import 'add_side_effect_screen.dart';
import 'veterinarians_screen.dart';

class PetProfileScreen extends StatefulWidget {
  const PetProfileScreen({super.key, required this.petId});

  final int petId;

  @override
  State<PetProfileScreen> createState() => _PetProfileScreenState();
}

class _PetProfileScreenState extends State<PetProfileScreen> {
  final _service = PetService();
  final _sideEffectService = SideEffectService();
  final _vetService = VeterinarianService();
  Pet? _pet;
  List<Map<String, Object?>> _activeMeds = const [];
  List<SideEffect> _sideEffects = const [];
  List<Veterinarian> _vets = const [];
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
      final sideEffects = await _sideEffectService.getForPet(widget.petId);
      final vets = await _vetService.getAll(petId: widget.petId);
      if (!mounted) return;
      setState(() {
        _pet = pet;
        _activeMeds = meds;
        _sideEffects = sideEffects;
        _vets = vets;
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
    final changed = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => AddPetScreen(pet: pet)));
    if (changed == true) await _load();
  }

  Future<void> _recordSideEffect() async {
    final pet = _pet;
    if (pet == null) return;
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => AddSideEffectScreen(pet: pet)),
    );
    if (saved == true) await _load();
  }

  Future<void> _editSideEffect(SideEffect effect) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddSideEffectScreen(pet: _pet, sideEffect: effect),
      ),
    );
    if (saved == true) await _load();
  }

  Future<void> _deleteSideEffect(SideEffect effect) async {
    if (effect.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete side effect?'),
        content: const Text(
          'Remove this side effect record? This cannot be undone.',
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
    await _sideEffectService.deleteSideEffect(effect.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Side effect deleted.')));
    await _load();
  }

  Future<void> _deletePet() async {
    final pet = _pet;
    if (pet == null || pet.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${pet.name}?'),
        content: const Text(
          'Deleting this pet will also delete its medications, dose history, and side effects.',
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
    await _service.deletePet(pet.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('${pet.name} deleted.')));
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final pet = _pet;
    return Scaffold(
      appBar: AppBar(
        title: Text(pet?.name ?? 'Pet profile'),
        actions: [
          if (pet != null) ...[
            IconButton(
              tooltip: 'Edit pet',
              onPressed: _edit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete pet',
              onPressed: _deletePet,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : pet == null
          ? const Center(child: Text('Pet not found.'))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _Header(pet: pet),
                  const SizedBox(height: 16),
                  PawPulseCard(
                    icon: Icons.info_outline_rounded,
                    title: 'Basic info',
                    subtitle: 'Profile details',
                    child: Column(
                      children: [
                        _row('Type', pet.type),
                        _row(
                          'Breed',
                          pet.breed.isEmpty ? 'Not specified' : pet.breed,
                        ),
                        _row(
                          'Gender',
                          pet.gender.isEmpty ? 'Not specified' : pet.gender,
                        ),
                        _row(
                          'Birthday',
                          pet.dateOfBirth?.isEmpty ?? true
                              ? pet.ageOrDobLabel
                              : pet.dateOfBirth!,
                        ),
                        _row(
                          'Weight',
                          pet.weightKg == null
                              ? 'Not specified'
                              : '${pet.weightKg} kg',
                        ),
                        _row(
                          'Allergies',
                          pet.allergies.trim().isEmpty
                              ? 'None noted'
                              : pet.allergies,
                        ),
                        _row(
                          'Conditions',
                          pet.medicalConditions.trim().isEmpty
                              ? 'None noted'
                              : pet.medicalConditions,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  PawPulseCard(
                    icon: Icons.medication_outlined,
                    title: 'Active medications',
                    subtitle: _activeMeds.isEmpty
                        ? 'No active medications linked to this pet'
                        : '${_activeMeds.length} active medication(s)',
                    child: _activeMeds.isEmpty
                        ? const Text(
                            'Medications you add for this pet will appear here.',
                          )
                        : Column(
                            children: _activeMeds
                                .map(
                                  (m) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const Icon(
                                      Icons.medication_rounded,
                                    ),
                                    title: Text(
                                      (m['name'] as String?) ?? 'Medication',
                                    ),
                                    subtitle: Text(
                                      [
                                        if (m['dosage'] != null)
                                          '${(m['dosage'] as num).toString()} ${(m['dosage_unit'] as String?) ?? ''}'
                                              .trim(),
                                        if (((m['frequency'] as String?) ?? '')
                                            .isNotEmpty)
                                          m['frequency'] as String,
                                      ].join(' • '),
                                    ),
                                  ),
                                )
                                .toList(),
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
                          onPressed: _recordSideEffect,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Record side effect'),
                        ),
                        if (_sideEffects.isEmpty)
                          const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              'Recorded side effects for this pet will appear here.',
                            ),
                          )
                        else
                          ..._sideEffects.map(
                            (s) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                Icons.report_outlined,
                                color: _severityColor(context, s.severity),
                              ),
                              title: Text(s.symptoms),
                              subtitle: Text(
                                '${s.medicationName ?? 'Medication'} • ${s.severity} • ${_fmt(s.observedAt)}'
                                '${s.notes.trim().isEmpty ? '' : '\nNote: ${s.notes}'}',
                              ),
                              isThreeLine: s.notes.trim().isNotEmpty,
                              trailing: PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'edit') _editSideEffect(s);
                                  if (v == 'delete') _deleteSideEffect(s);
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  PawPulseCard(
                    icon: Icons.local_hospital_outlined,
                    title: 'Veterinarian',
                    subtitle: _vets.isEmpty
                        ? 'No veterinarian linked yet'
                        : '${_vets.length} contact(s)',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_vets.isEmpty)
                          const Text(
                            'Save your vet clinic contact details for quick access.',
                          )
                        else
                          ..._vets.map(
                            (v) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.local_hospital_rounded),
                              title: Text(v.name),
                              subtitle: Text(
                                [
                                  if (v.clinicName.isNotEmpty) v.clinicName,
                                  if (v.phone.isNotEmpty) v.phone,
                                ].join(' • '),
                              ),
                            ),
                          ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    VeterinariansScreen(initialPetId: pet.id),
                              ),
                            );
                            await _load();
                          },
                          icon: const Icon(Icons.manage_accounts_outlined),
                          label: const Text('Manage veterinarians'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  PawPulseCard(
                    icon: Icons.notes_outlined,
                    title: 'Health notes',
                    subtitle: 'For your reference',
                    child: Text(
                      pet.notes.trim().isNotEmpty ? pet.notes.trim() : 'No health notes yet. Use Edit to add allergies, conditions, or vet notes.',
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  static Color _severityColor(BuildContext context, String severity) {
    switch (severity) {
      case 'Severe':
        return Theme.of(context).colorScheme.error;
      case 'Moderate':
        return Colors.orange;
      default:
        return Colors.amber.shade800;
    }
  }

  static String _fmt(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final d =
        '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
    final t =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '$d $t';
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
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

class _Header extends StatelessWidget {
  const _Header({required this.pet});
  final Pet pet;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final photo = pet.photoPath;
    final hasPhoto =
        !kIsWeb &&
        photo != null &&
        photo.isNotEmpty &&
        File(photo).existsSync();
    return PawPulseCard(
      icon: Icons.pets_rounded,
      title: pet.name,
      subtitle: [pet.type, if (pet.breed.isNotEmpty) pet.breed].join(' • '),
      child: Row(
        children: [
          CircleAvatar(
            radius: 34,
            backgroundColor: scheme.primaryContainer,
            backgroundImage: hasPhoto ? FileImage(File(photo)) : null,
            child: !hasPhoto
                ? Icon(Icons.pets_rounded, color: scheme.primary)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Keep ${pet.name}’s profile up to date so medications and reminders stay organized.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
