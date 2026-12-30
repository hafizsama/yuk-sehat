import '../models/sleep_log.dart';
import 'base_repository.dart';

class SleepRepository extends BaseRepository<SleepLog> {
  SleepRepository() : super('sleep_logs');

  @override
  SleepLog fromMap(Map<String, dynamic> map) {
    return SleepLog.fromMap(map);
  }

  @override
  Map<String, dynamic> toMap(SleepLog item) {
    return item.toMap();
  }

  Future<SleepLog?> getLatestSleep() async {
    final result = await getAll(orderBy: 'wake_time DESC', limit: 1);

    return result.isEmpty ? null : result.first;
  }

  Future<List<SleepLog>> getLogsByDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);

    final end = DateTime(date.year, date.month, date.day + 1);

    return getAll(
      where: 'wake_time >= ? AND wake_time < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'wake_time DESC',
    );
  }

  Future<double> getTotalSleepHours(DateTime date) async {
    final logs = await getLogsByDate(date);

    return logs.fold<double>(0, (total, log) => total + log.durationHours);
  }

  Future<int> addSleep(SleepLog log) async {
    if (!log.wakeTime.isAfter(log.sleepTime)) {
      throw ArgumentError('Waktu bangun harus setelah waktu tidur.');
    }

    if (log.quality < 1 || log.quality > 5) {
      throw ArgumentError('Kualitas tidur harus antara 1 dan 5.');
    }

    return insert(log);
  }

  Future<Map<DateTime, double>> getWeeklySummary() async {
    final now = DateTime.now();
    final summary = <DateTime, double>{};

    for (int i = 6; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);

      summary[date] = await getTotalSleepHours(date);
    }

    return summary;
  }
}
