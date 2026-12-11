import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../features/notes/models/note.dart';
import '../features/notes/repositories/note_repository.dart';
import '../features/notes/screens/note_detail_screen.dart';
import '../features/notes/screens/note_form_screen.dart';
import '../features/notes/screens/notes_screen.dart';
import 'routes.dart';

class KnottApp extends StatelessWidget {
  const KnottApp({super.key, this.noteRepository});

  final NoteRepository? noteRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Knott',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.home,
      routes: {
        AppRoutes.home: (context) {
          return NotesScreen(repository: noteRepository);
        },
        AppRoutes.noteDetail: (context) {
          final arguments = ModalRoute.of(context)?.settings.arguments;

          if (arguments is! int) {
            return const Scaffold(
              body: Center(child: Text('ID catatan tidak valid.')),
            );
          }

          return NoteDetailScreen(
            noteId: arguments,
            repository: noteRepository,
          );
        },
        AppRoutes.noteForm: (context) {
          final arguments = ModalRoute.of(context)?.settings.arguments;

          return NoteFormScreen(
            repository: noteRepository,
            note: arguments is Note ? arguments : null,
          );
        },
      },
    );
  }
}
