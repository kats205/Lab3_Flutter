import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('profile.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE profile (
        id INTEGER PRIMARY KEY,
        about_me TEXT,
        has_resume INTEGER,
        experiences TEXT,
        educations TEXT,
        skills TEXT,
        languages TEXT,
        appreciations TEXT
      )
    ''');
    
    // Insert initial empty profile
    await db.insert('profile', {
      'id': 1,
      'about_me': '',
      'has_resume': 0,
      'experiences': '[]',
      'educations': '[]',
      'skills': '[]',
      'languages': '[]',
      'appreciations': '[]'
    });
  }

  Future<Map<String, dynamic>> getProfile() async {
    final db = await instance.database;
    final maps = await db.query('profile', where: 'id = ?', whereArgs: [1]);
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return {};
  }

  Future<int> updateProfile(Map<String, dynamic> profile) async {
    final db = await instance.database;
    return db.update(
      'profile',
      profile,
      where: 'id = ?',
      whereArgs: [1],
    );
  }
}
