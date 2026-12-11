import 'package:flutter_test/flutter_test.dart';
import 'package:knott/features/notes/models/note.dart';

void main() {
  group('Note Model', () {
    final createdAt = DateTime(2026, 12, 11, 10, 30);
    final updatedAt = DateTime(2026, 12, 11, 11, 45);

    final note = Note(
      id: 1,
      title: 'Catatan pertama',
      content: 'Isi catatan pertama.',
      createdAt: createdAt,
      updatedAt: updatedAt,
      isPinned: true,
    );

    test('creates a note object', () {
      expect(note.id, 1);
      expect(note.title, 'Catatan pertama');
      expect(note.content, 'Isi catatan pertama.');
      expect(note.isPinned, isTrue);
    });

    test('converts Note to Map', () {
      final map = note.toMap();

      expect(map['id'], 1);
      expect(map['title'], 'Catatan pertama');
      expect(map['content'], 'Isi catatan pertama.');
      expect(map['created_at'], createdAt.millisecondsSinceEpoch);
      expect(map['updated_at'], updatedAt.millisecondsSinceEpoch);
      expect(map['is_pinned'], 1);
    });

    test('converts Map to Note', () {
      final map = note.toMap();

      final result = Note.fromMap(map);

      expect(result.id, note.id);
      expect(result.title, note.title);
      expect(result.content, note.content);
      expect(result.createdAt, note.createdAt);
      expect(result.updatedAt, note.updatedAt);
      expect(result.isPinned, note.isPinned);
    });

    test('creates an unpinned note by default', () {
      final newNote = Note(
        title: 'New note',
        content: 'New content',
        createdAt: createdAt,
        updatedAt: createdAt,
      );

      expect(newNote.isPinned, isFalse);
    });

    test('creates a modified copy using copyWith', () {
      final updatedNote = note.copyWith(title: 'Judul baru', isPinned: false);

      expect(updatedNote.id, note.id);
      expect(updatedNote.title, 'Judul baru');
      expect(updatedNote.content, note.content);
      expect(updatedNote.isPinned, isFalse);
      expect(updatedNote.createdAt, note.createdAt);
    });

    test('does not modify the original object', () {
      note.copyWith(title: 'Judul baru');

      expect(note.title, 'Catatan pertama');
    });

    test('creates a new note without an ID in its map', () {
      final newNote = Note(
        title: 'New note',
        content: 'New content',
        createdAt: createdAt,
        updatedAt: createdAt,
      );

      expect(newNote.toMap().containsKey('id'), isFalse);
    });
  });
}
