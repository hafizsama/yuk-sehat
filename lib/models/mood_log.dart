class MoodLog {
  final int? id;
  final int moodLevel;
  final String? notes;
  final DateTime recordedAt;

  const MoodLog({
    this.id,
    required this.moodLevel,
    this.notes,
    required this.recordedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'mood_level': moodLevel,
      'notes': notes,
      'recorded_at': recordedAt.toIso8601String(),
    };
  }

  factory MoodLog.fromMap(Map<String, dynamic> map) {
    return MoodLog(
      id: map['id'] as int?,
      moodLevel: map['mood_level'] as int,
      notes: map['notes'] as String?,
      recordedAt: DateTime.parse(map['recorded_at'] as String),
    );
  }
}
