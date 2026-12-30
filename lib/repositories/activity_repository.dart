import '../models/activity_log.dart';
import 'base_repository.dart';

class ActivityRepository extends BaseRepository<ActivityLog> {
  ActivityRepository() : super('activity_logs');

  @override
  ActivityLog fromMap(Map<String, dynamic> map) {
    return ActivityLog.fromMap(map);
  }

  @override
  Map<String, dynamic> toMap(ActivityLog item) {
    return item.toMap();
  }

  Future<List<ActivityLog>> getActivityHistory() async {
    return getAll(orderBy: 'id DESC');
  }

  Future<ActivityLog?> getLatestActivity() async {
    final result = await getAll(orderBy: 'id DESC', limit: 1);

    return result.isEmpty ? null : result.first;
  }

  Future<int> addActivity(ActivityLog activity) async {
    return insert(activity);
  }

  Future<int> getTotalActivities() async {
    return count();
  }
}
