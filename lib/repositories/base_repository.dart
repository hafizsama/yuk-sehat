import 'package:sqflite/sqflite.dart';

import '../core/database/database_helper.dart';

abstract class BaseRepository<T> {
  final String tableName;

  BaseRepository(this.tableName);

  Future<Database> get database => DatabaseHelper.instance.database;

  T fromMap(Map<String, dynamic> map);

  Map<String, dynamic> toMap(T item);

  Future<int> insert(T item) async {
    final db = await database;
    final data = Map<String, dynamic>.from(toMap(item));

    data.remove('id');

    return await db.insert(
      tableName,
      data,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<T>> getAll({
    String? where,
    List<Object?>? whereArgs,
    String? orderBy,
    int? limit,
  }) async {
    final db = await database;

    final result = await db.query(
      tableName,
      where: where,
      whereArgs: whereArgs,
      orderBy: orderBy ?? 'id DESC',
      limit: limit,
    );

    return result.map(fromMap).toList();
  }

  Future<T?> getById(int id) async {
    final result = await getAll(where: 'id = ?', whereArgs: [id], limit: 1);

    return result.isEmpty ? null : result.first;
  }

  Future<int> update(int id, T item) async {
    final db = await database;
    final data = Map<String, dynamic>.from(toMap(item));

    data.remove('id');

    return await db.update(tableName, data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> delete(int id) async {
    final db = await database;

    return await db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAll() async {
    final db = await database;
    return await db.delete(tableName);
  }

  Future<int> count() async {
    final db = await database;

    final result = await db.rawQuery('SELECT COUNT(*) FROM $tableName');

    return Sqflite.firstIntValue(result) ?? 0;
  }
}
