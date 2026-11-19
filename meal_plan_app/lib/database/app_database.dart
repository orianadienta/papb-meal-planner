import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../config/app_config.dart';
import '../models/planner_model.dart';

class AppDatabase {
  static const _dbName = AppConfig.dbName;
  static const _dbVersion = 1;
  static const _tablePlanner = 'planner';

  Future<Database>? _dbFuture;

  // database hanya dibuka sekali, pemanggil berikutnya memakai koneksi yang sama
  Future<Database> get database => _dbFuture ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tablePlanner (
            id_planner INTEGER PRIMARY KEY AUTOINCREMENT,
            id_recipe  TEXT NOT NULL,
            title      TEXT NOT NULL,
            image_url  TEXT,
            day        INTEGER NOT NULL,
            meal_type  INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  // tambah entri planner, mengembalikan id_planner yang baru dibuat
  Future<int> insertPlanner(PlannerModel planner) async {
    final db = await database;
    return db.insert(_tablePlanner, planner.toMap());
  }

  // ambil semua entri, urut per hari lalu per meal type
  Future<List<PlannerModel>> getAllPlanner() async {
    final db = await database;
    final rows = await db.query(
      _tablePlanner,
      orderBy: 'day, meal_type, id_planner',
    );
    return rows.map(PlannerModel.fromMap).toList();
  }

  // pindah slot (edit hari / meal type) berdasarkan id_planner
  Future<void> movePlanner(int idPlanner, Day day, MealType type) async {
    final db = await database;
    await db.update(
      _tablePlanner,
      {'day': day.index + 1, 'meal_type': type.index},
      where: 'id_planner = ?',
      whereArgs: [idPlanner],
    );
  }

  // hapus berdasarkan id_planner, bukan id resep
  Future<void> deletePlanner(int idPlanner) async {
    final db = await database;
    await db.delete(
      _tablePlanner,
      where: 'id_planner = ?',
      whereArgs: [idPlanner],
    );
  }
}