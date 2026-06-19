import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io' as io;
import 'package:path/path.dart';
import 'package:sqlite_practice/model/notes.dart';

class DatabaseHandler {
  static Database? _db;
  Future<Database?> get db async {
    if (_db != null) {
      return _db;
    }
    _db = await initDatabase();
    return _db;
  }

  initDatabase() async {
    io.Directory documentDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentDirectory.path, 'notes.db');
    var db = openDatabase(path, version: 1, onCreate: _onCreate);
    return db;
  }

  _onCreate(Database db, int version) async {
    db.execute(
      "CREATE TABLE notes(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, age INTEGER NOT NULL,description TEXT NOT NULL , email TEXT NOT NULL)",
    );
  }

  Future<NotesModel> insert(NotesModel notesmodel) async {
    var dbClient = await _db;
    dbClient!.insert('notes', notesmodel.toMap());
    return notesmodel;
  }

  Future<List<NotesModel>> getNotesList() async {
    var dbClient = await _db;
    final List<Map<String, Object?>> queryResult = await dbClient!.query(
      'notes',
    );
    return queryResult.map((e) => NotesModel.fromMap(e)).toList();
  }

  Future<int> deleteNote(int id) async {
    var dbClient = await _db;
    return dbClient!.delete('notes', where: 'id =?', whereArgs: [id]);
  }

  Future<int> updateNote(NotesModel notes) async {
    var dbClient = await _db;
    return await dbClient!.update(
      'notes',
      notes.toMap(),
      where: 'id =?',
      whereArgs: [notes.id],
    );
  }
}
