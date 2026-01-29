import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  //creacion de la base de datos localmente 
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('predictions.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE predictions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        created_at TEXT,
        sl REAL,
        sw REAL,
        pl REAL,
        pw REAL,
        label TEXT,
        confidence REAL,
        synced INTEGER DEFAULT 0
      )
    ''');
  }

  Future<int> insertPrediction(Map<String, dynamic> row) async {
    final db = await database;
    return await db.insert('predictions', row);
  }

  Future<List<Map<String, dynamic>>> getAllPredictions() async {
    final db = await database;
    return await db.query('predictions', orderBy: 'created_at DESC');
  }

  Future<List<Map<String, dynamic>>> getUnsyncedPredictions() async {
    final db = await database;
    return await db.query('predictions', where: 'synced = ?', whereArgs: [0]);
  }

  Future<int> markAsSynced(int id) async {
    final db = await database;
    return await db.update(
      'predictions',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Map<String, int>> getLabelCounts() async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT label, COUNT(*) as count
      FROM predictions
      GROUP BY label
    ''');

    Map<String, int> counts = {};
    for (var row in result) {
      counts[row['label'] as String] = row['count'] as int;
    }
    return counts;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}