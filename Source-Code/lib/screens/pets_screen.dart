import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/pet.dart';
import '../services/pet_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'add_pet_screen.dart';
import 'pet_profile_screen.dart';

/// Pet list and management entry point.
class PetsScreen extends StatefulWidget {
  const PetsScreen({super.key});

  @override
  State<PetsScreen> createState() => _PetsScreenState();
}

class _PetsScreenState extends State<PetsScreen> {
  final _service = PetService();
  late Future<List<Pet>> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.getPetsForCurrentUser();
  }

  void _reload() {
    setState(() {
      _future = _service.getPetsForCurrentUser();
    });
  }

  Future<void> _openAdd() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddPetScreen()),
    );
    if (added == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Pets')),
      body: FutureBuilder<List<Pet>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final pets = snapshot.data ?? const <Pet>[];
          if (pets.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PawPulseCard(
                  icon: Icons.pets_rounded,
                  title: 'No pets yet',
                  subtitle: 'Add your first pet to get started',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pet profiles help you track medications, schedules, and health history for each companion.'),
                      const SizedBox(height: 12),
                      PawPulsePrimaryButton(label: 'Add a pet', icon: Icons.add_rounded, onPressed: _openAdd),
                    ],
                  ),
                ),
              ],
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: pets.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final pet = pets[index];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    backgroundImage: (pet.photoPath != null && File(pet.photoPath!).existsSync())
                        ? FileImage(File(pet.photoPath!))
                        : null,
                    child: (pet.photoPath == null || !File(pet.photoPath!).existsSync())
                        ? Icon(Icons.pets_rounded, color: Theme.of(context).colorScheme.primary)
                        : null,
                  ),
                  title: Text(pet.name),
                  subtitle: Text([pet.type, if (pet.breed.isNotEmpty) pet.breed].join(' • ')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    if (pet.id == null) return;
                    final changed = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(builder: (_) => PetProfileScreen(petId: pet.id!)),
                    );
                    if (changed == true) _reload();
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-pet-fab',
        onPressed: _openAdd,
        tooltip: 'Add pet',
        child: const Icon(Icons.add),
      ),
    );
  }
}
