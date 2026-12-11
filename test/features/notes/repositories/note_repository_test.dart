import 'package:flutter_test/flutter_test.dart';
import 'package:knott/features/notes/repositories/note_repository.dart';

import '../../../test_helpers/database_test_setup.dart';

void main() {
  late NoteRepository repository;

  setUpAll(initializeFfiDatabase);

  setUp(() async {
    await resetTestDatabase();
    repository = NoteRepository();
  });

  tearDown(closeTestDatabase);

  group('NoteRepository', () {
    group('Create', () {
      test('inserts a new note successfully', () async {
        final id = await repository.insertNote(
          title: 'Catatan pertama',
          content: 'Isi catatan pertama.',
        );

        expect(id, greaterThan(0));

        final note = await repository.getNoteById(id);

        expect(note, isNotNull);
        expect(note!.title, 'Catatan pertama');
        expect(note.content, 'Isi catatan pertama.');
        expect(note.isPinned, isFalse);
      });

      test('trims whitespace from title and content', () async {
        final id = await repository.insertNote(
          title: '  Judul  ',
          content: '  Isi catatan  ',
        );

        final note = await repository.getNoteById(id);

        expect(note!.title, 'Judul');
        expect(note.content, 'Isi catatan');
      });

      test('rejects empty title', () async {
        await expectLater(
          repository.insertNote(title: '   ', content: 'Isi catatan'),
          throwsArgumentError,
        );
      });

      test('rejects empty content', () async {
        await expectLater(
          repository.insertNote(title: 'Judul', content: '   '),
          throwsArgumentError,
        );
      });
    });

    group('Read', () {
      test('returns all notes', () async {
        await repository.insertNote(title: 'Catatan A', content: 'Isi A');

        await repository.insertNote(title: 'Catatan B', content: 'Isi B');

        final notes = await repository.getAllNotes();

        expect(notes.length, 2);
      });

      test('returns a note by ID', () async {
        final id = await repository.insertNote(
          title: 'Detail',
          content: 'Isi detail',
        );

        final note = await repository.getNoteById(id);

        expect(note, isNotNull);
        expect(note!.id, id);
      });

      test('returns null when note does not exist', () async {
        final note = await repository.getNoteById(999);

        expect(note, isNull);
      });

      test('places pinned notes before regular notes', () async {
        final regularId = await repository.insertNote(
          title: 'Regular',
          content: 'Regular content',
        );

        final pinnedId = await repository.insertNote(
          title: 'Pinned',
          content: 'Pinned content',
        );

        await repository.updatePinStatus(pinnedId, isPinned: true);

        final notes = await repository.getAllNotes();

        expect(notes.first.id, pinnedId);
        expect(notes.last.id, regularId);
      });
    });

    group('Update', () {
      test('updates title and content', () async {
        final id = await repository.insertNote(
          title: 'Judul lama',
          content: 'Isi lama',
        );

        final affectedRows = await repository.updateNote(
          id: id,
          title: 'Judul baru',
          content: 'Isi baru',
        );

        final note = await repository.getNoteById(id);

        expect(affectedRows, 1);
        expect(note!.title, 'Judul baru');
        expect(note.content, 'Isi baru');
      });

      test('preserves createdAt when note is updated', () async {
        final id = await repository.insertNote(title: 'Judul', content: 'Isi');

        final before = await repository.getNoteById(id);

        await Future<void>.delayed(const Duration(milliseconds: 10));

        await repository.updateNote(
          id: id,
          title: 'Judul baru',
          content: 'Isi baru',
        );

        final after = await repository.getNoteById(id);

        expect(after!.createdAt, before!.createdAt);
        expect(after.updatedAt.isAfter(before.updatedAt), isTrue);
      });

      test('returns zero when updating a missing note', () async {
        final result = await repository.updateNote(
          id: 999,
          title: 'Judul',
          content: 'Isi',
        );

        expect(result, 0);
      });
    });

    group('Delete', () {
      test('deletes a single note', () async {
        final id = await repository.insertNote(title: 'Hapus', content: 'Isi');

        final result = await repository.deleteNote(id);

        expect(result, 1);
        expect(await repository.getNoteById(id), isNull);
      });

      test('deletes multiple notes', () async {
        final firstId = await repository.insertNote(
          title: 'First',
          content: 'First content',
        );

        final secondId = await repository.insertNote(
          title: 'Second',
          content: 'Second content',
        );

        final thirdId = await repository.insertNote(
          title: 'Third',
          content: 'Third content',
        );

        final result = await repository.deleteNotes([firstId, secondId]);

        expect(result, 2);

        final notes = await repository.getAllNotes();

        expect(notes.length, 1);
        expect(notes.first.id, thirdId);
      });

      test('handles duplicate IDs in bulk delete', () async {
        final id = await repository.insertNote(
          title: 'Duplicate',
          content: 'Test',
        );

        final result = await repository.deleteNotes([id, id, id]);

        expect(result, 1);
      });

      test('returns zero when deleting an empty list', () async {
        final result = await repository.deleteNotes([]);

        expect(result, 0);
      });
    });

    group('Pin', () {
      test('pins a single note', () async {
        final id = await repository.insertNote(
          title: 'Pinned',
          content: 'Important',
        );

        final result = await repository.updatePinStatus(id, isPinned: true);

        final note = await repository.getNoteById(id);

        expect(result, 1);
        expect(note!.isPinned, isTrue);
      });

      test('unpins a single note', () async {
        final id = await repository.insertNote(
          title: 'Pinned',
          content: 'Important',
        );

        await repository.updatePinStatus(id, isPinned: true);

        await repository.updatePinStatus(id, isPinned: false);

        final note = await repository.getNoteById(id);

        expect(note!.isPinned, isFalse);
      });

      test('pins multiple notes', () async {
        final firstId = await repository.insertNote(
          title: 'First',
          content: 'First content',
        );

        final secondId = await repository.insertNote(
          title: 'Second',
          content: 'Second content',
        );

        final result = await repository.updatePinStatusBulk([
          firstId,
          secondId,
        ], isPinned: true);

        final first = await repository.getNoteById(firstId);
        final second = await repository.getNoteById(secondId);

        expect(result, 2);
        expect(first!.isPinned, isTrue);
        expect(second!.isPinned, isTrue);
      });

      test('unpins multiple notes', () async {
        final firstId = await repository.insertNote(
          title: 'First',
          content: 'First content',
        );

        final secondId = await repository.insertNote(
          title: 'Second',
          content: 'Second content',
        );

        await repository.updatePinStatusBulk([
          firstId,
          secondId,
        ], isPinned: true);

        await repository.updatePinStatusBulk([
          firstId,
          secondId,
        ], isPinned: false);

        final first = await repository.getNoteById(firstId);
        final second = await repository.getNoteById(secondId);

        expect(first!.isPinned, isFalse);
        expect(second!.isPinned, isFalse);
      });

      test('handles empty bulk pin operation', () async {
        final result = await repository.updatePinStatusBulk([], isPinned: true);

        expect(result, 0);
      });
    });
  });
}
