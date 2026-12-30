class SymptomLog {
  final int? id;
  final String symptom;
  final int severity;
  final String? notes;
  final DateTime recordedAt;

  const SymptomLog({
    this.id,
    required this.symptom,
    required this.severity,
    this.notes,
    required this.recordedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'symptom': symptom,
      'severity': severity,
      'notes': notes,
      'recorded_at': recordedAt.toIso8601String(),
    };
  }

  factory SymptomLog.fromMap(Map<String, dynamic> map) {
    return SymptomLog(
      id: map['id'] as int?,
      symptom: map['symptom'] as String,
      severity: map['severity'] as int,
      notes: map['notes'] as String?,
      recordedAt: DateTime.parse(map['recorded_at'] as String),
    );
  }
}
