import 'package:material_ui/material_ui.dart';

import '../models/pet.dart';
import '../services/dose_log_service.dart';
import '../services/pet_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'log_dose_sheet.dart';

/// Daily medication schedule with date picker, pet filter, and grouped time slots.
class DailyScheduleScreen extends StatefulWidget {
  const DailyScheduleScreen({super.key, this.initialDate, this.initialPetId});

  final DateTime? initialDate;
  final int? initialPetId;

  @override
  State<DailyScheduleScreen> createState() => _DailyScheduleScreenState();
}

class _DailyScheduleScreenState extends State<DailyScheduleScreen> {
  final _doseService = DoseLogService();
  final _petService = PetService();

  late DateTime _selectedDate;
  int? _selectedPetId;
  List<Pet> _pets = const [];
  List<ScheduledDose> _doses = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final now = widget.initialDate ?? DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _selectedPetId = widget.initialPetId;
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final pets = await _petService.getPetsForCurrentUser();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    if (!_selectedDate.isAfter(today)) {
      await _doseService.markOverdueAsMissed(
        now,
        date: _selectedDate,
        petId: _selectedPetId,
      );
    }
    final doses = await _doseService.getScheduledDosesForDate(
      _selectedDate,
      petId: _selectedPetId,
    );
    if (!mounted) return;
    setState(() {
      _pets = pets;
      _doses = doses;
      _loading = false;
    });
  }

  void _shiftDay(int delta) {
    setState(() => _selectedDate = _selectedDate.add(Duration(days: delta)));
    _load();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(
      () => _selectedDate = DateTime(picked.year, picked.month, picked.day),
    );
    await _load();
  }

  Future<void> _quickLog(ScheduledDose dose, String status) async {
    await _doseService.logDose(
      medication: dose.medication,
      status: status,
      when: dose.scheduledDateTime,
      scheduledTime: dose.scheduledTime,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Marked ${dose.medication.name} as $status.')),
    );
    await _load();
  }

  Future<void> _openLogSheet(ScheduledDose dose) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => LogDoseSheet(
        medication: dose.medication,
        initialStatus: dose.status == 'due' ? 'given' : dose.status,
        initialWhen: dose.scheduledDateTime,
        scheduledTime: dose.scheduledTime,
      ),
    );
    if (saved == true) await _load();
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final label =
        '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}, ${d.year}';
    if (d == today) return 'Today • $label';
    if (d == today.subtract(const Duration(days: 1))) {
      return 'Yesterday • $label';
    }
    if (d == today.add(const Duration(days: 1))) return 'Tomorrow • $label';
    return label;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final grouped = <String, List<ScheduledDose>>{};
    for (final dose in _doses) {
      grouped.putIfAbsent(dose.scheduledTime, () => []).add(dose);
    }
    final times = grouped.keys.toList()..sort();

    final givenCount = _doses.where((d) => d.status == 'given').length;
    final missedCount = _doses.where((d) => d.status == 'missed').length;
    final pendingCount = _doses.where((d) => d.status == 'due').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Schedule'),
        actions: [
          IconButton(
            tooltip: 'Jump to today',
            onPressed: () {
              final now = DateTime.now();
              setState(
                () => _selectedDate = DateTime(now.year, now.month, now.day),
              );
              _load();
            },
            icon: const Icon(Icons.today_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => _shiftDay(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                      tooltip: 'Previous day',
                    ),
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            _formatDate(_selectedDate),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _shiftDay(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                      tooltip: 'Next day',
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_pets.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: DropdownButtonFormField<int?>(
                initialValue: _selectedPetId,
                decoration: const InputDecoration(
                  labelText: 'Filter by pet',
                  prefixIcon: Icon(Icons.pets_outlined),
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('All pets'),
                  ),
                  ..._pets
                      .where((p) => p.id != null)
                      .map(
                        (p) => DropdownMenuItem<int?>(
                          value: p.id!,
                          child: Text(p.name),
                        ),
                      ),
                ],
                onChanged: (v) {
                  setState(() => _selectedPetId = v);
                  _load();
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: PawPulseCareTile(
                    icon: Icons.schedule_rounded,
                    label: 'Pending',
                    value: '$pendingCount',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PawPulseCareTile(
                    icon: Icons.check_circle_outline_rounded,
                    label: 'Given',
                    value: '$givenCount',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PawPulseCareTile(
                    icon: Icons.error_outline_rounded,
                    label: 'Missed',
                    value: '$missedCount',
                    tint: missedCount > 0 ? const Color(0xFFFFEDE5) : null,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _doses.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: const [
                      PawPulseCard(
                        icon: Icons.event_available_rounded,
                        title: 'No doses scheduled',
                        subtitle: 'Nothing due for this date',
                        child: Text(
                          'Choose another day or add an active medication schedule.',
                        ),
                      ),
                    ],
                  )
                : RefreshIndicator(
                    onRefresh: _load,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (missedCount > 0) ...[
                          Card(
                            color: scheme.tertiaryContainer,
                            child: const Padding(
                              padding: EdgeInsets.all(12),
                              child: Text(
                                'Missed dose guidance: Follow your veterinarian\'s instructions. '
                                'Do not double a missed dose unless directed by a vet.',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        for (final time in times) ...[
                          PawPulseSectionHeader(title: time),
                          const SizedBox(height: 8),
                          ...grouped[time]!.map((dose) {
                            final isGiven = dose.status == 'given';
                            final isMissed = dose.status == 'missed';
                            final isSkipped = dose.status == 'skipped';
                            final color = isGiven
                                ? Colors.green
                                : isMissed
                                ? scheme.error
                                : isSkipped
                                ? Colors.orange
                                : scheme.primary;
                            final statusLabel = switch (dose.status) {
                              'given' => 'Given',
                              'missed' => 'Missed',
                              'skipped' => 'Skipped',
                              _ => 'Pending',
                            };
                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: ListTile(
                                leading: Icon(
                                  isGiven
                                      ? Icons.check_circle_rounded
                                      : isMissed
                                      ? Icons.error_rounded
                                      : isSkipped
                                      ? Icons.remove_circle_outline_rounded
                                      : Icons.schedule_rounded,
                                  color: color,
                                ),
                                title: Text(
                                  '${dose.petName} • ${dose.medication.name}',
                                ),
                                subtitle: Text(
                                  '${dose.medication.dosageLabel} • $statusLabel',
                                ),
                                onTap: () => _openLogSheet(dose),
                                trailing: (dose.status == 'due' || isMissed)
                                    ? Wrap(
                                        spacing: 4,
                                        children: [
                                          FilledButton.tonal(
                                            onPressed: () =>
                                                _quickLog(dose, 'given'),
                                            child: const Text('Given'),
                                          ),
                                          IconButton(
                                            tooltip: 'More options',
                                            onPressed: () =>
                                                _openLogSheet(dose),
                                            icon: const Icon(
                                              Icons.more_vert_rounded,
                                            ),
                                          ),
                                        ],
                                      )
                                    : IconButton(
                                        tooltip: 'Edit dose record',
                                        onPressed: () => _openLogSheet(dose),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                              ),
                            );
                          }),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
