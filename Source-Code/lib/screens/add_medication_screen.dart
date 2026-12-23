import 'package:material_ui/material_ui.dart';

import '../models/medication.dart';
import '../models/pet.dart';
import '../services/medication_service.dart';
import '../services/pet_service.dart';

class AddMedicationScreen extends StatefulWidget {
  const AddMedicationScreen({super.key, this.medication});

  final Medication? medication;

  @override
  State<AddMedicationScreen> createState() => _AddMedicationScreenState();
}

class _AddMedicationScreenState extends State<AddMedicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _dosage = TextEditingController();
  final _instructions = TextEditingController();
  final _vetName = TextEditingController();
  final _totalQty = TextEditingController();
  final _remainingQty = TextEditingController();

  final _petService = PetService();
  final _medService = MedicationService();

  List<Pet> _pets = const [];
  bool _loadingPets = true;
  bool _saving = false;

  int? _petId;
  String? _category;
  String? _unit;
  String? _method;
  String? _frequency;
  DateTime? _startDate;
  DateTime? _endDate;

  static const _categories = ['Antibiotic', 'Pain relief', 'Supplement', 'Anti-inflammatory', 'Allergy', 'Heartworm/Flea/Tick', 'Eye/Ear', 'Skin', 'Other'];
  static const _units = ['mg', 'ml', 'tablet', 'capsule', 'drop', 'spray', 'unit'];
  static const _methods = ['Oral', 'Topical', 'Injection', 'Eye drops', 'Ear drops', 'Inhaled', 'Other'];
  static const _frequencies = ['Once daily', 'Twice daily', 'Every 8 hours', 'Every 12 hours', 'Weekly', 'As needed', 'Custom'];

  bool get _isEditing => widget.medication != null;

  @override
  void initState() {
    super.initState();
    final m = widget.medication;
    if (m != null) {
      _name.text = m.name;
      _dosage.text = m.dosage == m.dosage.roundToDouble() ? m.dosage.toStringAsFixed(0) : m.dosage.toString();
      _instructions.text = m.instructions;
      _vetName.text = m.veterinarianName;
      _totalQty.text = m.totalQuantity?.toString() ?? '';
      _remainingQty.text = m.remainingQuantity?.toString() ?? '';
      _petId = m.petId;
      _category = m.category;
      _unit = m.dosageUnit;
      _method = m.administrationMethod;
      _frequency = m.frequency;
      _startDate = DateTime.tryParse(m.startDate);
      _endDate = m.endDate == null ? null : DateTime.tryParse(m.endDate!);
    }
    _loadPets();
  }

  Future<void> _loadPets() async {
    final pets = await _petService.getPetsForCurrentUser();
    if (!mounted) return;
    setState(() {
      _pets = pets;
      _loadingPets = false;
      if (_petId != null && !_pets.any((p) => p.id == _petId)) _petId = null;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _dosage.dispose();
    _instructions.dispose();
    _vetName.dispose();
    _totalQty.dispose();
    _remainingQty.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate({required bool start}) async {
    final now = DateTime.now();
    final initial = start ? (_startDate ?? now) : (_endDate ?? _startDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
    );
    if (picked == null) return;
    setState(() {
      if (start) {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(picked)) _endDate = null;
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Start date is required.')));
      return;
    }
    if (_endDate != null && _endDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('End date cannot be before start date.')));
      return;
    }
    final total = double.parse(_totalQty.text.trim());
    final remaining = double.parse(_remainingQty.text.trim());
    if (remaining > total) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Remaining quantity cannot be greater than total quantity.')));
      return;
    }
    setState(() => _saving = true);
    try {
      final med = Medication(
        id: widget.medication?.id,
        userId: widget.medication?.userId ?? 0,
        petId: _petId!,
        name: _name.text.trim(),
        category: _category!,
        dosage: double.parse(_dosage.text.trim()),
        dosageUnit: _unit!,
        administrationMethod: _method!,
        startDate: _fmt(_startDate!),
        endDate: _endDate == null ? null : _fmt(_endDate!),
        frequency: _frequency!,
        instructions: _instructions.text.trim(),
        veterinarianName: _vetName.text.trim(),
        totalQuantity: total,
        remainingQuantity: remaining,
        status: widget.medication?.status ?? 'active',
        createdAt: widget.medication?.createdAt ?? DateTime.now().toIso8601String(),
      );
      if (_isEditing) {
        await _medService.updateMedication(med);
      } else {
        await _medService.addMedication(med);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_isEditing ? 'Medication updated.' : 'Medication saved.')));
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save medication: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Medication' : 'Add Medication')),
      body: _loadingPets
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_pets.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text('Add a pet first so you can assign this medication to the right companion.', style: Theme.of(context).textTheme.bodyMedium),
                        ),
                      ),
                    if (_pets.isEmpty) const SizedBox(height: 12),
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(labelText: 'Medicine name *', prefixIcon: Icon(Icons.medication_outlined)),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Medicine name is required.' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: _petId,
                      decoration: const InputDecoration(labelText: 'Pet *', prefixIcon: Icon(Icons.pets_outlined)),
                      items: _pets.where((p) => p.id != null).map((p) => DropdownMenuItem(value: p.id, child: Text(p.name))).toList(),
                      onChanged: _pets.isEmpty ? null : (v) => setState(() => _petId = v),
                      validator: (v) => v == null ? 'Please select a pet.' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category *', prefixIcon: Icon(Icons.category_outlined)),
                      items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (v) => setState(() => _category = v),
                      validator: (v) => v == null ? 'Please select a category.' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _dosage,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'Dosage *'),
                            validator: (v) {
                              final n = double.tryParse((v ?? '').trim());
                              if (n == null || n <= 0) return 'Enter a valid dosage.';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _unit,
                            decoration: const InputDecoration(labelText: 'Unit *'),
                            items: _units.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                            onChanged: (v) => setState(() => _unit = v),
                            validator: (v) => v == null ? 'Select unit.' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _method,
                      decoration: const InputDecoration(labelText: 'Administration method *', prefixIcon: Icon(Icons.route_outlined)),
                      items: _methods.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                      onChanged: (v) => setState(() => _method = v),
                      validator: (v) => v == null ? 'Please select a method.' : null,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => _pickDate(start: true),
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'Start date *', prefixIcon: Icon(Icons.calendar_today_outlined)),
                        child: Text(_startDate == null ? 'Select date' : _fmt(_startDate!)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => _pickDate(start: false),
                      child: InputDecorator(
                        decoration: const InputDecoration(labelText: 'End date (optional)', prefixIcon: Icon(Icons.event_outlined)),
                        child: Text(_endDate == null ? 'No end date' : _fmt(_endDate!)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _frequency,
                      decoration: const InputDecoration(labelText: 'Frequency *', prefixIcon: Icon(Icons.schedule_outlined)),
                      items: _frequencies.map((f) => DropdownMenuItem(value: f, child: Text(f))).toList(),
                      onChanged: (v) => setState(() => _frequency = v),
                      validator: (v) => v == null ? 'Please select frequency.' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _instructions,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Instructions (optional)', prefixIcon: Icon(Icons.notes_outlined)),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _vetName,
                      decoration: const InputDecoration(labelText: 'Veterinarian name (optional)', prefixIcon: Icon(Icons.local_hospital_outlined)),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _totalQty,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'Total quantity *'),
                            validator: (v) {
                              final n = double.tryParse((v ?? '').trim());
                              if (n == null || n < 0) return 'Enter valid quantity.';
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _remainingQty,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'Remaining quantity *'),
                            validator: (v) {
                              final n = double.tryParse((v ?? '').trim());
                              if (n == null || n < 0) return 'Enter valid quantity.';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: OutlinedButton(onPressed: _saving ? null : () => Navigator.pop(context, false), child: const Text('Cancel'))),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _saving || _pets.isEmpty ? null : _save,
                            child: _saving ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(_isEditing ? 'Save changes' : 'Save medication'),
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
