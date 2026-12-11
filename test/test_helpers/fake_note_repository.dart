import 'package:knott/features/notes/models/note.dart';
import 'package:knott/features/notes/repositories/note_repository.dart';

class FakeNoteRepository extends NoteRepository {
  FakeNoteRepository({List<Note> initialNotes = const []})
    : _notes = List<Note>.of(initialNotes) {
    for (final note in _notes) {
      final id = note.id;

      if (id != null && id >= _nextId) {
        _nextId = id + 1;
      }
    }
  }

  final List<Note> _notes;

  int _nextId = 1;

  @override
  Future<List<Note>> getAllNotes() async {
    final result = List<Note>.of(_notes);

    result.sort((a, b) {
      // Pinned notes appear first.
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }

      // Sort by latest update.
      final dateComparison = b.updatedAt.compareTo(a.updatedAt);

      if (dateComparison != 0) {
        return dateComparison;
      }

      // Use ID as a secondary sorting key.
      return (b.id ?? 0).compareTo(a.id ?? 0);
    });

    return result;
  }

  @override
  Future<Note?> getNoteById(int id) async {
    for (final note in _notes) {
      if (note.id == id) return note;
    }

    return null;
  }

  @override
  Future<int> insertNote({
    required String title,
    required String content,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedContent = content.trim();

    if (trimmedTitle.isEmpty || trimmedContent.isEmpty) {
      throw ArgumentError('Judul dan isi tidak boleh kosong.');
    }

    final now = DateTime.now();
    final id = _nextId++;

    _notes.add(
      Note(
        id: id,
        title: trimmedTitle,
        content: trimmedContent,
        createdAt: now,
        updatedAt: now,
      ),
    );

    return id;
  }

  @override
  Future<int> updateNote({
    required int id,
    required String title,
    required String content,
  }) async {
    final index = _notes.indexWhere((note) => note.id == id);

    if (index == -1) return 0;

    final oldNote = _notes[index];

    _notes[index] = oldNote.copyWith(
      title: title.trim(),
      content: content.trim(),
      updatedAt: DateTime.now(),
    );

    return 1;
  }

  @override
  Future<int> deleteNote(int id) async {
    final before = _notes.length;

    _notes.removeWhere((note) => note.id == id);

    return before - _notes.length;
  }

  @override
  Future<int> deleteNotes(Iterable<int> ids) async {
    final selectedIds = ids.toSet();
    final before = _notes.length;

    _notes.removeWhere((note) => selectedIds.contains(note.id));

    return before - _notes.length;
  }

  @override
  Future<int> updatePinStatus(int id, {required bool isPinned}) async {
    final index = _notes.indexWhere((note) => note.id == id);

    if (index == -1) return 0;

    _notes[index] = _notes[index].copyWith(isPinned: isPinned);

    return 1;
  }

  @override
  Future<int> updatePinStatusBulk(
    Iterable<int> ids, {
    required bool isPinned,
  }) async {
    final selectedIds = ids.toSet();
    var updatedCount = 0;

    for (var i = 0; i < _notes.length; i++) {
      if (selectedIds.contains(_notes[i].id)) {
        _notes[i] = _notes[i].copyWith(isPinned: isPinned);

        updatedCount++;
      }
    }

    return updatedCount;
  }
}
