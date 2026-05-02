import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart' as tx;
import '../models/category.dart';
import '../models/budget.dart';
import '../models/assets.dart';
import '../models/liabilities.dart';
import '../models/note.dart';
import '../models/goal.dart';

class DatabaseService {
  static Database? _db;
  static String currentDbName = 'finance.db';

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB(currentDbName);
    return _db!;
  }

  static Future<void> switchDatabase(String name) async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
    currentDbName = name;
    _db = await _initDB(currentDbName);
  }

  static Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  static Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE transactions ADD COLUMN receiptPath TEXT');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE goals (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          targetAmount REAL NOT NULL,
          savedAmount REAL NOT NULL,
          deadline TEXT,
          color TEXT NOT NULL,
          icon TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 4) {
      await db.execute('DROP TABLE IF EXISTS notes');
      await db.execute('''
        CREATE TABLE notes (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          date TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 5) {
      try {
        await db.execute('ALTER TABLE categories ADD COLUMN isIncome INTEGER NOT NULL DEFAULT 0');
      } catch (_) {
        // Column may already exist
      }
    }
  }

  static Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        description TEXT NOT NULL,
        isIncome INTEGER NOT NULL,
        receiptPath TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        parentId TEXT,
        icon TEXT NOT NULL,
        color TEXT NOT NULL,
        isIncome INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id TEXT PRIMARY KEY,
        categoryId TEXT NOT NULL,
        amount REAL NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE assets (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        value REAL NOT NULL,
        type TEXT NOT NULL,
        description TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE liabilities (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        dueDate TEXT NOT NULL,
        type TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE notes (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE goals (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        targetAmount REAL NOT NULL,
        savedAmount REAL NOT NULL,
        deadline TEXT,
        color TEXT NOT NULL,
        icon TEXT NOT NULL
      )
    ''');
  }

  // ========== TRANSACTIONS ==========
  static Future<List<tx.Transaction>> getTransactions() async {
    final db = await database;
    final maps = await db.query('transactions', orderBy: 'date DESC');
    return maps.map((m) => tx.Transaction.fromMap(m)).toList();
  }

  static Future<void> insertTransaction(tx.Transaction t) async {
    final db = await database;
    await db.insert('transactions', t.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> updateTransaction(tx.Transaction t) async {
    final db = await database;
    await db.update('transactions', t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }

  static Future<void> deleteTransaction(String id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // ========== CATEGORIES ==========
  static Future<List<Category>> getCategories() async {
    final db = await database;
    final maps = await db.query('categories');
    return maps.map((m) => Category.fromMap(m)).toList();
  }

  static Future<void> insertCategory(Category c) async {
    final db = await database;
    await db.insert('categories', c.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> deleteCategory(String id) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ========== BUDGETS ==========
  static Future<List<Budget>> getBudgets() async {
    final db = await database;
    final maps = await db.query('budgets');
    return maps.map((m) => Budget.fromMap(m)).toList();
  }

  static Future<void> insertBudget(Budget b) async {
    final db = await database;
    await db.insert('budgets', b.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> deleteBudget(String id) async {
    final db = await database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  // ========== ASSETS ==========
  static Future<List<Asset>> getAssets() async {
    final db = await database;
    final maps = await db.query('assets');
    return maps.map((m) => Asset.fromMap(m)).toList();
  }

  static Future<void> insertAsset(Asset a) async {
    final db = await database;
    await db.insert('assets', a.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> updateAsset(Asset a) async {
    final db = await database;
    await db.update('assets', a.toMap(), where: 'id = ?', whereArgs: [a.id]);
  }

  static Future<void> deleteAsset(String id) async {
    final db = await database;
    await db.delete('assets', where: 'id = ?', whereArgs: [id]);
  }

  // ========== LIABILITIES ==========
  static Future<List<Liability>> getLiabilities() async {
    final db = await database;
    final maps = await db.query('liabilities');
    return maps.map((m) => Liability.fromMap(m)).toList();
  }

  static Future<void> insertLiability(Liability l) async {
    final db = await database;
    await db.insert('liabilities', l.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> updateLiability(Liability l) async {
    final db = await database;
    await db.update('liabilities', l.toMap(), where: 'id = ?', whereArgs: [l.id]);
  }

  static Future<void> deleteLiability(String id) async {
    final db = await database;
    await db.delete('liabilities', where: 'id = ?', whereArgs: [id]);
  }

  // ========== NOTES ==========
  static Future<List<Note>> getNotes() async {
    final db = await database;
    final maps = await db.query('notes', orderBy: 'date DESC');
    return maps.map((m) => Note.fromMap(m)).toList();
  }

  static Future<void> insertNote(Note n) async {
    final db = await database;
    await db.insert('notes', n.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> updateNote(Note n) async {
    final db = await database;
    await db.update('notes', n.toMap(), where: 'id = ?', whereArgs: [n.id]);
  }

  static Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
  }
  // ========== GOALS ==========
  static Future<List<Goal>> getGoals() async {
    final db = await database;
    final maps = await db.query('goals');
    return maps.map((m) => Goal.fromMap(m)).toList();
  }

  static Future<void> insertGoal(Goal g) async {
    final db = await database;
    await db.insert('goals', g.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> updateGoal(Goal g) async {
    final db = await database;
    await db.update('goals', g.toMap(), where: 'id = ?', whereArgs: [g.id]);
  }

  static Future<void> deleteGoal(String id) async {
    final db = await database;
    await db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }
}
