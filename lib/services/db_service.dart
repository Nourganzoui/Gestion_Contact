import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';


class DBService {
  DBService._();
  static final DBService instance = DBService._();

  static const _dbName = 'contacts_app.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<void> init() async {
    if (_db != null) return;
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _dbName);

    _db = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  FutureOr<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // Contacts table
    await db.execute('''
      CREATE TABLE contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT,
        phone TEXT
      )
    ''');
  }

  Database get _database {
    if (_db == null) {
      throw Exception('Database not initialized. Call DBService.instance.init() first.');
    }
    return _db!;
  }

  // ---------------- Users ----------------
  Future<int> addUser(Map<String, dynamic> user) async {
    return await _database.insert('users', user);
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final res = await _database.query('users', where: 'email = ?', whereArgs: [email], limit: 1);
    if (res.isEmpty) return null;
    return res.first;
  }

  // ---------------- Contacts ----------------
  Future<int> addContact(Map<String, dynamic> contact) async {
    return await _database.insert('contacts', contact);
  }

  Future<List<Map<String, dynamic>>> getAllContacts() async {
    return await _database.query('contacts', orderBy: 'name COLLATE NOCASE ASC');
  }

  Future<Map<String, dynamic>?> getContactById(int id) async {
    final res = await _database.query('contacts', where: 'id = ?', whereArgs: [id], limit: 1);
    if (res.isEmpty) return null;
    return res.first;
  }

  Future<int> updateContact(int id, Map<String, dynamic> contact) async {
    return await _database.update('contacts', contact, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteContact(int id) async {
    return await _database.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }
}
