class SleepLog {
  final int? id;
  final DateTime sleepTime;
  final DateTime wakeTime;
  final int quality;
  final String? notes;

  const SleepLog({
    this.id,
    required this.sleepTime,
    required this.wakeTime,
    required this.quality,
    this.notes,
  });

  int get durationMinutes {
    return wakeTime.difference(sleepTime).inMinutes;
  }

  double get durationHours {
    return durationMinutes / 60;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sleep_time': sleepTime.toIso8601String(),
      'wake_time': wakeTime.toIso8601String(),
      'quality': quality,
      'notes': notes,
    };
  }

  factory SleepLog.fromMap(Map<String, dynamic> map) {
    return SleepLog(
      id: map['id'] as int?,
      sleepTime: DateTime.parse(map['sleep_time'] as String),
      wakeTime: DateTime.parse(map['wake_time'] as String),
      quality: map['quality'] as int,
      notes: map['notes'] as String?,
    );
  }
}
