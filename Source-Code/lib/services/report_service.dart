import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/medication.dart';
import '../models/pet.dart';
import '../models/side_effect.dart';
import '../models/veterinarian.dart';
import 'dose_log_service.dart';
import 'medication_service.dart';
import 'pet_service.dart';
import 'side_effect_service.dart';
import 'veterinarian_service.dart';

class MedicationReportData {
  const MedicationReportData({
    required this.generatedAt,
    required this.pets,
    required this.medications,
    required this.logs,
    required this.sideEffects,
    required this.veterinarians,
    this.fromDate,
    this.toDate,
  });

  final DateTime generatedAt;
  final List<Pet> pets;
  final List<Medication> medications;
  final List<Map<String, Object?>> logs;
  final List<SideEffect> sideEffects;
  final List<Veterinarian> veterinarians;
  final DateTime? fromDate;
  final DateTime? toDate;

  int get givenCount => logs.where((r) => r['status'] == 'given').length;
  int get missedCount => logs.where((r) => r['status'] == 'missed').length;
  int get skippedCount => logs.where((r) => r['status'] == 'skipped').length;
}

class ReportService {
  ReportService({
    PetService? petService,
    MedicationService? medService,
    DoseLogService? doseService,
    SideEffectService? sideEffectService,
    VeterinarianService? vetService,
  }) : _petService = petService ?? PetService(),
       _medService = medService ?? MedicationService(),
       _doseService = doseService ?? DoseLogService(),
       _sideEffectService = sideEffectService ?? SideEffectService(),
       _vetService = vetService ?? VeterinarianService();

  final PetService _petService;
  final MedicationService _medService;
  final DoseLogService _doseService;
  final SideEffectService _sideEffectService;
  final VeterinarianService _vetService;

