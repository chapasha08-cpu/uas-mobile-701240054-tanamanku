import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class PlantDatabase {
  static final PlantDatabase instance = PlantDatabase._init();

  static Database? _database;

  PlantDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('tanamanku.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Tabel data tanaman
    await db.execute('''
      CREATE TABLE plants (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        water TEXT NOT NULL,
        note TEXT
      )
    ''');

    // Tabel riwayat perawatan
    await db.execute('''
      CREATE TABLE care (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plantId INTEGER NOT NULL,
        plantName TEXT NOT NULL,
        activity TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE care (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          plantId INTEGER NOT NULL,
          plantName TEXT NOT NULL,
          activity TEXT NOT NULL,
          date TEXT NOT NULL,
          note TEXT
        )
      ''');
    }
  }

  // Mengambil semua data tanaman
  Future<List<Map<String, dynamic>>> getPlants() async {
    final db = await instance.database;

    return await db.query('plants', orderBy: 'id DESC');
  }

  // Menambahkan tanaman
  Future<int> insertPlant(Map<String, dynamic> data) async {
    final db = await instance.database;

    return await db.insert('plants', data);
  }

  // Mengubah data tanaman
  Future<int> updatePlant(Map<String, dynamic> data) async {
    final db = await instance.database;

    return await db.update(
      'plants',
      data,
      where: 'id = ?',
      whereArgs: [data['id']],
    );
  }

  // Menghapus tanaman
  Future<int> deletePlant(int id) async {
    final db = await instance.database;

    return await db.delete('plants', where: 'id = ?', whereArgs: [id]);
  }

  // Menutup database
  Future<void> close() async {
    final db = await instance.database;
    await db.close();
    _database = null;
  }
}
