import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('flashstudy.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE decks (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT,
      description TEXT
    )
    ''');

    await db.execute('''
    CREATE TABLE flashcards (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      deckId INTEGER,
      question TEXT,
      answer TEXT
    )
    ''');
  }

  // ================= DECK CRUD =================

  Future<int> createDeck(String title, String description) async {
    final db = await instance.database;
    return await db.insert('decks', {
      'title': title,
      'description': description,
    });
  }

  Future<List<Map<String, dynamic>>> getDecks() async {
    final db = await instance.database;
    return await db.query('decks');
  }

  Future<int> updateDeck(int id, String title, String description) async {
    final db = await instance.database;
    return await db.update(
      'decks',
      {'title': title, 'description': description},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateCard(int id, String question, String answer) async {
    final db = await instance.database;
    return await db.update(
      'flashcards',
      {'question': question, 'answer': answer},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteDeck(int id) async {
    final db = await instance.database;
    return await db.delete('decks', where: 'id = ?', whereArgs: [id]);
  }
  // ================= FLASHCARD CRUD =================

  Future<int> createCard(int deckId, String question, String answer) async {
    final db = await instance.database;
    return await db.insert('flashcards', {
      'deckId': deckId,
      'question': question,
      'answer': answer,
    });
  }

  Future<List<Map<String, dynamic>>> getCards(int deckId) async {
    final db = await instance.database;
    return await db.query(
      'flashcards',
      where: 'deckId = ?',
      whereArgs: [deckId],
    );
  }

  Future<int> deleteCard(int id) async {
    final db = await instance.database;
    return await db.delete('flashcards', where: 'id = ?', whereArgs: [id]);
  }
}