  Future<MedicationReportData> loadData({
    int? petId,
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final allPets = await _petService.getPetsForCurrentUser();
    final pets = petId == null
        ? allPets
        : allPets.where((p) => p.id == petId).toList();
    final medications = await _medService.getMedications(petId: petId);
    final logs = await _doseService.getRecentLogs(
      petId: petId,
      fromDate: fromDate,
      toDate: toDate,
      limit: 500,
    );
    final sideEffects = await _sideEffectService.getRecent(
      petId: petId,
      fromDate: fromDate,
      toDate: toDate,
      limit: 200,
    );
    final vets = await _vetService.getAll(petId: petId);
    return MedicationReportData(
      generatedAt: DateTime.now(),
      pets: pets,
      medications: medications,
      logs: logs,
      sideEffects: sideEffects,
      veterinarians: vets,
      fromDate: fromDate,
      toDate: toDate,
    );
  }

  Future<Uint8List> buildPdf(MedicationReportData data) async {
    final doc = pw.Document(title: 'PawPulse Medication Report');
    final teal = PdfColor.fromHex('#0E7C7B');
    final lightBg = PdfColor.fromHex('#EDF7F6');
    final petNames = {for (final p in data.pets) p.id: p.name};

    String fmtDate(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    String fmtDateTime(DateTime d) =>
        '${fmtDate(d)} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

    final period = (data.fromDate != null || data.toDate != null)
        ? '${data.fromDate != null ? fmtDate(data.fromDate!) : 'Start'} to ${data.toDate != null ? fmtDate(data.toDate!) : 'Today'}'
        : 'All recorded dates';

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'PawPulse Medication Report',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                    color: teal,
                  ),
                ),
                pw.Text(
                  'Generated: ${fmtDateTime(data.generatedAt)}',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Period: $period',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
            pw.Divider(color: teal, thickness: 1),
          ],
        ),
        footer: (context) => pw.Column(
          children: [
            pw.Divider(color: PdfColors.grey300),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Expanded(
                  child: pw.Text(
                    'PawPulse does not diagnose medical conditions or replace veterinary advice.',
                    style: const pw.TextStyle(
                      fontSize: 8,
                      color: PdfColors.grey600,
                    ),
                  ),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: const pw.TextStyle(
                    fontSize: 8,
                    color: PdfColors.grey600,
                  ),
                ),
              ],
            ),
          ],
        ),
        build: (context) => [
          // Summary Box
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: lightBg,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                _stat('Pets', '${data.pets.length}'),
                _stat('Medications', '${data.medications.length}'),
                _stat('Given', '${data.givenCount}'),
                _stat('Missed', '${data.missedCount}'),
                _stat('Skipped', '${data.skippedCount}'),
                _stat('Side Effects', '${data.sideEffects.length}'),
              ],
            ),
          ),
          pw.SizedBox(height: 14),

          // Pets
          pw.Text(
            'Pet Details',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: teal,
            ),
          ),
          pw.SizedBox(height: 6),
          if (data.pets.isEmpty)
            pw.Text(
              'No pet records available.',
              style: const pw.TextStyle(fontSize: 10),
            )
          else
            ...data.pets.map(
              (p) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 6),
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      '${p.name} (${p.type}${p.breed.isNotEmpty ? ' - ${p.breed}' : ''})',
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Gender: ${p.gender.isEmpty ? 'N/A' : p.gender} | DOB/Age: ${p.ageOrDobLabel} | Weight: ${p.weightKg == null ? 'N/A' : '${p.weightKg} kg'}',
                      style: const pw.TextStyle(fontSize: 9),
                    ),
                    if (p.allergies.trim().isNotEmpty)
                      pw.Text(
                        'Allergies: ${p.allergies}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    if (p.medicalConditions.trim().isNotEmpty)
                      pw.Text(
                        'Medical Conditions: ${p.medicalConditions}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    if (p.notes.trim().isNotEmpty)
                      pw.Text(
                        'Notes: ${p.notes}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                  ],
                ),
              ),
            ),

          if (data.veterinarians.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Text(
              'Veterinarian Contacts',
              style: pw.TextStyle(
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
                color: teal,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(color: teal),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headers: ['Name', 'Clinic', 'Phone', 'Email'],
              data: data.veterinarians
                  .map((v) => [v.name, v.clinicName, v.phone, v.email])
                  .toList(),
            ),
          ],

          pw.SizedBox(height: 12),
          pw.Text(
            'Medications & Schedules',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: teal,
            ),
          ),
          pw.SizedBox(height: 6),
          if (data.medications.isEmpty)
            pw.Text(
              'No medications recorded.',
              style: const pw.TextStyle(fontSize: 10),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(color: teal),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headers: [
                'Pet',
                'Medication',
                'Dosage',
                'Schedule',
                'Dates',
                'Status',
                'Stock',
              ],
              data: data.medications
                  .map(
                    (m) => [
                      petNames[m.petId] ?? 'Pet',
                      m.name,
                      m.dosageLabel,
                      m.scheduleSummary,
                      '${m.startDate}${m.endDate != null && m.endDate!.isNotEmpty ? ' to ${m.endDate}' : ''}',
                      m.status,
                      m.inventoryLabel,
                    ],
                  )
                  .toList(),
            ),

          pw.SizedBox(height: 12),
          pw.Text(
            'Dose Administration History',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: teal,
            ),
          ),
          pw.SizedBox(height: 6),
          if (data.logs.isEmpty)
            pw.Text(
              'No dose records in this period.',
              style: const pw.TextStyle(fontSize: 10),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(color: teal),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headers: ['Date', 'Time', 'Pet', 'Medication', 'Status', 'Notes'],
              data: data.logs
                  .map(
                    (r) => [
                      (r['scheduled_date'] as String?) ?? '',
                      (r['scheduled_time'] as String?) ?? '',
                      (r['pet_name'] as String?) ?? 'Pet',
                      (r['medication_name'] as String?) ?? 'Medication',
                      (r['status'] as String?) ?? '',
                      (r['notes'] as String?) ?? '',
                    ],
                  )
                  .toList(),
            ),

          pw.SizedBox(height: 12),
          pw.Text(
            'Side-Effect Records',
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: teal,
            ),
          ),
          pw.SizedBox(height: 6),
          if (data.sideEffects.isEmpty)
            pw.Text(
              'No side effects recorded in this period.',
              style: const pw.TextStyle(fontSize: 10),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: pw.BoxDecoration(color: teal),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headers: [
                'Date/Time',
                'Pet',
                'Medication',
                'Severity',
                'Symptoms',
                'Notes',
              ],
              data: data.sideEffects
                  .map(
                    (s) => [
                      s.observedAt
                          .replaceFirst('T', ' ')
                          .substring(
                            0,
                            s.observedAt.length >= 16
                                ? 16
                                : s.observedAt.length,
                          ),
                      s.petName ?? 'Pet',
                      s.medicationName ?? 'Medication',
                      s.severity,
                      s.symptoms,
                      s.notes,
                    ],
                  )
                  .toList(),
            ),
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _stat(String label, String value) => pw.Column(
    children: [
      pw.Text(
        value,
        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
      ),
      pw.Text(
        label,
        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
      ),
    ],
  );
}
