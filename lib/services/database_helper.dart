import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/weight_entry.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'weight_tracker.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE weights(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        weight REAL,
        date TEXT,
        note TEXT,
        bodyFat REAL,
        muscleMass REAL,
        waist REAL,
        neck REAL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Check if table exists
      var tableInfo = await db.rawQuery("SELECT name FROM sqlite_master WHERE type='table' AND name='weights'");
      if (tableInfo.isEmpty) {
        // Table doesn't exist, create it
        await _onCreate(db, newVersion);
      } else {
        // Table exists, add columns individually
        // Use try-catch or column check for extra safety if needed, 
        // but here the tableInfo check covers the main issue.
        await db.execute('ALTER TABLE weights ADD COLUMN bodyFat REAL');
        await db.execute('ALTER TABLE weights ADD COLUMN muscleMass REAL');
        await db.execute('ALTER TABLE weights ADD COLUMN waist REAL');
        await db.execute('ALTER TABLE weights ADD COLUMN neck REAL');
      }
    }
  }

  Future<int> insertEntry(WeightEntry entry) async {
    Database db = await database;
    return await db.insert('weights', entry.toMap());
  }

  Future<List<WeightEntry>> getEntries() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('weights', orderBy: 'date DESC');
    return List.generate(maps.length, (i) => WeightEntry.fromMap(maps[i]));
  }

  Future<int> deleteEntry(int id) async {
    Database db = await database;
    return await db.delete('weights', where: 'id = ?', whereArgs: [id]);
  }
}
