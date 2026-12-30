import '../models/health_goal.dart';
import 'base_repository.dart';

class GoalRepository extends BaseRepository<HealthGoal> {
  GoalRepository() : super('health_goals');

  @override
  HealthGoal fromMap(Map<String, dynamic> map) {
    return HealthGoal.fromMap(map);
  }

  @override
  Map<String, dynamic> toMap(HealthGoal item) {
    return item.toMap();
  }

  Future<List<HealthGoal>> getActiveGoals() async {
    return getAll(where: 'is_active = ?', whereArgs: [1], orderBy: 'id DESC');
  }

  Future<HealthGoal?> getGoalByType(String goalType) async {
    final result = await getAll(
      where: 'goal_type = ? AND is_active = ?',
      whereArgs: [goalType, 1],
      limit: 1,
    );

    return result.isEmpty ? null : result.first;
  }

  Future<int> saveGoal(HealthGoal goal) async {
    if (!goal.targetValue.isFinite || goal.targetValue <= 0) {
      throw ArgumentError('Target harus berupa angka positif.');
    }

    final db = await database;

    return db.transaction((txn) async {
      final existing = await txn.query(
        tableName,
        where: 'goal_type = ?',
        whereArgs: [goal.goalType],
        orderBy: 'id DESC',
        limit: 1,
      );

      final data = goal.toMap();
      data.remove('id');

      if (existing.isEmpty) {
        return txn.insert(tableName, data);
      }

      final id = existing.first['id'] as int;

      await txn.update(tableName, data, where: 'id = ?', whereArgs: [id]);

      return id;
    });
  }

  Future<int> deactivateGoal(int id) async {
    final db = await database;

    return db.update(
      tableName,
      {'is_active': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
