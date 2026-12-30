class HealthRecord {
  final int? id;
  final double? weight;
  final double? height;
  final int? systolic;
  final int? diastolic;
  final int? heartRate;
  final double? temperature;
  final String? notes;
  final DateTime recordedAt;

  const HealthRecord({
    this.id,
    this.weight,
    this.height,
    this.systolic,
    this.diastolic,
    this.heartRate,
    this.temperature,
    this.notes,
    required this.recordedAt,
  });

  double? get bmi {
    final h = height;
    final w = weight;

    if (h == null || w == null || h <= 0 || w <= 0) {
      return null;
    }

    final heightInMeters = h / 100;
    return w / (heightInMeters * heightInMeters);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'weight': weight,
      'height': height,
      'systolic': systolic,
      'diastolic': diastolic,
      'heart_rate': heartRate,
      'temperature': temperature,
      'notes': notes,
      'recorded_at': recordedAt.toIso8601String(),
    };
  }

  factory HealthRecord.fromMap(Map<String, dynamic> map) {
    return HealthRecord(
      id: map['id'] as int?,
      weight: (map['weight'] as num?)?.toDouble(),
      height: (map['height'] as num?)?.toDouble(),
      systolic: map['systolic'] as int?,
      diastolic: map['diastolic'] as int?,
      heartRate: map['heart_rate'] as int?,
      temperature: (map['temperature'] as num?)?.toDouble(),
      notes: map['notes'] as String?,
      recordedAt: DateTime.parse(map['recorded_at'] as String),
    );
  }
}
