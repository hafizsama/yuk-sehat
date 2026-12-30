import '../models/health_record.dart';
import 'base_repository.dart';

class HealthRepository extends BaseRepository<HealthRecord> {
  HealthRepository() : super('health_records');

  @override
  HealthRecord fromMap(Map<String, dynamic> map) {
    return HealthRecord.fromMap(map);
  }

  @override
  Map<String, dynamic> toMap(HealthRecord item) {
    return item.toMap();
  }

  Future<HealthRecord?> getLatestRecord() async {
    final result = await getAll(orderBy: 'recorded_at DESC, id DESC', limit: 1);

    return result.isEmpty ? null : result.first;
  }

  Future<List<HealthRecord>> getRecordsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    return getAll(
      where: 'recorded_at >= ? AND recorded_at < ?',
      whereArgs: [
        start.toLocal().toIso8601String(),
        end.toLocal().toIso8601String(),
      ],
      orderBy: 'recorded_at ASC',
    );
  }

  Future<List<HealthRecord>> getWeightHistory() async {
    return getAll(where: 'weight IS NOT NULL', orderBy: 'recorded_at ASC');
  }

  Future<List<HealthRecord>> getBloodPressureHistory() async {
    return getAll(
      where: '''
        systolic IS NOT NULL
        AND diastolic IS NOT NULL
      ''',
      orderBy: 'recorded_at ASC',
    );
  }

  Future<List<HealthRecord>> getHeartRateHistory() async {
    return getAll(where: 'heart_rate IS NOT NULL', orderBy: 'recorded_at ASC');
  }
}
