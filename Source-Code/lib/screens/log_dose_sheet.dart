import 'package:material_ui/material_ui.dart';

import '../models/medication.dart';
import '../services/dose_log_service.dart';

class LogDoseSheet extends StatefulWidget {
  const LogDoseSheet({
    super.key,
    required this.medication,
    this.initialStatus = 'given',
    this.initialWhen,
    this.scheduledTime,
  });

  final Medication medication;
  final String initialStatus;
  final DateTime? initialWhen;
  final String? scheduledTime; // HH:mm

  @override
  State<LogDoseSheet> createState() => _LogDoseSheetState();
}

class _LogDoseSheetState extends State<LogDoseSheet> {
  final _notes = TextEditingController();
  final _service = DoseLogService();
  late String _status;
  late DateTime _when;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _when = widget.initialWhen ?? DateTime.now();
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    if (picked == null) return;
    setState(() {
      _when = DateTime(
        _when.year,
        _when.month,
        _when.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await _service.logDose(
        medication: widget.medication,
        status: _status,
        when: _when,
        notes: _notes.text,
        scheduledTime: widget.scheduledTime,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not log dose: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final med = widget.medication;
    final timeLabel =
        '${_when.hour.toString().padLeft(2, '0')}:${_when.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Log dose', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            '${med.name} • ${med.dosageLabel}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'given',
                label: Text('Given'),
                icon: Icon(Icons.check_circle_outline),
              ),
              ButtonSegment(
                value: 'skipped',
                label: Text('Skipped'),
                icon: Icon(Icons.skip_next_outlined),
              ),
              ButtonSegment(
                value: 'missed',
                label: Text('Missed'),
                icon: Icon(Icons.error_outline),
              ),
            ],
            selected: {_status},
            onSelectionChanged: (v) => setState(() => _status = v.first),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text('Time: $timeLabel')),
              TextButton.icon(
                onPressed: _pickTime,
                icon: const Icon(Icons.schedule),
                label: const Text('Change'),
              ),
            ],
          ),
          TextField(
            controller: _notes,
            decoration: const InputDecoration(labelText: 'Notes (optional)'),
            minLines: 2,
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save log'),
            ),
          ),
        ],
      ),
    );
  }
}
