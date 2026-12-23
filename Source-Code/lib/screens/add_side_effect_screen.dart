import 'package:material_ui/material_ui.dart';

import '../models/medication.dart';
import '../models/pet.dart';
import '../models/side_effect.dart';
import '../services/medication_service.dart';
import '../services/pet_service.dart';
import '../services/side_effect_service.dart';

class AddSideEffectScreen extends StatefulWidget {
  const AddSideEffectScreen({
    super.key,
    this.pet,
    this.initialMedicationId,
    this.sideEffect,
  });

  final Pet? pet;
  final int? initialMedicationId;
  final SideEffect? sideEffect;

  @override
  State<AddSideEffectScreen> createState() => _AddSideEffectScreenState();
}

class _AddSideEffectScreenState extends State<AddSideEffectScreen> {
  final _formKey = GlobalKey<FormState>();
  final _symptoms = TextEditingController();
  final _notes = TextEditingController();
  final _medService = MedicationService();
  final _petService = PetService();
  final _service = SideEffectService();

  List<Pet> _pets = const [];
  List<Medication> _meds = const [];
  int? _petId;
  int? _medicationId;
  String _severity = 'Mild';
  DateTime _observedAt = DateTime.now();
  bool _loading = true;
  bool _saving = false;

  static const _severities = ['Mild', 'Moderate', 'Severe'];

  bool get _isEditing => widget.sideEffect != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.sideEffect;
    if (existing != null) {
      _petId = existing.petId;
      _medicationId = existing.medicationId;
      _severity = _severities.contains(existing.severity)
          ? existing.severity
          : 'Mild';
      _symptoms.text = existing.symptoms;
      _notes.text = existing.notes;
      _observedAt = DateTime.tryParse(existing.observedAt) ?? DateTime.now();
    } else {
      _petId = widget.pet?.id;
      _medicationId = widget.initialMedicationId;
    }
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    final pets = await _petService.getPetsForCurrentUser();
    final selectedPetId = _petId ?? (pets.isNotEmpty ? pets.first.id : null);
    final meds = selectedPetId == null
        ? <Medication>[]
        : await _medService.getMedications(petId: selectedPetId);
    if (!mounted) return;
    setState(() {
      _pets = pets;
      _petId = selectedPetId;
      _meds = meds;
      if (_medicationId == null || !meds.any((m) => m.id == _medicationId)) {
        _medicationId = meds.isNotEmpty ? meds.first.id : null;
      }
      _loading = false;
    });
  }

  Future<void> _onPetChanged(int? petId) async {
    if (petId == null || petId == _petId) return;
    setState(() {
      _petId = petId;
      _medicationId = null;
      _meds = const [];
    });
    final meds = await _medService.getMedications(petId: petId);
    if (!mounted) return;
    setState(() {
      _meds = meds;
      _medicationId = meds.isNotEmpty ? meds.first.id : null;
    });
  }

  @override
  void dispose() {
    _symptoms.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _observedAt,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_observedAt),
    );
    if (time == null) return;
    setState(() {
      _observedAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  String _fmt(DateTime d) {
    final date =
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final time =
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    return '$date $time';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_petId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select a pet.')));
      return;
    }
    if (_medicationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a medication.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      if (_isEditing) {
        await _service.updateSideEffect(
          id: widget.sideEffect!.id!,
          petId: _petId!,
          medicationId: _medicationId!,
          symptoms: _symptoms.text,
          observedAt: _observedAt,
          severity: _severity,
          notes: _notes.text,
        );
      } else {
        await _service.addSideEffect(
          petId: _petId!,
          medicationId: _medicationId!,
          symptoms: _symptoms.text,
          observedAt: _observedAt,
          severity: _severity,
          notes: _notes.text,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Side effect updated.' : 'Side effect recorded.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit side effect' : 'Record side effect'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      color: Theme.of(context).colorScheme.tertiaryContainer,
                      child: const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(SideEffectService.disclaimer),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (widget.pet != null && !_isEditing)
                      InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Pet',
                          prefixIcon: Icon(Icons.pets_outlined),
                        ),
                        child: Text(widget.pet!.name),
                      )
                    else
                      DropdownButtonFormField<int>(
                        initialValue: _petId,
                        decoration: const InputDecoration(
                          labelText: 'Pet *',
                          prefixIcon: Icon(Icons.pets_outlined),
                        ),
                        items: _pets
                            .where((p) => p.id != null)
                            .map(
                              (p) => DropdownMenuItem<int>(
                                value: p.id!,
                                child: Text(p.name),
                              ),
                            )
                            .toList(),
                        onChanged: _onPetChanged,
                        validator: (v) => v == null ? 'Select a pet.' : null,
                      ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: _medicationId,
                      decoration: const InputDecoration(
                        labelText: 'Associated medication *',
                        prefixIcon: Icon(Icons.medication_outlined),
                      ),
                      items: _meds
                          .where((m) => m.id != null)
                          .map(
                            (m) => DropdownMenuItem<int>(
                              value: m.id!,
                              child: Text(m.name),
                            ),
                          )
                          .toList(),
                      onChanged: _meds.isEmpty
                          ? null
                          : (v) => setState(() => _medicationId = v),
                      validator: (v) =>
                          v == null ? 'Select a medication.' : null,
                    ),
                    if (_meds.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Add a medication for this pet first so the side effect can be linked.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _symptoms,
                      minLines: 2,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Observed symptoms *',
                        prefixIcon: Icon(Icons.sick_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Please describe symptoms.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _pickDateTime,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Observation date & time *',
                          prefixIcon: Icon(Icons.event_outlined),
                        ),
                        child: Text(_fmt(_observedAt)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _severity,
                      decoration: const InputDecoration(
                        labelText: 'Severity *',
                        prefixIcon: Icon(Icons.priority_high_outlined),
                      ),
                      items: _severities
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _severity = v ?? 'Mild'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notes,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Additional notes (optional)',
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _saving
                                ? null
                                : () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _saving || _meds.isEmpty ? null : _save,
                            child: _saving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(_isEditing ? 'Save changes' : 'Save'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
