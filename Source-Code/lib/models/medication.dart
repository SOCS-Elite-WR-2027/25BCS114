class Medication {
  const Medication({
    this.id,
    required this.userId,
    required this.petId,
    required this.name,
    required this.category,
    required this.dosage,
    required this.dosageUnit,
    required this.administrationMethod,
    required this.startDate,
    this.endDate,
    required this.frequency,
    this.frequencyType = 'daily',
    this.scheduleTimes = const [],
    this.scheduleDays = const [],
    this.instructions = '',
    this.veterinarianName = '',
    this.totalQuantity,
    this.remainingQuantity,
    this.lowStockThreshold,
    this.status = 'active',
    required this.createdAt,
  });

  final int? id;
  final int userId;
  final int petId;
  final String name;
  final String category;
  final double dosage;
  final String dosageUnit;
  final String administrationMethod;
  final String startDate; // yyyy-mm-dd
  final String? endDate; // yyyy-mm-dd
  final String frequency; // display label
  final String frequencyType; // once_daily, multiple_daily, weekly, custom
  final List<String> scheduleTimes; // HH:mm
  final List<String> scheduleDays; // Mon..Sun for weekly/custom
  final String instructions;
  final String veterinarianName;
  final double? totalQuantity;
  final double? remainingQuantity;
  final double? lowStockThreshold;
  final String status;
  final String createdAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'pet_id': petId,
        'name': name,
        'category': category,
        'dosage': dosage,
        'dosage_unit': dosageUnit,
        'administration_method': administrationMethod,
        'start_date': startDate,
        'end_date': endDate,
        'frequency': frequency,
        'frequency_type': frequencyType,
        'schedule_times': scheduleTimes.join(','),
        'schedule_days': scheduleDays.join(','),
        'instructions': instructions,
        'veterinarian_name': veterinarianName,
        'total_quantity': totalQuantity,
        'remaining_quantity': remainingQuantity,
        'low_stock_threshold': lowStockThreshold,
        'status': status,
        'created_at': createdAt,
      };

  factory Medication.fromMap(Map<String, Object?> map) => Medication(
        id: map['id'] as int?,
        userId: map['user_id'] as int,
        petId: map['pet_id'] as int,
        name: (map['name'] as String?) ?? '',
        category: (map['category'] as String?) ?? '',
        dosage: (map['dosage'] as num?)?.toDouble() ?? 0,
        dosageUnit: (map['dosage_unit'] as String?) ?? '',
        administrationMethod: (map['administration_method'] as String?) ?? '',
        startDate: (map['start_date'] as String?) ?? '',
        endDate: map['end_date'] as String?,
        frequency: (map['frequency'] as String?) ?? '',
        frequencyType: (map['frequency_type'] as String?) ?? 'daily',
        scheduleTimes: _splitCsv(map['schedule_times'] as String?),
        scheduleDays: _splitCsv(map['schedule_days'] as String?),
        instructions: (map['instructions'] as String?) ?? '',
        veterinarianName: (map['veterinarian_name'] as String?) ?? '',
        totalQuantity: (map['total_quantity'] as num?)?.toDouble(),
        remainingQuantity: (map['remaining_quantity'] as num?)?.toDouble(),
        lowStockThreshold: (map['low_stock_threshold'] as num?)?.toDouble(),
        status: (map['status'] as String?) ?? 'active',
        createdAt: (map['created_at'] as String?) ?? '',
      );

  static List<String> _splitCsv(String? value) {
    if (value == null || value.trim().isEmpty) return const [];
    return value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  String get dosageLabel {
    final d = dosage == dosage.roundToDouble() ? dosage.toStringAsFixed(0) : dosage.toString();
    return '$d $dosageUnit'.trim();
  }

  String get scheduleSummary {
    final times = scheduleTimes.isEmpty ? 'No times set' : scheduleTimes.join(', ');
    switch (frequencyType) {
      case 'once_daily':
        return 'Once daily at $times';
      case 'multiple_daily':
        return 'Daily at $times';
      case 'weekly':
        final days = scheduleDays.isEmpty ? 'Selected days' : scheduleDays.join(', ');
        return 'Weekly ($days) at $times';
      case 'custom':
        final days = scheduleDays.isEmpty ? 'Custom days' : scheduleDays.join(', ');
        return 'Custom ($days) at $times';
      default:
        return frequency.isEmpty ? times : '$frequency • $times';
    }
  }

  bool get isLowStock {
    final remaining = remainingQuantity;
    final threshold = lowStockThreshold;
    if (remaining == null || threshold == null) return false;
    return remaining <= threshold;
  }

  String get inventoryLabel {
    final remaining = remainingQuantity;
    final total = totalQuantity;
    if (remaining == null && total == null) return 'No inventory tracked';
    final r = _fmtNum(remaining);
    final t = _fmtNum(total);
    if (remaining != null && total != null) return '$r / $t left';
    if (remaining != null) return '$r left';
    return '$t total';
  }

  static String _fmtNum(double? v) {
    if (v == null) return '';
    return v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }
}
