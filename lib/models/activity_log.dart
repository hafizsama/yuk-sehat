class ActivityLog {
  final int? id;
  final String activityType;
  final int durationMinutes;
  final int? steps;
  final double? calories;
  final String? notes;
  final DateTime recordedAt;

  const ActivityLog({
    this.id,
    required this.activityType,
    required this.durationMinutes,
    this.steps,
    this.calories,
    this.notes,
    required this.recordedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'activity_type': activityType,
      'duration_minutes': durationMinutes,
      'steps': steps,
      'calories': calories,
      'notes': notes,
      'recorded_at': recordedAt.toIso8601String(),
    };
  }

  factory ActivityLog.fromMap(Map<String, dynamic> map) {
    return ActivityLog(
      id: map['id'] as int?,
      activityType: map['activity_type'] as String,
      durationMinutes: map['duration_minutes'] as int,
      steps: map['steps'] as int?,
      calories: (map['calories'] as num?)?.toDouble(),
      notes: map['notes'] as String?,
      recordedAt: DateTime.parse(map['recorded_at'] as String),
    );
  }
}
