import 'package:material_ui/material_ui.dart';

import '../features/notes/repositories/note_repository.dart';
import '../features/notes/screens/note_form_screen.dart';
import '../features/notes/screens/notes_screen.dart';
import '../core/theme/app_theme.dart';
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
        AppRoutes.noteForm: (context) {
          return NoteFormScreen(repository: noteRepository);
        },
      },
    );
  }
}
