import '../../../core/database/database_helper.dart';
import '../models/note.dart';

class NoteRepository {
  NoteRepository({DatabaseHelper? databaseHelper})
    : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;

  static const String _tableName = DatabaseHelper.notesTable;

  // READ: Get all notes.
  Future<List<Note>> getAllNotes() async {
    final db = await _databaseHelper.database;

    final results = await db.query(
      _tableName,
      orderBy: 'is_pinned DESC, updated_at DESC, id DESC',
    );

    return results.map(Note.fromMap).toList(growable: false);
  }

  // READ: Get a note by its ID.
  Future<Note?> getNoteById(int id) async {
    final db = await _databaseHelper.database;

    final results = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (results.isEmpty) {
      return null;
    }

    return Note.fromMap(results.first);
  }

  // CREATE: Insert a new note.
  Future<int> insertNote({
    required String title,
    required String content,
  }) async {
    final validatedTitle = _validateText(title, 'title');
    final validatedContent = _validateText(content, 'content');

    final db = await _databaseHelper.database;
    final now = DateTime.now();

    final note = Note(
      title: validatedTitle,
      content: validatedContent,
      createdAt: now,
      updatedAt: now,
    );

    return db.insert(_tableName, note.toMap());
  }

  // UPDATE: Update an existing note.
  Future<int> updateNote({
    required int id,
    required String title,
    required String content,
  }) async {
    final validatedTitle = _validateText(title, 'title');
    final validatedContent = _validateText(content, 'content');

    final db = await _databaseHelper.database;

    return db.update(
      _tableName,
      {
        'title': validatedTitle,
        'content': validatedContent,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE: Delete a single note.
  Future<int> deleteNote(int id) async {
    final db = await _databaseHelper.database;

    return db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  // DELETE: Delete multiple notes.
  Future<int> deleteNotes(Iterable<int> ids) async {
    final uniqueIds = ids.toSet().toList(growable: false);

    if (uniqueIds.isEmpty) {
      return 0;
    }

    final db = await _databaseHelper.database;

    final placeholders = List.filled(uniqueIds.length, '?').join(', ');

    return db.delete(
      _tableName,
      where: 'id IN ($placeholders)',
      whereArgs: uniqueIds,
    );
  }

  // PIN: Update the pin status of a single note.
  Future<int> updatePinStatus(int id, {required bool isPinned}) async {
    final db = await _databaseHelper.database;

    return db.update(
      _tableName,
      {'is_pinned': isPinned ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // PIN: Update the pin status of multiple notes.
  Future<int> updatePinStatusBulk(
    Iterable<int> ids, {
    required bool isPinned,
  }) async {
    final uniqueIds = ids.toSet().toList(growable: false);

    if (uniqueIds.isEmpty) {
      return 0;
    }

    final db = await _databaseHelper.database;

    final placeholders = List.filled(uniqueIds.length, '?').join(', ');

    return db.update(
      _tableName,
      {'is_pinned': isPinned ? 1 : 0},
      where: 'id IN ($placeholders)',
      whereArgs: uniqueIds,
    );
  }

  // VALIDATION: Ensure required text is not empty.
  String _validateText(String value, String fieldName) {
    final trimmedValue = value.trim();

    if (trimmedValue.isEmpty) {
      throw ArgumentError.value(value, fieldName, 'Tidak boleh kosong.');
    }

    return trimmedValue;
  }
}
