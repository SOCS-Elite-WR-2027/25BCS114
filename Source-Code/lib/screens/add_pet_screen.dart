import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/pet.dart';
import '../services/pet_service.dart';

class AddPetScreen extends StatefulWidget {
  const AddPetScreen({super.key, this.pet});

  final Pet? pet;

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _breed = TextEditingController();
  final _age = TextEditingController();
  final _weight = TextEditingController();
  final _allergies = TextEditingController();
  final _conditions = TextEditingController();
  final _notes = TextEditingController();
  final _picker = ImagePicker();

  String? _type;
  String? _gender;
  DateTime? _dob;
  String? _photoPath;
  bool _saving = false;

  static const _types = [
    'Dog',
    'Cat',
    'Bird',
    'Rabbit',
    'Fish',
    'Hamster',
    'Other',
  ];
  static const _genders = ['Male', 'Female', 'Unknown'];

  bool get _isEditing => widget.pet != null;

  @override
  void initState() {
    super.initState();
    final pet = widget.pet;
    if (pet != null) {
      _name.text = pet.name;
      _type = pet.type;
      _breed.text = pet.breed;
      _age.text = pet.ageText ?? '';
      _weight.text = pet.weightKg?.toString() ?? '';
      _allergies.text = pet.allergies;
      _conditions.text = pet.medicalConditions;
      _notes.text = pet.notes;
      _gender = pet.gender;
      _photoPath = pet.photoPath;
      if (pet.dateOfBirth != null && pet.dateOfBirth!.isNotEmpty) {
        _dob = DateTime.tryParse(pet.dateOfBirth!);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _breed.dispose();
    _age.dispose();
    _weight.dispose();
    _allergies.dispose();
    _conditions.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      setState(() => _photoPath = file.path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not select photo: $e')));
    }
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 1, now.month, now.day),
      firstDate: DateTime(1990),
      lastDate: now,
      helpText: 'Select date of birth',
    );
    if (picked != null) setState(() => _dob = picked);
  }

  String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_dob == null && _age.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide date of birth or age.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final weightText = _weight.text.trim();
      final service = PetService();
      if (_isEditing) {
        await service.updatePet(
          Pet(
            id: widget.pet!.id,
            userId: widget.pet!.userId,
            name: _name.text.trim(),
            type: _type!,
            breed: _breed.text.trim(),
            dateOfBirth: _dob == null ? null : _formatDate(_dob!),
            ageText: _age.text.trim().isEmpty ? null : _age.text.trim(),
            gender: _gender!,
            weightKg: weightText.isEmpty ? null : double.parse(weightText),
            allergies: _allergies.text.trim(),
            medicalConditions: _conditions.text.trim(),
            notes: _notes.text.trim(),
            photoPath: _photoPath,
            createdAt: widget.pet!.createdAt,
          ),
        );
      } else {
        await service.addPet(
          name: _name.text,
          type: _type!,
          breed: _breed.text,
          dateOfBirth: _dob == null ? null : _formatDate(_dob!),
          ageText: _age.text,
          gender: _gender!,
          weightKg: weightText.isEmpty ? null : double.parse(weightText),
          allergies: _allergies.text,
          medicalConditions: _conditions.text,
          notes: _notes.text,
          photoPath: _photoPath,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isEditing ? 'Pet updated.' : 'Pet saved.')),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not save pet: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Pet' : 'Add Pet')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: scheme.primaryContainer,
                      backgroundImage: _photoPath == null
                          ? null
                          : FileImage(File(_photoPath!)),
                      child: _photoPath == null
                          ? Icon(
                              Icons.pets_rounded,
                              size: 40,
                              color: scheme.primary,
                            )
                          : null,
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _pickPhoto,
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(
                        _photoPath == null
                            ? 'Add photo (optional)'
                            : 'Change photo',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _name,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Pet name *',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Pet name is required.'
                    : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: const InputDecoration(
                  labelText: 'Animal type *',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: _types
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _type = v),
                validator: (v) =>
                    v == null ? 'Please select an animal type.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _breed,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Breed (optional)',
                  prefixIcon: Icon(Icons.pets_outlined),
                ),
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDob,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date of birth (optional)',
                    prefixIcon: Icon(Icons.cake_outlined),
                  ),
                  child: Text(
                    _dob == null ? 'Select date' : _formatDate(_dob!),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _age,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Age (if DOB unknown)',
                  hintText: 'e.g. 2 years',
                  prefixIcon: Icon(Icons.timelapse_outlined),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _gender,
                decoration: const InputDecoration(
                  labelText: 'Gender *',
                  prefixIcon: Icon(Icons.wc_outlined),
                ),
                items: _genders
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (v) => setState(() => _gender = v),
                validator: (v) => v == null ? 'Please select a gender.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Weight kg (optional)',
                  prefixIcon: Icon(Icons.monitor_weight_outlined),
                ),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return null;
                  final n = double.tryParse(t);
                  if (n == null || n <= 0 || n > 300) {
                    return 'Enter a valid weight.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _allergies,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Allergies (optional)',
                  prefixIcon: Icon(Icons.warning_amber_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _conditions,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Medical conditions (optional)',
                  prefixIcon: Icon(Icons.medical_information_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  prefixIcon: Icon(Icons.notes_rounded),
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
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_isEditing ? 'Save changes' : 'Save pet'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '* Required fields',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
