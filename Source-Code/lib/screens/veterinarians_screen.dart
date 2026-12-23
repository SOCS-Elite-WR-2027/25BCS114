import 'package:material_ui/material_ui.dart';

import '../models/pet.dart';
import '../models/veterinarian.dart';
import '../services/pet_service.dart';
import '../services/veterinarian_service.dart';
import '../widgets/paw_pulse_components.dart';

/// Manages veterinarian contacts and clinic information.
class VeterinariansScreen extends StatefulWidget {
  const VeterinariansScreen({super.key, this.initialPetId});

  final int? initialPetId;

  @override
  State<VeterinariansScreen> createState() => _VeterinariansScreenState();
}

class _VeterinariansScreenState extends State<VeterinariansScreen> {
  final _vetService = VeterinarianService();
  final _petService = PetService();

  List<Veterinarian> _vets = const [];
  List<Pet> _pets = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final vets = await _vetService.getAll(petId: widget.initialPetId);
    final pets = await _petService.getPetsForCurrentUser();
    if (!mounted) return;
    setState(() {
      _vets = vets;
      _pets = pets;
      _loading = false;
    });
  }

  Future<void> _openForm([Veterinarian? existing]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => _VetFormScreen(
          pets: _pets,
          veterinarian: existing,
          initialPetId: widget.initialPetId,
        ),
      ),
    );
    if (saved == true) await _load();
  }

  Future<void> _delete(Veterinarian vet) async {
    if (vet.id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete veterinarian?'),
        content: Text('Delete ${vet.name}? This cannot be undone.'),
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
    await _vetService.deleteVeterinarian(vet.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Veterinarian deleted.')));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Veterinarians')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _vets.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PawPulseCard(
                  icon: Icons.local_hospital_outlined,
                  title: 'No veterinarians saved',
                  subtitle: 'Store clinic contacts for quick access',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Add your vet\'s name, clinic, phone number, email, and address to link them to your pets.',
                      ),
                      const SizedBox(height: 12),
                      PawPulsePrimaryButton(
                        label: 'Add veterinarian',
                        icon: Icons.add_rounded,
                        onPressed: () => _openForm(),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _vets.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final vet = _vets[index];
                  final details = [
                    if (vet.clinicName.isNotEmpty) vet.clinicName,
                    if (vet.phone.isNotEmpty) vet.phone,
                    if (vet.email.isNotEmpty) vet.email,
                    if (vet.address.isNotEmpty) vet.address,
                    if (vet.petName != null && vet.petName!.isNotEmpty)
                      'Pet: ${vet.petName}',
                    if (vet.notes.isNotEmpty) 'Notes: ${vet.notes}',
                  ];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                        child: Icon(
                          Icons.local_hospital_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      title: Text(vet.name),
                      subtitle: details.isEmpty
                          ? null
                          : Text(details.join('\n')),
                      isThreeLine: details.length >= 2,
                      onTap: () => _openForm(vet),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') _openForm(vet);
                          if (v == 'delete') _delete(vet);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-vet-fab',
        onPressed: () => _openForm(),
        tooltip: 'Add veterinarian',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _VetFormScreen extends StatefulWidget {
  const _VetFormScreen({
    required this.pets,
    this.veterinarian,
    this.initialPetId,
  });

  final List<Pet> pets;
  final Veterinarian? veterinarian;
  final int? initialPetId;

  @override
  State<_VetFormScreen> createState() => _VetFormScreenState();
}

class _VetFormScreenState extends State<_VetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _vetService = VeterinarianService();

  late final TextEditingController _name;
  late final TextEditingController _clinic;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _address;
  late final TextEditingController _notes;
  int? _petId;
  bool _saving = false;

  bool get _isEditing => widget.veterinarian != null;

  @override
  void initState() {
    super.initState();
    final v = widget.veterinarian;
    _name = TextEditingController(text: v?.name ?? '');
    _clinic = TextEditingController(text: v?.clinicName ?? '');
    _phone = TextEditingController(text: v?.phone ?? '');
    _email = TextEditingController(text: v?.email ?? '');
    _address = TextEditingController(text: v?.address ?? '');
    _notes = TextEditingController(text: v?.notes ?? '');
    _petId = v?.petId ?? widget.initialPetId;
  }

  @override
  void dispose() {
    _name.dispose();
    _clinic.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      if (_isEditing) {
        final v = widget.veterinarian!;
        await _vetService.updateVeterinarian(
          Veterinarian(
            id: v.id,
            userId: v.userId,
            petId: _petId,
            name: _name.text,
            clinicName: _clinic.text,
            phone: _phone.text,
            email: _email.text,
            address: _address.text,
            notes: _notes.text,
            createdAt: v.createdAt,
          ),
        );
      } else {
        await _vetService.addVeterinarian(
          name: _name.text,
          clinicName: _clinic.text,
          phone: _phone.text,
          email: _email.text,
          address: _address.text,
          notes: _notes.text,
          petId: _petId,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Veterinarian updated.' : 'Veterinarian saved.',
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
        title: Text(_isEditing ? 'Edit Veterinarian' : 'Add Veterinarian'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Veterinarian name *',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter veterinarian name.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _clinic,
                decoration: const InputDecoration(
                  labelText: 'Clinic name',
                  prefixIcon: Icon(Icons.local_hospital_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return null;
                  if (!t.contains('@') || !t.contains('.')) {
                    return 'Enter a valid email address.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _address,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Clinic address',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 12),
              if (widget.pets.isNotEmpty) ...[
                DropdownButtonFormField<int?>(
                  initialValue: widget.pets.any((p) => p.id == _petId)
                      ? _petId
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Associated pet (optional)',
                    prefixIcon: Icon(Icons.pets_outlined),
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('All pets / general'),
                    ),
                    ...widget.pets
                        .where((p) => p.id != null)
                        .map(
                          (p) => DropdownMenuItem<int?>(
                            value: p.id!,
                            child: Text(p.name),
                          ),
                        ),
                  ],
                  onChanged: (v) => setState(() => _petId = v),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _notes,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Additional notes',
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
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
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
