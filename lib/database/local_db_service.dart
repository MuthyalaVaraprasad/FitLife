import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDbService {
  static final LocalDbService instance = LocalDbService._init();
  static Database? _database;

  LocalDbService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fitlife.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // 1. Users Table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        age INTEGER,
        gender TEXT,
        height REAL,
        weight REAL,
        fitnessGoals TEXT,
        profileImage TEXT,
        streakDays INTEGER,
        remindersEnabled INTEGER
      )
    ''');

    // 2. Workouts Table
    await db.execute('''
      CREATE TABLE workouts (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        durationMinutes INTEGER NOT NULL,
        caloriesBurned INTEGER NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        heartRateHistory TEXT
      )
    ''');

    // 3. Activities Table
    await db.execute('''
      CREATE TABLE activities (
        id TEXT PRIMARY KEY,
        steps INTEGER NOT NULL,
        caloriesBurned INTEGER NOT NULL,
        distance REAL NOT NULL,
        durationMinutes INTEGER NOT NULL,
        date TEXT NOT NULL,
        type TEXT NOT NULL
      )
    ''');

    // 4. Goals Table
    await db.execute('''
      CREATE TABLE goals (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        targetValue REAL NOT NULL,
        currentValue REAL NOT NULL,
        type TEXT NOT NULL,
        status TEXT NOT NULL,
        dateCreated TEXT NOT NULL
      )
    ''');

    // 5. Achievements Table
    await db.execute('''
      CREATE TABLE achievements (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        iconCode INTEGER NOT NULL,
        isUnlocked INTEGER NOT NULL,
        xpPoints INTEGER NOT NULL
      )
    ''');

    // 6. Water Logs Table
    await db.execute('''
      CREATE TABLE water_logs (
        id TEXT PRIMARY KEY,
        amountMl INTEGER NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    // 7. Notifications Table
    await db.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        isRead INTEGER NOT NULL
      )
    ''');

    // 8. Body Stats Table
    await db.execute('''
      CREATE TABLE body_stats (
        id TEXT PRIMARY KEY,
        weightKg REAL NOT NULL,
        heightCm REAL NOT NULL,
        bodyFatPercentage REAL NOT NULL,
        muscleMassKg REAL NOT NULL,
        waterIntakeLiters REAL NOT NULL,
        caloriesIntake INTEGER NOT NULL,
        sleepHours REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');
  }

  // Sample User Insert Helper
  Future<void> saveUser(Map<String, dynamic> userMap) async {
    final db = await database;
    await db.insert('users', userMap, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Sample Workout CRUD Helpers
  Future<void> insertWorkout(Map<String, dynamic> workoutMap) async {
    final db = await database;
    await db.insert('workouts', workoutMap, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Map<String, dynamic>>> queryAllWorkouts() async {
    final db = await database;
    return await db.query('workouts', orderBy: 'date DESC');
  }

  Future<void> deleteWorkout(String id) async {
    final db = await database;
    await db.delete('workouts', where: 'id = ?', whereArgs: [id]);
  }

  // Close connection
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}
