import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../repositories/note_repository.dart';
import '../widgets/note_editor.dart';

class NoteFormScreen extends StatefulWidget {
  const NoteFormScreen({super.key, this.repository, this.note});

  final NoteRepository? repository;
  final Note? note;

  @override
  State<NoteFormScreen> createState() => _NoteFormScreenState();
}

class _NoteFormScreenState extends State<NoteFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _contentController;

  late final NoteRepository _repository;

  bool _isSaving = false;

  bool get _isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();

    _repository = widget.repository ?? NoteRepository();

    _titleController = TextEditingController(text: widget.note?.title ?? '');

    _contentController = TextEditingController(
      text: widget.note?.content ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _saveNote() async {
    if (_isSaving) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSaving = true;
    });

    try {
      if (_isEditing) {
        final noteId = widget.note!.id;

        if (noteId == null) {
          throw StateError('Note ID tidak tersedia.');
        }

        final updatedRows = await _repository.updateNote(
          id: noteId,
          title: _titleController.text,
          content: _contentController.text,
        );

        if (updatedRows == 0) {
          throw StateError('Catatan tidak ditemukan.');
        }
      } else {
        await _repository.insertNote(
          title: _titleController.text,
          content: _contentController.text,
        );
      }

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error, stackTrace) {
      debugPrint('Failed to save note: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Catatan gagal diperbarui. Silakan coba lagi.'
                : 'Catatan gagal disimpan. Silakan coba lagi.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit catatan' : 'Catatan baru',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NoteEditor(
                  titleController: _titleController,
                  contentController: _contentController,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _saveNote,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_rounded),
                    label: Text(
                      _isSaving
                          ? 'Menyimpan...'
                          : _isEditing
                          ? 'Simpan perubahan'
                          : 'Simpan catatan',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
