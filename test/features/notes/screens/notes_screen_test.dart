import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:knott/app/app.dart';
import 'package:knott/features/notes/models/note.dart';

import '../../../test_helpers/fake_note_repository.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  Note createNote({
    required int id,
    required String title,
    bool isPinned = false,
  }) {
    final now = DateTime(2026, 12, 11, 10);

    return Note(
      id: id,
      title: title,
      content: 'Isi dari $title',
      createdAt: now,
      updatedAt: now,
      isPinned: isPinned,
    );
  }

  group('NotesScreen', () {
    testWidgets('displays empty state when there are no notes', (tester) async {
      await tester.pumpWidget(KnottApp(noteRepository: FakeNoteRepository()));

      await tester.pumpAndSettle();

      expect(find.text('Belum ada catatan'), findsOneWidget);
      expect(find.text('Buat catatan pertama'), findsOneWidget);
    });

    testWidgets('creates a new note successfully', (tester) async {
      final repository = FakeNoteRepository();

      await tester.pumpWidget(KnottApp(noteRepository: repository));

      await tester.pumpAndSettle();

      await tester.tap(find.text('Buat catatan pertama'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);

      await tester.enterText(fields.at(0), 'Catatan pengujian');

      await tester.enterText(fields.at(1), 'Isi catatan pengujian');

      await tester.tap(find.text('Simpan catatan'));
      await tester.pumpAndSettle();

      expect(find.text('Catatan pengujian'), findsOneWidget);
      expect(find.text('Belum ada catatan'), findsNothing);

      final notes = await repository.getAllNotes();

      expect(notes.length, 1);
      expect(notes.first.title, 'Catatan pengujian');
    });

    testWidgets('enters selection mode after long press', (tester) async {
      final repository = FakeNoteRepository(
        initialNotes: [
          createNote(id: 1, title: 'Catatan A'),
          createNote(id: 2, title: 'Catatan B'),
        ],
      );

      await tester.pumpWidget(KnottApp(noteRepository: repository));

      await tester.pumpAndSettle();

      await tester.longPress(find.text('Catatan A'));
      await tester.pumpAndSettle();

      expect(find.text('1 dipilih'), findsOneWidget);

      await tester.tap(find.text('Catatan B'));
      await tester.pumpAndSettle();

      expect(find.text('2 dipilih'), findsOneWidget);

      await tester.tap(find.byTooltip('Batalkan pilihan'));
      await tester.pumpAndSettle();

      expect(find.text('2 dipilih'), findsNothing);
    });

    testWidgets('pins multiple selected notes', (tester) async {
      final repository = FakeNoteRepository(
        initialNotes: [
          createNote(id: 1, title: 'Catatan A'),
          createNote(id: 2, title: 'Catatan B'),
        ],
      );

      await tester.pumpWidget(KnottApp(noteRepository: repository));

      await tester.pumpAndSettle();

      await tester.longPress(find.text('Catatan A'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Catatan B'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Sematkan'));
      await tester.pumpAndSettle();

      final notes = await repository.getAllNotes();

      expect(notes.length, 2);
      expect(notes.every((note) => note.isPinned), isTrue);

      expect(find.text('Disematkan'), findsOneWidget);
      expect(find.text('2 dipilih'), findsNothing);
    });

    testWidgets('deletes multiple selected notes', (tester) async {
      final repository = FakeNoteRepository(
        initialNotes: [
          createNote(id: 1, title: 'Catatan A'),
          createNote(id: 2, title: 'Catatan B'),
        ],
      );

      await tester.pumpWidget(KnottApp(noteRepository: repository));

      await tester.pumpAndSettle();

      await tester.longPress(find.text('Catatan A'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Catatan B'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Hapus catatan'));
      await tester.pumpAndSettle();

      expect(find.text('Hapus 2 catatan?'), findsOneWidget);

      await tester.tap(find.text('Hapus semua'));
      await tester.pumpAndSettle();

      final notes = await repository.getAllNotes();

      expect(notes, isEmpty);
      expect(find.text('Belum ada catatan'), findsOneWidget);
    });

    testWidgets('validates empty note form', (tester) async {
      await tester.pumpWidget(KnottApp(noteRepository: FakeNoteRepository()));

      await tester.pumpAndSettle();

      await tester.tap(find.text('Buat catatan pertama'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Simpan catatan'));
      await tester.pumpAndSettle();

      expect(find.text('Bagian ini wajib diisi.'), findsNWidgets(2));
    });

    testWidgets('opens detail and edits an existing note', (tester) async {
      final repository = FakeNoteRepository(
        initialNotes: [createNote(id: 1, title: 'Catatan awal')],
      );

      await tester.pumpWidget(KnottApp(noteRepository: repository));

      await tester.pumpAndSettle();

      await tester.tap(find.text('Catatan awal'));
      await tester.pumpAndSettle();

      expect(find.text('Detail catatan'), findsOneWidget);

      await tester.tap(find.byTooltip('Edit catatan'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);

      await tester.enterText(fields.at(0), 'Catatan diperbarui');

      await tester.enterText(fields.at(1), 'Isi yang telah diperbarui');

      await tester.tap(find.text('Simpan perubahan'));
      await tester.pumpAndSettle();

      expect(find.text('Catatan diperbarui'), findsOneWidget);

      final updated = await repository.getNoteById(1);

      expect(updated!.title, 'Catatan diperbarui');
      expect(updated.content, 'Isi yang telah diperbarui');
    });

    testWidgets('deletes a single note after confirmation', (tester) async {
      final repository = FakeNoteRepository(
        initialNotes: [createNote(id: 1, title: 'Catatan yang dihapus')],
      );

      await tester.pumpWidget(KnottApp(noteRepository: repository));

      await tester.pumpAndSettle();

      await tester.tap(find.text('Catatan yang dihapus'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Hapus catatan'));
      await tester.pumpAndSettle();

      expect(find.text('Hapus catatan?'), findsOneWidget);

      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      expect(await repository.getNoteById(1), isNotNull);

      await tester.tap(find.byTooltip('Hapus catatan'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(await repository.getNoteById(1), isNull);

      expect(find.text('Belum ada catatan'), findsOneWidget);
    });

    testWidgets('pins a note from its detail screen', (tester) async {
      final repository = FakeNoteRepository(
        initialNotes: [createNote(id: 1, title: 'Catatan penting')],
      );

      await tester.pumpWidget(KnottApp(noteRepository: repository));

      await tester.pumpAndSettle();

      await tester.tap(find.text('Catatan penting'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Sematkan'));
      await tester.pumpAndSettle();

      final note = await repository.getNoteById(1);

      expect(note!.isPinned, isTrue);
    });
  });
}
