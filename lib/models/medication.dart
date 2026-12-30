class Medication {
  final int? id;
  final String name;
  final String dosage;
  final String scheduleTime;
  final String frequency;
  final String? instructions;
  final bool isActive;
  final DateTime createdAt;

  const Medication({
    this.id,
    required this.name,
    required this.dosage,
    required this.scheduleTime,
    required this.frequency,
    this.instructions,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'schedule_time': scheduleTime,
      'frequency': frequency,
      'instructions': instructions,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Medication.fromMap(Map<String, dynamic> map) {
    return Medication(
      id: map['id'] as int?,
      name: map['name'] as String,
      dosage: map['dosage'] as String,
      scheduleTime: map['schedule_time'] as String,
      frequency: map['frequency'] as String,
      instructions: map['instructions'] as String?,
      isActive: map['is_active'] == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
