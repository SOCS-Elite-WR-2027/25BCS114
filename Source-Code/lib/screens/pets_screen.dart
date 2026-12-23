import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../models/pet.dart';
import '../services/pet_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'add_pet_screen.dart';
import 'pet_profile_screen.dart';

/// Pet list and management entry point with search and type filtering.
class PetsScreen extends StatefulWidget {
  const PetsScreen({super.key});

  @override
  State<PetsScreen> createState() => _PetsScreenState();
}

class _PetsScreenState extends State<PetsScreen> {
  final _service = PetService();
  final _searchCtrl = TextEditingController();
  late Future<List<Pet>> _future;

  String _query = '';
  String _typeFilter = 'All';

  @override
  void initState() {
    super.initState();
    _future = _service.getPetsForCurrentUser();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _future = _service.getPetsForCurrentUser();
    });
  }

  Future<void> _openAdd() async {
    final added = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => const AddPetScreen()));
    if (added == true) _reload();
  }

  bool _hasLocalPhoto(String? path) =>
      !kIsWeb && path != null && path.isNotEmpty && File(path).existsSync();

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
                      const Text(
                        'Pet profiles help you track medications, schedules, and health history for each companion.',
                      ),
                      const SizedBox(height: 12),
                      PawPulsePrimaryButton(
                        label: 'Add a pet',
                        icon: Icons.add_rounded,
                        onPressed: _openAdd,
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          final q = _query.trim().toLowerCase();
          final filtered = pets.where((p) {
            if (_typeFilter != 'All' &&
                p.type.toLowerCase() != _typeFilter.toLowerCase()) {
              if (_typeFilter == 'Other') {
                final t = p.type.toLowerCase();
                if (t == 'dog' || t == 'cat') return false;
              } else {
                return false;
              }
            }
            if (q.isNotEmpty) {
              return p.name.toLowerCase().contains(q) ||
                  p.breed.toLowerCase().contains(q) ||
                  p.type.toLowerCase().contains(q);
            }
            return true;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search pets by name, breed, or type...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final type in const ['All', 'Dog', 'Cat', 'Other'])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(type),
                          selected: _typeFilter == type,
                          onSelected: (_) => setState(() => _typeFilter = type),
                        ),
                      ),
                    if (_typeFilter != 'All' || _query.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {
                            _query = '';
                            _typeFilter = 'All';
                          });
                        },
                        child: const Text('Clear'),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: const [
                          PawPulseCard(
                            icon: Icons.search_off_rounded,
                            title: 'No matching pets',
                            subtitle: 'Try clearing or adjusting your filters',
                            child: Text(
                              'No registered pets match your current search.',
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final pet = filtered[index];
                          final hasPhoto = _hasLocalPhoto(pet.photoPath);
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: CircleAvatar(
                                radius: 24,
                                backgroundColor: Theme.of(context)
                                    .colorScheme
                                    .primaryContainer,
                                backgroundImage: hasPhoto
                                    ? FileImage(File(pet.photoPath!))
                                    : null,
                                child: !hasPhoto
                                    ? Icon(
                                        Icons.pets_rounded,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      )
                                    : null,
                              ),
                              title: Text(pet.name),
                              subtitle: Text(
                                [
                                  pet.type,
                                  if (pet.breed.isNotEmpty) pet.breed,
                                ].join(' • '),
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () async {
                                if (pet.id == null) return;
                                final changed = await Navigator.of(context)
                                    .push<bool>(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            PetProfileScreen(petId: pet.id!),
                                      ),
                                    );
                                if (changed == true) _reload();
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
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
