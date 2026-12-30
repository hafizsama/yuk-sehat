class HealthGoal {
  final int? id;
  final String goalType;
  final double targetValue;
  final String unit;
  final bool isActive;
  final DateTime createdAt;

  const HealthGoal({
    this.id,
    required this.goalType,
    required this.targetValue,
    required this.unit,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'goal_type': goalType,
      'target_value': targetValue,
      'unit': unit,
      'is_active': isActive ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory HealthGoal.fromMap(Map<String, dynamic> map) {
    return HealthGoal(
      id: map['id'] as int?,
      goalType: map['goal_type'] as String,
      targetValue: (map['target_value'] as num).toDouble(),
      unit: map['unit'] as String,
      isActive: map['is_active'] == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
