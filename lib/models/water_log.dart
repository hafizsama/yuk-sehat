class WaterLog {
  final int? id;
  final int amount;
  final DateTime recordedAt;

  const WaterLog({this.id, required this.amount, required this.recordedAt});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'recorded_at': recordedAt.toIso8601String(),
    };
  }

  factory WaterLog.fromMap(Map<String, dynamic> map) {
    return WaterLog(
      id: map['id'] as int?,
      amount: map['amount'] as int,
      recordedAt: DateTime.parse(map['recorded_at'] as String),
    );
  }
}
