import '../models/water_log.dart';
import 'base_repository.dart';

class WaterRepository extends BaseRepository<WaterLog> {
  WaterRepository() : super('water_logs');

  @override
  WaterLog fromMap(Map<String, dynamic> map) {
    return WaterLog.fromMap(map);
  }

  @override
  Map<String, dynamic> toMap(WaterLog item) {
    return item.toMap();
  }

  Future<List<WaterLog>> getLogsByDate(DateTime date) async {
    final localDate = date.toLocal();

    final start = DateTime(localDate.year, localDate.month, localDate.day);

    final end = DateTime(localDate.year, localDate.month, localDate.day + 1);

    return getAll(
      where: 'recorded_at >= ? AND recorded_at < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'recorded_at DESC',
    );
  }

  Future<int> getTotalByDate(DateTime date) async {
    final logs = await getLogsByDate(date);

    return logs.fold<int>(0, (total, log) => total + log.amount);
  }

  Future<int> getTodayTotal() async {
    return getTotalByDate(DateTime.now());
  }

  Future<int> addWater(int amount) async {
    if (amount <= 0) {
      throw ArgumentError('Jumlah air harus lebih dari 0 ml.');
    }

    return insert(WaterLog(amount: amount, recordedAt: DateTime.now()));
  }

  Future<Map<DateTime, int>> getWeeklySummary() async {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    final summary = <DateTime, int>{};

    for (int i = 6; i >= 0; i--) {
      final date = DateTime(today.year, today.month, today.day - i);

      summary[date] = await getTotalByDate(date);
    }

    return summary;
  }
}
