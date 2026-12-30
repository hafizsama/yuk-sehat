class UserProfile {
  final int? id;
  final String name;
  final String? gender;
  final DateTime? birthDate;
  final double? height;
  final double? weight;
  final DateTime createdAt;

  const UserProfile({
    this.id,
    required this.name,
    this.gender,
    this.birthDate,
    this.height,
    this.weight,
    required this.createdAt,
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
      'name': name,
      'gender': gender,
      'birth_date': birthDate?.toIso8601String(),
      'height': height,
      'weight': weight,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as int?,
      name: map['name'] as String,
      gender: map['gender'] as String?,
      birthDate: map['birth_date'] == null
          ? null
          : DateTime.parse(map['birth_date'] as String),
      height: (map['height'] as num?)?.toDouble(),
      weight: (map['weight'] as num?)?.toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
