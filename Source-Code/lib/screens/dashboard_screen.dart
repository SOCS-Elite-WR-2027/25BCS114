import 'package:material_ui/material_ui.dart';

import '../services/dashboard_service.dart';
import '../services/dose_log_service.dart';
import '../widgets/paw_pulse_components.dart';
import '../widgets/paw_pulse_logo.dart';
import 'daily_schedule_screen.dart';
import 'log_dose_sheet.dart';
import 'medication_detail_screen.dart';

/// Dashboard overview for PawPulse.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.onNavigate});

  final ValueChanged<int>? onNavigate;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _service = DashboardService();
  final _doseService = DoseLogService();
  late Future<_DashboardData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_DashboardData> _load() async {
    final stats = await _service.load();
    final petId = stats.selectedPet?.id;
    await _doseService.markOverdueAsMissed(DateTime.now(), petId: petId);
    final refreshed = await _service.load();
    final today = await _doseService.getScheduledDosesForDate(
      DateTime.now(),
      petId: refreshed.selectedPet?.id,
    );
    final missed = await _doseService.getMissedDoses(
      petId: refreshed.selectedPet?.id,
    );
    return _DashboardData(
      stats: refreshed,
      todayDoses: today,
      missedDoses: missed,
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  Future<void> _selectPet(int? petId) async {
    await _service.setSelectedPet(petId);
    await _refresh();
  }

  Future<void> _logDose(ScheduledDose dose, {String? initialStatus}) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => LogDoseSheet(
        medication: dose.medication,
        initialStatus:
            initialStatus ?? (dose.status == 'missed' ? 'missed' : 'given'),
        initialWhen: dose.scheduledDateTime,
        scheduledTime: dose.scheduledTime,
      ),
    );
    if (saved == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Dose record updated.')));
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const PawPulseLogo(size: 30, tagline: 'Pet care companion'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<_DashboardData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: PawPulseCard(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load dashboard',
                  subtitle: 'Pull to refresh or try again',
                  child: FilledButton(
                    onPressed: _refresh,
                    child: const Text('Retry'),
                  ),
                ),
              ),
            );
          }

          final data = snapshot.data!;
          final stats = data.stats;
          final name = stats.user?.name.trim();
          final greeting = (name == null || name.isEmpty)
              ? 'Welcome to PawPulse'
              : 'Welcome back, $name';
          final hasPets = stats.petCount > 0;
          final hasMeds = stats.activeMedicationCount > 0;
          final selectedPet = stats.selectedPet;
          final todayDoses = data.todayDoses;
          final missedDoses = data.missedDoses;

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  greeting,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  hasPets
                      ? (selectedPet == null
                            ? 'Here is your pet medication overview for today.'
                            : 'Showing today\'s overview for ${selectedPet.name}.')
                      : 'Add a pet and medication to start tracking care with confidence.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                if (stats.pets.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int?>(
                    initialValue: selectedPet?.id,
                    decoration: const InputDecoration(
                      labelText: 'Viewing',
                      prefixIcon: Icon(Icons.filter_alt_outlined),
                    ),
                    items: [
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text('All pets'),
                      ),
                      ...stats.pets.map(
                        (p) => DropdownMenuItem<int?>(
                          value: p.id,
                          child: Text(p.name),
                        ),
                      ),
                    ],
                    onChanged: _selectPet,
                  ),
                ],
                const SizedBox(height: 20),
                const PawPulseSectionHeader(title: 'At a glance'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: PawPulseCareTile(
                        icon: Icons.pets_rounded,
                        label: 'Pets',
                        value: '${stats.petCount}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PawPulseCareTile(
                        icon: Icons.medication_rounded,
                        label: 'Active meds',
                        value: '${stats.activeMedicationCount}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PawPulseCareTile(
                        icon: Icons.alarm_rounded,
                        label: 'Due today',
                        value: '${stats.dueTodayCount}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: PawPulseCareTile(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'Completed',
                        value: '${stats.completedTodayCount}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PawPulseCareTile(
                        icon: Icons.error_outline_rounded,
                        label: 'Missed',
                        value: '${stats.missedTodayCount}',
                        tint: stats.missedTodayCount > 0
                            ? const Color(0xFFFFEDE5)
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PawPulseCareTile(
                        icon: Icons.inventory_2_outlined,
                        label: 'Refills',
                        value: '${stats.lowStockMedications.length}',
                        tint: stats.lowStockMedications.isNotEmpty
                            ? const Color(0xFFFFF4E0)
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                PawPulseCard(
                  icon: Icons.today_rounded,
                  title: "Today's medication schedule",
                  subtitle: hasMeds
                      ? 'Scheduled doses for today'
                      : 'No medications scheduled yet',
                  child: !hasMeds
                      ? Text(
                          'When you add medications, upcoming doses will appear here with quick actions.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        )
                      : todayDoses.isEmpty
                      ? Text(
                          'No doses are scheduled for today.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        )
                      : Column(
                          children: todayDoses.map((dose) {
                            final status = dose.status;
                            final color = status == 'given'
                                ? Colors.green
                                : status == 'missed'
                                ? scheme.error
                                : status == 'skipped'
                                ? Colors.orange
                                : scheme.primary;
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                status == 'given'
                                    ? Icons.check_circle
                                    : status == 'missed'
                                    ? Icons.error
                                    : status == 'skipped'
                                    ? Icons.remove_circle_outline
                                    : Icons.schedule_rounded,
                                color: color,
                              ),
                              title: Text(
                                '${dose.petName} • ${dose.medication.name}',
                              ),
                              subtitle: Text(
                                '${dose.scheduledTime} • ${status[0].toUpperCase()}${status.substring(1)}',
                              ),
                              trailing: status == 'due' || status == 'missed'
                                  ? TextButton(
                                      onPressed: () => _logDose(dose),
                                      child: const Text('Log'),
                                    )
                                  : null,
                            );
                          }).toList(),
                        ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => DailyScheduleScreen(
                            initialPetId: selectedPet?.id,
                          ),
                        ),
                      );
                      await _refresh();
                    },
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: const Text('Open full daily schedule'),
                  ),
                ),
                if (stats.lowStockMedications.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  PawPulseCard(
                    icon: Icons.inventory_2_outlined,
                    title: 'Refill alerts',
                    subtitle:
                        '${stats.lowStockMedications.length} medication(s) running low',
                    child: Column(
                      children: stats.lowStockMedications.map((med) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.warning_amber_rounded,
                            color: scheme.error,
                          ),
                          title: Text(med.name),
                          subtitle: Text('Remaining: ${med.inventoryLabel}'),
                          trailing: TextButton(
                            onPressed: () async {
                              if (med.id == null) return;
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => MedicationDetailScreen(
                                    medicationId: med.id!,
                                  ),
                                ),
                              );
                              await _refresh();
                            },
                            child: const Text('View'),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                if (missedDoses.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  PawPulseCard(
                    icon: Icons.warning_amber_rounded,
                    title: 'Missed doses',
                    subtitle: 'Follow your vet\'s instructions — never double a dose without advice',
                    child: Column(
                      children: missedDoses.take(5).map((dose) {
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.error_outline_rounded,
                            color: scheme.error,
                          ),
                          title: Text(
                            '${dose.petName} • ${dose.medication.name}',
                          ),
                          subtitle: Text(
                            '${dose.scheduledDate} ${dose.scheduledTime} • Missed',
                          ),
                          trailing: Wrap(
                            spacing: 4,
                            children: [
                              TextButton(
                                onPressed: () =>
                                    _logDose(dose, initialStatus: 'given'),
                                child: const Text('Taken'),
                              ),
                              TextButton(
                                onPressed: () =>
                                    _logDose(dose, initialStatus: 'skipped'),
                                child: const Text('Skip'),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                PawPulseCard(
                  icon: Icons.notifications_active_outlined,
                  title: 'Upcoming reminders',
                  subtitle: hasMeds
                      ? 'Reminders follow your medication schedules'
                      : 'No reminders yet',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasMeds
                            ? 'Medication reminders are scheduled from each medication\'s saved times.'
                            : 'Reminders will be available after you add a medication schedule.',
                      ),
                      const SizedBox(height: 12),
                      PawPulsePrimaryButton(
                        label: 'Go to Medications',
                        icon: Icons.medication_outlined,
                        onPressed: () => widget.onNavigate?.call(2),
                      ),
                    ],
                  ),
                ),
                if (!hasPets) ...[
                  const SizedBox(height: 16),
                  PawPulseCard(
                    icon: Icons.pets_rounded,
                    title: 'Add your first pet',
                    subtitle: 'Start with a pet profile',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Create a pet profile so PawPulse can organize medicines and reminders for the right companion.',
                        ),
                        const SizedBox(height: 12),
                        PawPulsePrimaryButton(
                          label: 'Add pet',
                          icon: Icons.add_rounded,
                          onPressed: () => widget.onNavigate?.call(1),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                PawPulseCard(
                  icon: Icons.favorite_rounded,
                  title: 'Quick actions',
                  subtitle: 'Common tasks',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: () => widget.onNavigate?.call(1),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add pet'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => widget.onNavigate?.call(2),
                        icon: const Icon(Icons.add_alarm_rounded),
                        label: const Text('Add medication'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => widget.onNavigate?.call(3),
                        icon: const Icon(Icons.history_rounded),
                        label: const Text('View history'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => widget.onNavigate?.call(4),
                        icon: const Icon(Icons.person_outline_rounded),
                        label: const Text('Profile'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DashboardData {
  const _DashboardData({
    required this.stats,
    required this.todayDoses,
    required this.missedDoses,
  });
  final DashboardStats stats;
  final List<ScheduledDose> todayDoses;
  final List<ScheduledDose> missedDoses;
}
