import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../constants/app_constants.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(databasePath, AppConstants.databaseName);

    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    final batch = db.batch();

    // 1. Profil pengguna
    batch.execute('''
      CREATE TABLE user_profiles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        gender TEXT,
        birth_date TEXT,
        height REAL,
        weight REAL,
        created_at TEXT NOT NULL
      )
    ''');

    // 2. Catatan kesehatan
    batch.execute('''
      CREATE TABLE health_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        weight REAL,
        height REAL,
        systolic INTEGER,
        diastolic INTEGER,
        heart_rate INTEGER,
        temperature REAL,
        notes TEXT,
        recorded_at TEXT NOT NULL
      )
    ''');

    // 3. Konsumsi air
    batch.execute('''
      CREATE TABLE water_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount INTEGER NOT NULL CHECK(amount > 0),
        recorded_at TEXT NOT NULL
      )
    ''');

    // 4. Riwayat tidur
    batch.execute('''
      CREATE TABLE sleep_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sleep_time TEXT NOT NULL,
        wake_time TEXT NOT NULL,
        quality INTEGER NOT NULL
          CHECK(quality BETWEEN 1 AND 5),
        notes TEXT
      )
    ''');

    // 5. Aktivitas fisik
    batch.execute('''
      CREATE TABLE activity_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        activity_type TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        steps INTEGER,
        calories REAL,
        notes TEXT,
        recorded_at TEXT NOT NULL
      )
    ''');

    // 6. Jadwal obat
    batch.execute('''
      CREATE TABLE medications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        schedule_time TEXT NOT NULL,
        frequency TEXT NOT NULL,
        instructions TEXT,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    // 7. Catatan gejala
    batch.execute('''
      CREATE TABLE symptom_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        symptom TEXT NOT NULL,
        severity INTEGER NOT NULL
          CHECK(severity BETWEEN 1 AND 5),
        notes TEXT,
        recorded_at TEXT NOT NULL
      )
    ''');

    // 8. Suasana hati
    batch.execute('''
      CREATE TABLE mood_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mood_level INTEGER NOT NULL
          CHECK(mood_level BETWEEN 1 AND 5),
        notes TEXT,
        recorded_at TEXT NOT NULL
      )
    ''');

    // 9. Target kesehatan
    batch.execute('''
      CREATE TABLE health_goals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        goal_type TEXT NOT NULL,
        target_value REAL NOT NULL,
        unit TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    // Index untuk mempercepat pencarian riwayat
    batch.execute('''
      CREATE INDEX idx_health_records_date
      ON health_records(recorded_at)
    ''');

    batch.execute('''
      CREATE INDEX idx_water_logs_date
      ON water_logs(recorded_at)
    ''');

    batch.execute('''
      CREATE INDEX idx_sleep_logs_date
      ON sleep_logs(sleep_time)
    ''');

    batch.execute('''
      CREATE INDEX idx_activity_logs_date
      ON activity_logs(recorded_at)
    ''');

    batch.execute('''
      CREATE INDEX idx_symptom_logs_date
      ON symptom_logs(recorded_at)
    ''');

    batch.execute('''
      CREATE INDEX idx_mood_logs_date
      ON mood_logs(recorded_at)
    ''');

    await batch.commit(noResult: true);
  }

  // Memeriksa daftar tabel database
  Future<List<String>> getTableNames() async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT name FROM sqlite_master
      WHERE type = 'table'
      AND name NOT LIKE 'sqlite_%'
      AND name != 'android_metadata'
      ORDER BY name
    ''');

    return result.map((row) => row['name'] as String).toList();
  }

  // Menghapus seluruh data pengguna
  Future<void> clearAllData() async {
    final db = await database;

    await db.transaction((txn) async {
      final batch = txn.batch();

      batch.delete('user_profiles');
      batch.delete('health_records');
      batch.delete('water_logs');
      batch.delete('sleep_logs');
      batch.delete('activity_logs');
      batch.delete('medications');
      batch.delete('symptom_logs');
      batch.delete('mood_logs');
      batch.delete('health_goals');

      await batch.commit(noResult: true);
    });
  }

  // Menutup koneksi database
  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
