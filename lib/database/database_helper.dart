import 'package:path/path.dart';
import 'package:petrack/database/models/graveyard.dart';
import 'package:petrack/database/models/water.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static const _databaseName = "MyDatabase.db";
  static const _databaseVersion = 1;

  /// create the different tables
  static const graveyardTable = 'graveyard_table';
  static const waterTable = 'water_table';
  static const stepsTable = 'steps_table';

  late Database _db;

  // this opens the database (and creates it if it doesn't exist)
  Future<void> init() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    _db = await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  // SQL code to create the database table
  Future _onCreate(Database db, int version) async {
    await db.execute('''
          CREATE TABLE $graveyardTable (
            ${GraveyardField.id} INTEGER PRIMARY KEY AUTOINCREMENT,
            ${GraveyardField.type} TEXT NOT NULL,
            ${GraveyardField.name} TEXT NOT NULL,
            ${GraveyardField.gender} TEXT NOT NULL,
            ${GraveyardField.age} TEXT NOT NULL,
            ${GraveyardField.birthDate} TEXT NOT NULL,
            ${GraveyardField.deathDate} TEXT NOT NULL
          )
          ''');
    await db.execute('''
          CREATE TABLE $waterTable (
            ${WaterField.id} INTEGER PRIMARY KEY AUTOINCREMENT,
            ${WaterField.date} TEXT NOT NULL,
            ${WaterField.waterAmount} DOUBLE NOT NULL
          )
          ''');
    await db.execute('''
          CREATE TABLE $stepsTable (
            ${WaterField.id} INTEGER PRIMARY KEY AUTOINCREMENT,
            ${WaterField.date} TEXT NOT NULL,
            ${WaterField.waterAmount} DOUBLE NOT NULL
          )
          ''');
  }

  // Helper methods

  // Inserts a row in the database where each key in the Map is a column name
  // and the value is the column value. The return value is the id of the
  // inserted row.
  Future<int> insert(Map<String, dynamic> row, String table) async {
    return await _db.insert(table, row);
  }

  // All of the rows are returned as a list of maps, where each map is
  // a key-value list of columns.
  Future<List<Map<String, dynamic>>> queryAllRows(String table) async {
    return await _db.query(table);
  }

  Future<List<Map<String, Object?>>> querySingleRow(
      int id, String table) async {
    return await _db.rawQuery('SELECT * FROM $table WHERE _id=?', [id]);
  }

  // All of the methods (insert, query, update, delete) can also be done using
  // raw SQL commands. This method uses a raw query to give the row count.
  Future<int> queryRowCount(String table) async {
    final results = await _db.rawQuery('SELECT COUNT(*) FROM $table');
    return Sqflite.firstIntValue(results) ?? 0;
  }

  // We are assuming here that the id column in the map is set. The other
  // column values will be used to update the row.
  // Future<int> update(Map<String, dynamic> row, String table) async {
  //   int id = row[WeightField.id];
  //   return await _db.update(
  //     table,
  //     row,
  //     where: '${WeightField.id} = ?',
  //     whereArgs: [id],
  //   );
  // }

  // Deletes the row specified by the id. The number of affected rows is
  // returned. This should be 1 as long as the row exists.
  // Future<int> delete(int id, String table) async {
  //   return await _db.delete(
  //     table,
  //     where: '${WeightField.id} = ?',
  //     whereArgs: [id],
  //   );
  // }
}
