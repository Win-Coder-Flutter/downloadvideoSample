import 'dart:convert';
// import 'package:offline_test/models/module_offline_model.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:video1/models/module_offline_model.dart';

class ModuleDBHelper {
  static final ModuleDBHelper _instance = ModuleDBHelper._internal();
  factory ModuleDBHelper() => _instance;
  ModuleDBHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'modules.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE modules (
            id INTEGER PRIMARY KEY,
            json_data TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertModule(ModuleOfflineModel module) async {
    final db = await database;
    return await db.insert('modules', {
      'id': module.id,
      'json_data': jsonEncode(module.toJson()),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<ModuleOfflineModel>> getModules() async {
    final db = await database;
    final maps = await db.query('modules', orderBy: 'id DESC');
    return maps.map((e) {
      final jsonMap = jsonDecode(e['json_data'] as String);
      return ModuleOfflineModel.fromJson(jsonMap);
    }).toList();
  }

  Future<int> updateModule(ModuleOfflineModel module) async {
    final db = await database;
    return await db.update(
      'modules',
      {'json_data': jsonEncode(module.toJson())},
      where: 'id = ?',
      whereArgs: [module.id],
    );
  }

  Future<int> deleteModule(int id) async {
    final db = await database;
    return await db.delete('modules', where: 'id = ?', whereArgs: [id]);
  }
}
