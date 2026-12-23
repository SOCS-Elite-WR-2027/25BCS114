import 'package:material_ui/material_ui.dart';

import '../models/medication.dart';
import '../models/pet.dart';
import '../models/side_effect.dart';
import '../services/dose_log_service.dart';
import '../services/medication_service.dart';
import '../services/pet_service.dart';
import '../services/side_effect_service.dart';
import '../widgets/paw_pulse_components.dart';
import 'add_side_effect_screen.dart';
import 'report_screen.dart';

/// Medication history, side effects, filtering, and PDF report access.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _service = DoseLogService();
  final _sideEffectService = SideEffectService();
  final _petService = PetService();
  final _medService = MedicationService();
  final _searchCtrl = TextEditingController();

  late Future<_HistoryData> _future;

  int? _petFilter;
  int? _medFilter;
  String? _statusFilter; // given | missed | skipped
  String? _severityFilter; // Mild | Moderate | Severe
  DateTime? _fromDate;
  DateTime? _toDate;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<_HistoryData> _load() async {
    final pets = await _petService.getPetsForCurrentUser();
    final meds = await _medService.getMedications(petId: _petFilter);
    final logs = await _service.getRecentLogs(
      petId: _petFilter,
      medicationId: _medFilter,
      status: _statusFilter,
      fromDate: _fromDate,
      toDate: _toDate,
      query: _query,
      limit: 200,
    );
    final sideEffects = await _sideEffectService.getRecent(
      petId: _petFilter,
      medicationId: _medFilter,
      severity: _severityFilter,
      fromDate: _fromDate,
      toDate: _toDate,
      query: _query,
      limit: 200,
    );
    return _HistoryData(
      pets: pets,
      meds: meds,
      logs: logs,
      sideEffects: sideEffects,
    );
  }

  Future<void> _refresh() async {
    setState(() => _future = _load());
    await _future;
  }

  void _clearFilters() {
    _searchCtrl.clear();
    setState(() {
      _query = '';
      _petFilter = null;
      _medFilter = null;
      _statusFilter = null;
      _severityFilter = null;
      _fromDate = null;
      _toDate = null;
      _future = _load();
    });
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now.add(const Duration(days: 1)),
      initialDateRange: (_fromDate != null && _toDate != null)
          ? DateTimeRange(start: _fromDate!, end: _toDate!)
          : DateTimeRange(
              start: now.subtract(const Duration(days: 7)),
              end: now,
            ),
    );
    if (range == null) return;
    setState(() {
      _fromDate = range.start;
      _toDate = range.end;
      _future = _load();
    });
  }

  Future<void> _editSideEffect(SideEffect effect) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddSideEffectScreen(sideEffect: effect),
      ),
    );
    if (saved == true) await _refresh();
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
    await _refresh();
  }

  String _fmtShort(DateTime d) =>
      '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasFilters =
        _petFilter != null ||
        _medFilter != null ||
        _statusFilter != null ||
        _severityFilter != null ||
        _fromDate != null ||
        _query.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            tooltip: 'Generate PDF report',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ReportScreen(initialPetId: _petFilter),
              ),
            ),
            icon: const Icon(Icons.picture_as_pdf_outlined),
          ),
        ],
      ),
      body: FutureBuilder<_HistoryData>(
        future: _future,
        builder: (context, snapshot) {
          final data =
              snapshot.data ??
              const _HistoryData(pets: [], meds: [], logs: [], sideEffects: []);
          final logs = data.logs;
          final sideEffects = data.sideEffects;
          final givenCount = logs.where((r) => r['status'] == 'given').length;
          final missedCount = logs.where((r) => r['status'] == 'missed').length;
          final skippedCount = logs
              .where((r) => r['status'] == 'skipped')
              .length;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search history, meds, symptoms, notes...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {
                                _query = '';
                                _future = _load();
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (v) => setState(() {
                    _query = v;
                    _future = _load();
                  }),
                ),
              ),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    if (data.pets.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          avatar: const Icon(Icons.pets_outlined, size: 16),
                          label: Text(
                            _petFilter == null
                                ? 'All pets'
                                : (data.pets
                                      .firstWhere(
                                        (p) => p.id == _petFilter,
                                        orElse: () => data.pets.first,
                                      )
                                      .name),
                          ),
                          onPressed: () async {
                            final picked = await showModalBottomSheet<int?>(
                              context: context,
                              builder: (ctx) => SafeArea(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ListTile(
                                      title: const Text('All pets'),
                                      onTap: () => Navigator.pop(ctx, -1),
                                    ),
                                    ...data.pets
                                        .where((p) => p.id != null)
                                        .map(
                                          (p) => ListTile(
                                            title: Text(p.name),
                                            onTap: () =>
                                                Navigator.pop(ctx, p.id),
                                          ),
                                        ),
                                  ],
                                ),
                              ),
                            );
                            if (picked == null) return;
                            setState(() {
                              _petFilter = picked == -1 ? null : picked;
                              _medFilter = null;
                              _future = _load();
                            });
                          },
                        ),
                      ),
                    if (data.meds.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          avatar: const Icon(
                            Icons.medication_outlined,
                            size: 16,
                          ),
                          label: Text(
                            _medFilter == null
                                ? 'All meds'
                                : (data.meds
                                      .firstWhere(
                                        (m) => m.id == _medFilter,
                                        orElse: () => data.meds.first,
                                      )
                                      .name),
                          ),
                          onPressed: () async {
                            final picked = await showModalBottomSheet<int?>(
                              context: context,
                              builder: (ctx) => SafeArea(
                                child: ListView(
                                  shrinkWrap: true,
                                  children: [
                                    ListTile(
                                      title: const Text('All medications'),
                                      onTap: () => Navigator.pop(ctx, -1),
                                    ),
                                    ...data.meds
                                        .where((m) => m.id != null)
                                        .map(
                                          (m) => ListTile(
                                            title: Text(m.name),
                                            onTap: () =>
                                                Navigator.pop(ctx, m.id),
                                          ),
                                        ),
                                  ],
                                ),
                              ),
                            );
                            if (picked == null) return;
                            setState(() {
                              _medFilter = picked == -1 ? null : picked;
                              _future = _load();
                            });
                          },
                        ),
                      ),
                    for (final s in const ['given', 'missed', 'skipped'])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text('${s[0].toUpperCase()}${s.substring(1)}'),
                          selected: _statusFilter == s,
                          onSelected: (sel) => setState(() {
                            _statusFilter = sel ? s : null;
                            _future = _load();
                          }),
                        ),
                      ),
                    for (final sev in const ['Mild', 'Moderate', 'Severe'])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(sev),
                          selected: _severityFilter == sev,
                          onSelected: (sel) => setState(() {
                            _severityFilter = sel ? sev : null;
                            _future = _load();
                          }),
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        avatar: const Icon(Icons.date_range_rounded, size: 16),
                        label: Text(
                          _fromDate == null || _toDate == null
                              ? 'Date range'
                              : '${_fmtShort(_fromDate!)}-${_fmtShort(_toDate!)}',
                        ),
                        onPressed: _pickDateRange,
                      ),
                    ),
                    if (hasFilters)
                      TextButton(
                        onPressed: _clearFilters,
                        child: const Text('Clear'),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: snapshot.connectionState == ConnectionState.waiting
                    ? const Center(child: CircularProgressIndicator())
                    : (logs.isEmpty && sideEffects.isEmpty)
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          PawPulseCard(
                            icon: hasFilters
                                ? Icons.search_off_rounded
                                : Icons.history_rounded,
                            title: hasFilters
                                ? 'No matching records'
                                : 'No history yet',
                            subtitle: hasFilters
                                ? 'Try clearing or adjusting your filters'
                                : 'Dose records and side effects will appear here',
                            child: Text(
                              hasFilters
                                  ? 'No dose records or side effects match your current search.'
                                  : 'Once you log doses or record side effects, you can review medication history for each pet.',
                            ),
                          ),
                        ],
                      )
                    : RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            Row(
                              children: [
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
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: PawPulseCareTile(
                                    icon: Icons.remove_circle_outline_rounded,
                                    label: 'Skipped',
                                    value: '$skippedCount',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const PawPulseSectionHeader(title: 'Dose history'),
                            const SizedBox(height: 8),
                            if (logs.isEmpty)
                              const PawPulseCard(
                                icon: Icons.history_rounded,
                                title: 'No dose records',
                                subtitle: 'Given, missed, and skipped doses will appear here',
                                child: Text(
                                  'No dose logs match the selected filters.',
                                ),
                              )
                            else
                              ...logs.map((row) {
                                final pet =
                                    (row['pet_name'] as String?) ?? 'Pet';
                                final med =
                                    (row['medication_name'] as String?) ??
                                    'Medication';
                                final status =
                                    (row['status'] as String?) ?? 'unknown';
                                final date =
                                    (row['scheduled_date'] as String?) ?? '';
                                final time =
                                    (row['scheduled_time'] as String?) ?? '';
                                final notes = (row['notes'] as String?) ?? '';
                                final icon = status == 'given'
                                    ? Icons.check_circle_rounded
                                    : status == 'missed'
                                    ? Icons.error_rounded
                                    : Icons.remove_circle_outline_rounded;
                                final color = status == 'given'
                                    ? Colors.green
                                    : status == 'missed'
                                    ? scheme.error
                                    : Colors.orange;
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  child: ListTile(
                                    leading: Icon(icon, color: color),
                                    title: Text('$pet • $med'),
                                    subtitle: Text(
                                      [
                                        '${status[0].toUpperCase()}${status.substring(1)} • $date $time',
                                        if (notes.trim().isNotEmpty)
                                          'Note: $notes',
                                      ].join('\n'),
                                    ),
                                    isThreeLine: notes.trim().isNotEmpty,
                                  ),
                                );
                              }),
                            const SizedBox(height: 12),
                            const PawPulseSectionHeader(title: 'Side effects'),
                            const SizedBox(height: 8),
                            Card(
                              color: scheme.tertiaryContainer,
                              child: const Padding(
                                padding: EdgeInsets.all(12),
                                child: Text(SideEffectService.disclaimer),
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (sideEffects.isEmpty)
                              const PawPulseCard(
                                icon: Icons.sick_outlined,
                                title: 'No side effects recorded',
                                subtitle:
                                    'Side effect records will appear here',
                                child: Text(
                                  'Record side effects from a pet or medication profile to track them here.',
                                ),
                              )
                            else
                              ...sideEffects.map(
                                (s) => _SideEffectTile(
                                  effect: s,
                                  onEdit: () => _editSideEffect(s),
                                  onDelete: () => _deleteSideEffect(s),
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SideEffectTile extends StatelessWidget {
  const _SideEffectTile({required this.effect, this.onEdit, this.onDelete});
  final SideEffect effect;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (effect.severity) {
      'Severe' => scheme.error,
      'Moderate' => Colors.orange,
      _ => Colors.amber.shade800,
    };
    final dt = DateTime.tryParse(effect.observedAt);
    final when = dt == null
        ? effect.observedAt
        : '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(Icons.report_outlined, color: color),
        title: Text(
          '${effect.petName ?? 'Pet'} • ${effect.medicationName ?? 'Medication'}',
        ),
        subtitle: Text(
          [
            '${effect.severity} • $when',
            'Symptoms: ${effect.symptoms}',
            if (effect.notes.trim().isNotEmpty) 'Note: ${effect.notes}',
          ].join('\n'),
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit') onEdit?.call();
            if (v == 'delete') onDelete?.call();
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}

class _HistoryData {
  const _HistoryData({
    required this.pets,
    required this.meds,
    required this.logs,
    required this.sideEffects,
  });
  final List<Pet> pets;
  final List<Medication> meds;
  final List<Map<String, Object?>> logs;
  final List<SideEffect> sideEffects;
}
