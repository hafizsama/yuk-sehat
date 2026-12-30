import '../models/mood_log.dart';
import 'base_repository.dart';

class MoodRepository extends BaseRepository<MoodLog> {
  MoodRepository() : super('mood_logs');

  @override
  MoodLog fromMap(Map<String, dynamic> map) {
    return MoodLog.fromMap(map);
  }

  @override
  Map<String, dynamic> toMap(MoodLog item) {
    return item.toMap();
  }

  Future<List<MoodLog>> getMoodHistory() async {
    return getAll(orderBy: 'id DESC');
  }

  Future<MoodLog?> getLatestMood() async {
    final result = await getAll(orderBy: 'id DESC', limit: 1);

    return result.isEmpty ? null : result.first;
  }

  Future<int> addMood(MoodLog mood) async {
    return insert(mood);
  }

  Future<int> deleteMood(int id) async {
    return delete(id);
  }
}
