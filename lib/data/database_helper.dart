import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/food_item.dart';
import '../models/order_plan.dart';
import '../utils/formatters.dart';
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

  Future<int> insertFoodItem(FoodItem item) async {
    final db = await database;
    return db.insert(foodItemsTable, item.toMap());
  }

  Future<int> updateFoodItem(FoodItem item) async {
    final db = await database;
    return db.update(
      foodItemsTable,
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteFoodItem(int id) async {
    final db = await database;
    return db.delete(foodItemsTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertOrderPlan(OrderPlan plan) async {
    final db = await database;
    return db.transaction((txn) async {
      final planId = await txn.insert(orderPlansTable, plan.toMap());
      await _insertPlanItems(txn, planId, plan.items);
      return planId;
    });
  }

  Future<OrderPlan?> getOrderPlanByDate(DateTime date) async {
    final db = await database;
    final rows = await db.query(
      orderPlansTable,
      where: 'plan_date = ?',
      whereArgs: [toStorageDate(date)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _buildPlan(db, rows.first);
  }

  Future<List<OrderPlan>> getAllOrderPlans() async {
    final db = await database;
    final rows = await db.query(orderPlansTable, orderBy: 'plan_date DESC');
    final plans = <OrderPlan>[];
    for (final row in rows) {
      plans.add(await _buildPlan(db, row));
    }
    return plans;
  }

  Future<void> updateOrderPlan(OrderPlan plan) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        orderPlansTable,
        plan.toMap(),
        where: 'id = ?',
        whereArgs: [plan.id],
      );
      await txn.delete(
        orderPlanItemsTable,
        where: 'plan_id = ?',
        whereArgs: [plan.id],
      );
      await _insertPlanItems(txn, plan.id!, plan.items);
    });
  }

  Future<int> deleteOrderPlan(int id) async {
    final db = await database;
    return db.delete(orderPlansTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> _insertPlanItems(
    DatabaseExecutor executor,
    int planId,
    List<PlanItem> items,
  ) async {
    final batch = executor.batch();
    for (final item in items) {
      batch.insert(orderPlanItemsTable, item.toMap(planId));
    }
    await batch.commit(noResult: true);
  }

  Future<OrderPlan> _buildPlan(
    DatabaseExecutor executor,
    Map<String, Object?> planRow,
  ) async {
    final itemRows = await executor.query(
      orderPlanItemsTable,
      where: 'plan_id = ?',
      whereArgs: [planRow['id']],
      orderBy: 'id',
    );
    return OrderPlan.fromMap(planRow, itemRows.map(PlanItem.fromMap).toList());
  }
}
