import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/home/models/location_model.dart';
import '../utils/app_logger.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();

    final path = join(
      databasePath,
      'location_tracker.db',
    );

    AppLogger.info("Initializing SQLite Database");

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE locations(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        latitude REAL,
        longitude REAL,
        accuracy REAL,
        timestamp TEXT
      )
    ''');

    AppLogger.info("Locations table created");
  }

  Future<int> insertLocation(LocationModel location) async {
    final db = await database;

    return await db.insert(
      'locations',
      location.toMap(),
    );
  }

  Future<List<LocationModel>> getLocations() async {
    final db = await database;

    final result = await db.query(
      'locations',
      orderBy: 'id DESC',
    );

    return result
        .map(
          (e) => LocationModel.fromMap(e),
        )
        .toList();
  }
}