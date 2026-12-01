import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import 'seed_data.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _databaseName = 'order_planner.db';
  static const int _databaseVersion = 1;

  static const String foodItemsTable = 'food_items';
  static const String orderPlansTable = 'order_plans';
  static const String orderPlanItemsTable = 'order_plan_items';

  Database? _database;

  Future<Database> get database async {
    _database ??= await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final path = join(await getDatabasesPath(), _databaseName);
    return openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createTablesAndSeed,
    );
  }

  Future<void> _createTablesAndSeed(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $foodItemsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        cost REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $orderPlansTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_date TEXT NOT NULL UNIQUE,
        target_cost REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $orderPlanItemsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL,
        food_item_id INTEGER,
        food_name TEXT NOT NULL,
        food_cost REAL NOT NULL,
        FOREIGN KEY (plan_id) REFERENCES $orderPlansTable (id)
          ON DELETE CASCADE,
        FOREIGN KEY (food_item_id) REFERENCES $foodItemsTable (id)
          ON DELETE SET NULL
      )
    ''');

    final batch = db.batch();
    for (final item in seedFoodItems) {
      batch.insert(foodItemsTable, item.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<List<FoodItem>> getAllFoodItems() async {
    final db = await database;
    final rows = await db.query(foodItemsTable, orderBy: 'name COLLATE NOCASE');
    return rows.map(FoodItem.fromMap).toList();
  }
}
