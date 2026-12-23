import 'package:material_ui/material_ui.dart';

import '../models/medication.dart';
import '../models/pet.dart';
import '../services/medication_service.dart';
import '../services/notification_service.dart';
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
  final _lowStock = TextEditingController();

  final _petService = PetService();
  final _medService = MedicationService();

  List<Pet> _pets = const [];
  bool _loadingPets = true;
  bool _saving = false;

  int? _petId;
  String? _category;
  String? _unit;
  String? _method;
  DateTime? _startDate;
  DateTime? _endDate;
  String _frequencyType = 'once_daily';
  List<TimeOfDay> _times = [const TimeOfDay(hour: 8, minute: 0)];
  final Set<String> _days = {};

  static const _categories = [
    'Antibiotic',
    'Pain relief',
    'Supplement',
    'Anti-inflammatory',
    'Allergy',
    'Heartworm/Flea/Tick',
    'Eye/Ear',
    'Skin',
    'Other',
  ];
  static const _units = [
    'mg',
    'ml',
    'tablet',
    'capsule',
    'drop',
    'spray',
    'unit',
  ];
  static const _methods = [
    'Oral',
    'Topical',
    'Injection',
    'Eye drops',
    'Ear drops',
    'Inhaled',
    'Other',
  ];
  static const _freqTypes = {
    'once_daily': 'Once daily',
    'multiple_daily': 'Multiple times daily',
    'weekly': 'Weekly',
    'custom': 'Custom schedule',
  };
  static const _weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  bool get _isEditing => widget.medication != null;

  @override
  void initState() {
    super.initState();
    final m = widget.medication;
    if (m != null) {
      _name.text = m.name;
      _dosage.text = m.dosage == m.dosage.roundToDouble()
          ? m.dosage.toStringAsFixed(0)
          : m.dosage.toString();
      _instructions.text = m.instructions;
      _vetName.text = m.veterinarianName;
      _totalQty.text = m.totalQuantity?.toString() ?? '';
      _remainingQty.text = m.remainingQuantity?.toString() ?? '';
      _lowStock.text = m.lowStockThreshold?.toString() ?? '';
      _petId = m.petId;
      _category = m.category;
      _unit = m.dosageUnit;
      _method = m.administrationMethod;
      _frequencyType = m.frequencyType;
      _times = m.scheduleTimes.isEmpty
          ? [const TimeOfDay(hour: 8, minute: 0)]
          : m.scheduleTimes.map(_parseTime).toList();
      _days
        ..clear()
        ..addAll(m.scheduleDays);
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
    _lowStock.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _fmtTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  TimeOfDay _parseTime(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return const TimeOfDay(hour: 8, minute: 0);
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts[1]) ?? 0,
    );
  }

  String _frequencyLabel() => _freqTypes[_frequencyType] ?? 'Schedule';

  Future<void> _pickTime({int? index}) async {
    final initial = index == null
        ? const TimeOfDay(hour: 8, minute: 0)
        : _times[index];
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    setState(() {
      if (index == null) {
        _times.add(picked);
      } else {
        _times[index] = picked;
      }
      _times.sort((a, b) => (_fmtTime(a)).compareTo(_fmtTime(b)));
    });
  }

  void _removeTime(int index) {
    if (_times.length <= 1) return;
    setState(() => _times.removeAt(index));
  }

  Future<void> _pickDate({required bool start}) async {
    final now = DateTime.now();
    final initial = start
        ? (_startDate ?? now)
        : (_endDate ?? _startDate ?? now);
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Start date is required.')));
      return;
    }
    if (_endDate != null && _endDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date cannot be before start date.')),
      );
      return;
    }
    if (_times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one reminder time.')),
      );
      return;
    }
    if ((_frequencyType == 'weekly' || _frequencyType == 'custom') &&
        _days.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least one day for this schedule.'),
        ),
      );
      return;
    }
    if (_frequencyType == 'once_daily' && _times.length != 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Once daily schedule must have exactly one time.'),
        ),
      );
      return;
    }
    final total = double.parse(_totalQty.text.trim());
    final remaining = double.parse(_remainingQty.text.trim());
    final lowStockText = _lowStock.text.trim();
    final lowStock = lowStockText.isEmpty ? null : double.parse(lowStockText);
    if (remaining > total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Remaining quantity cannot be greater than total quantity.',
          ),
        ),
      );
      return;
    }
    if (lowStock != null && lowStock > total) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Low-stock threshold cannot be greater than total quantity.',
          ),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final timeStrings = _times.map(_fmtTime).toList();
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
        frequency: _frequencyLabel(),
        frequencyType: _frequencyType,
        scheduleTimes: timeStrings,
        scheduleDays: (_frequencyType == 'weekly' || _frequencyType == 'custom')
            ? _days.toList()
            : const [],
        instructions: _instructions.text.trim(),
        veterinarianName: _vetName.text.trim(),
        totalQuantity: total,
        remainingQuantity: remaining,
        lowStockThreshold: lowStock,
        status: widget.medication?.status ?? 'active',
        createdAt:
            widget.medication?.createdAt ?? DateTime.now().toIso8601String(),
      );
      int medId;
      if (_isEditing) {
        await _medService.updateMedication(med);
        medId = med.id!;
      } else {
        medId = await _medService.addMedication(med);
      }
      final saved = Medication(
        id: medId,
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
        status: med.status,
        createdAt: med.createdAt,
      );
      final pet = _pets
          .where((p) => p.id == saved.petId)
          .cast<Pet?>()
          .firstWhere((p) => p != null, orElse: () => null);
      await NotificationService.instance.scheduleForMedication(saved, pet: pet);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Medication updated.' : 'Medication saved.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not save medication: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Medication' : 'Add Medication'),
      ),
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
                          child: Text(
                            'Add a pet first so you can assign this medication to the right companion.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ),
                    if (_pets.isEmpty) const SizedBox(height: 12),
                    TextFormField(
                      controller: _name,
                      decoration: const InputDecoration(
                        labelText: 'Medicine name *',
                        prefixIcon: Icon(Icons.medication_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Medicine name is required.'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      initialValue: _petId,
                      decoration: const InputDecoration(
                        labelText: 'Pet *',
                        prefixIcon: Icon(Icons.pets_outlined),
                      ),
                      items: _pets
                          .where((p) => p.id != null)
                          .map(
                            (p) => DropdownMenuItem(
                              value: p.id,
                              child: Text(p.name),
                            ),
                          )
                          .toList(),
                      onChanged: _pets.isEmpty
                          ? null
                          : (v) => setState(() => _petId = v),
                      validator: (v) =>
                          v == null ? 'Please select a pet.' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category *',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _category = v),
                      validator: (v) =>
                          v == null ? 'Please select a category.' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _dosage,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Dosage *',
                            ),
                            validator: (v) {
                              final n = double.tryParse((v ?? '').trim());
                              if (n == null || n <= 0) {
                                return 'Enter a valid dosage.';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _unit,
                            decoration: const InputDecoration(
                              labelText: 'Unit *',
                            ),
                            items: _units
                                .map(
                                  (u) => DropdownMenuItem(
                                    value: u,
                                    child: Text(u),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) => setState(() => _unit = v),
                            validator: (v) => v == null ? 'Select unit.' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _method,
                      decoration: const InputDecoration(
                        labelText: 'Administration method *',
                        prefixIcon: Icon(Icons.route_outlined),
                      ),
                      items: _methods
                          .map(
                            (m) => DropdownMenuItem(value: m, child: Text(m)),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _method = v),
                      validator: (v) =>
                          v == null ? 'Please select a method.' : null,
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => _pickDate(start: true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Start date *',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        child: Text(
                          _startDate == null
                              ? 'Select date'
                              : _fmt(_startDate!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () => _pickDate(start: false),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'End date (optional)',
                          prefixIcon: Icon(Icons.event_outlined),
                        ),
                        child: Text(
                          _endDate == null ? 'No end date' : _fmt(_endDate!),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _frequencyType,
                      decoration: const InputDecoration(
                        labelText: 'Frequency *',
                        prefixIcon: Icon(Icons.schedule_outlined),
                      ),
                      items: _freqTypes.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        setState(() {
                          _frequencyType = v;
                          if (v == 'once_daily' && _times.length > 1) {
                            _times = [_times.first];
                          }
                          if (v == 'once_daily' || v == 'multiple_daily') {
                            _days.clear();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Reminder times *',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < _times.length; i++)
                          InputChip(
                            label: Text(_fmtTime(_times[i])),
                            onPressed: () => _pickTime(index: i),
                            onDeleted: _times.length > 1
                                ? () => _removeTime(i)
                                : null,
                          ),
                        ActionChip(
                          avatar: const Icon(Icons.add_alarm_rounded, size: 18),
                          label: const Text('Add time'),
                          onPressed: () {
                            if (_frequencyType == 'once_daily') {
                              _pickTime(index: 0);
                            } else {
                              _pickTime();
                            }
                          },
                        ),
                      ],
                    ),
                    if (_frequencyType == 'weekly' ||
                        _frequencyType == 'custom') ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Days *',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _weekDays.map((day) {
                          final selected = _days.contains(day);
                          return FilterChip(
                            label: Text(day),
                            selected: selected,
                            onSelected: (value) {
                              setState(() {
                                if (value) {
                                  _days.add(day);
                                } else {
                                  _days.remove(day);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _instructions,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Instructions (optional)',
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _vetName,
                      decoration: const InputDecoration(
                        labelText: 'Veterinarian name (optional)',
                        prefixIcon: Icon(Icons.local_hospital_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _totalQty,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Total quantity *',
                            ),
                            validator: (v) {
                              final n = double.tryParse((v ?? '').trim());
                              if (n == null || n < 0) {
                                return 'Enter valid quantity.';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _remainingQty,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Remaining quantity *',
                            ),
                            validator: (v) {
                              final n = double.tryParse((v ?? '').trim());
                              if (n == null || n < 0) {
                                return 'Enter valid quantity.';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _lowStock,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Low stock warning at (optional)',
                        prefixIcon: Icon(Icons.warning_amber_rounded),
                      ),
                      validator: (v) {
                        final t = (v ?? '').trim();
                        if (t.isEmpty) return null;
                        final n = double.tryParse(t);
                        if (n == null || n < 0) {
                          return 'Enter a valid threshold.';
                        }
                        return null;
                      },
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
                            onPressed: _saving || _pets.isEmpty ? null : _save,
                            child: _saving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    _isEditing
                                        ? 'Save changes'
                                        : 'Save medication',
                                  ),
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
