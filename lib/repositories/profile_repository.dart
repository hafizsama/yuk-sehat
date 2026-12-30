import '../models/user_profile.dart';
import 'base_repository.dart';

class ProfileRepository extends BaseRepository<UserProfile> {
  ProfileRepository() : super('user_profiles');

  @override
  UserProfile fromMap(Map<String, dynamic> map) {
    return UserProfile.fromMap(map);
  }

  @override
  Map<String, dynamic> toMap(UserProfile item) {
    return item.toMap();
  }

  Future<UserProfile?> getProfile() async {
    final result = await getAll(orderBy: 'id ASC', limit: 1);

    return result.isEmpty ? null : result.first;
  }

  Future<int> saveProfile(UserProfile profile) async {
    final db = await database;

    return db.transaction((txn) async {
      final existing = await txn.query(tableName, orderBy: 'id ASC', limit: 1);

      final data = profile.toMap();
      data.remove('id');

      if (existing.isEmpty) {
        return txn.insert(tableName, data);
      }

      final id = existing.first['id'] as int;

      await txn.update(tableName, data, where: 'id = ?', whereArgs: [id]);

      return id;
    });
  }

  Future<bool> hasProfile() async {
    return await count() > 0;
  }
}
