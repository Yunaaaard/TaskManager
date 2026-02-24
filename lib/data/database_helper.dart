import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:task_manager/models/task.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;
  static DatabaseFactory? _databaseFactory;

  /// Call this once before using the database (for web support).
  static void setDatabaseFactory(DatabaseFactory factory) {
    _databaseFactory = factory;
  }

  DatabaseFactory get _dbFactory => _databaseFactory ?? databaseFactory;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    if (kIsWeb) {
      return await _dbFactory.openDatabase(
        'task_manager.db',
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: _onCreate,
        ),
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'task_manager.db');

    // Print the database path so you can find it for DB Browser
    debugPrint('Database path: $path');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  // ── CREATE ──
  Future<int> insertTask(Task task) async {
    final db = await database;
    final map = task.toMap();
    await db.rawInsert(
      'INSERT INTO tasks (title, description, isCompleted, createdAt) VALUES (?, ?, ?, ?)',
      [map['title'], map['description'], map['isCompleted'], map['createdAt']],
    );
    // Get the last inserted id
    final result = await db.rawQuery('SELECT last_insert_rowid() as id');
    return result.first['id'] as int;
  }

  // ── READ ALL ──
  Future<List<Task>> getTasks() async {
    final db = await database;
    final maps = await db.rawQuery('SELECT * FROM tasks ORDER BY createdAt DESC');
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  // ── READ ONE ──
  Future<Task?> getTask(int id) async {
    final db = await database;
    final maps = await db.rawQuery('SELECT * FROM tasks WHERE id = ?', [id]);
    if (maps.isEmpty) return null;
    return Task.fromMap(maps.first);
  }

  // ── UPDATE ──
  Future<int> updateTask(Task task) async {
    final db = await database;
    final map = task.toMap();
    return await db.rawUpdate(
      'UPDATE tasks SET title = ?, description = ?, isCompleted = ?, createdAt = ? WHERE id = ?',
      [map['title'], map['description'], map['isCompleted'], map['createdAt'], task.id],
    );
  }

  // ── DELETE ──
  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.rawDelete('DELETE FROM tasks WHERE id = ?', [id]);
  }

  // ── TOGGLE COMPLETE ──
  Future<int> toggleTaskComplete(int id, bool isCompleted) async {
    final db = await database;
    return await db.rawUpdate(
      'UPDATE tasks SET isCompleted = ? WHERE id = ?',
      [isCompleted ? 1 : 0, id],
    );
  }
}
