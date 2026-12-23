import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../models/pet.dart';
import '../services/pet_service.dart';
import '../services/report_service.dart';
import '../widgets/paw_pulse_components.dart';

/// Generates, previews, prints, and shares medication PDF reports.
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, this.initialPetId});

  final int? initialPetId;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _petService = PetService();
  final _reportService = ReportService();

  List<Pet> _pets = const [];
  int? _petId;
  DateTime? _fromDate;
  DateTime? _toDate;
  MedicationReportData? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _petId = widget.initialPetId;
    _init();
  }

  Future<void> _init() async {
    try {
      final pets = await _petService.getPetsForCurrentUser();
      final data = await _reportService.loadData(
        petId: _petId,
        fromDate: _fromDate,
        toDate: _toDate,
      );
      if (!mounted) return;
      setState(() {
        _pets = pets;
        _data = data;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load report data: $e';
        _loading = false;
      });
    }
  }

  Future<void> _refreshData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _reportService.loadData(
        petId: _petId,
        fromDate: _fromDate,
        toDate: _toDate,
      );
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not prepare report: $e';
        _loading = false;
      });
    }
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now.add(const Duration(days: 1)),
      initialDateRange: (_fromDate != null && _toDate != null)
          ? DateTimeRange(start: _fromDate!, end: _toDate!)
          : DateTimeRange(
              start: now.subtract(const Duration(days: 30)),
              end: now,
            ),
    );
    if (range == null) return;
    setState(() {
      _fromDate = range.start;
      _toDate = range.end;
    });
    await _refreshData();
  }

  Future<void> _sharePdf() async {
    final data = _data;
    if (data == null) return;
    try {
      final bytes = await _reportService.buildPdf(data);
      final name = _petId == null
          ? 'pawpulse_medication_report.pdf'
          : 'pawpulse_${(data.pets.isNotEmpty ? data.pets.first.name : 'pet').replaceAll(' ', '_').toLowerCase()}_report.pdf';
      await Printing.sharePdf(bytes: bytes, filename: name);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not share PDF: $e')));
    }
  }

  String _fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Medication Report'),
        actions: [
          if (data != null &&
              (data.pets.isNotEmpty || data.medications.isNotEmpty))
            IconButton(
              tooltip: 'Share PDF',
              onPressed: _sharePdf,
              icon: const Icon(Icons.share_rounded),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              children: [
                if (_pets.isNotEmpty)
                  DropdownButtonFormField<int?>(
                    initialValue: _pets.any((p) => p.id == _petId)
                        ? _petId
                        : null,
                    decoration: const InputDecoration(
                      labelText: 'Pet',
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
                      setState(() => _petId = v);
                      _refreshData();
                    },
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickRange,
                        icon: const Icon(Icons.date_range_rounded),
                        label: Text(
                          (_fromDate != null && _toDate != null)
                              ? '${_fmt(_fromDate!)} → ${_fmt(_toDate!)}'
                              : 'All dates',
                        ),
                      ),
                    ),
                    if (_fromDate != null || _toDate != null) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Clear date range',
                        onPressed: () {
                          setState(() {
                            _fromDate = null;
                            _toDate = null;
                          });
                          _refreshData();
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: PawPulseCard(
                      icon: Icons.error_outline_rounded,
                      title: 'Report error',
                      subtitle: 'Could not generate report',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_error!),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: _refreshData,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : (data == null ||
                      (data.pets.isEmpty &&
                          data.medications.isEmpty &&
                          data.logs.isEmpty))
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: const [
                      PawPulseCard(
                        icon: Icons.picture_as_pdf_outlined,
                        title: 'No data for report',
                        subtitle: 'Add a pet and medication first',
                        child: Text(
                          'Once you add pets, medications, or dose records, PawPulse can build a shareable PDF report for your veterinarian.',
                        ),
                      ),
                    ],
                  )
                : PdfPreview(
                    canChangePageFormat: false,
                    canChangeOrientation: false,
                    pdfFileName: 'pawpulse_medication_report.pdf',
                    build: (_) => _reportService.buildPdf(data),
                    onError: (context, error) => Center(
                      child: Text('Could not render PDF preview: $error'),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
