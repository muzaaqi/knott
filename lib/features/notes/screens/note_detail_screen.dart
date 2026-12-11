import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../models/note.dart';
import '../repositories/note_repository.dart';

class NoteDetailScreen extends StatefulWidget {
  const NoteDetailScreen({super.key, required this.noteId, this.repository});

  final int noteId;
  final NoteRepository? repository;

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late final NoteRepository _repository;

  Note? _note;

  bool _isLoading = true;
  bool _isDeleting = false;
  bool _isUpdatingPin = false;

  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _repository = widget.repository ?? NoteRepository();

    _loadNote();
  }

  Future<void> _loadNote() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final note = await _repository.getNoteById(widget.noteId);

      if (!mounted) return;

      setState(() {
        _note = note;
        _isLoading = false;

        if (note == null) {
          _errorMessage = 'Catatan tidak ditemukan atau sudah dihapus.';
        }
      });
    } catch (error, stackTrace) {
      debugPrint('Failed to load note detail: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat detail catatan.';
      });
    }
  }

  // NAVIGATION: Open edit form.
  Future<void> _editNote() async {
    final note = _note;

    if (note == null) return;

    final result = await Navigator.of(context)
        .pushNamed<bool>(AppRoutes.noteForm, arguments: note);

    if (!mounted) return;

    if (result == true) {
      await _loadNote();
    }
  }

  // PIN: Toggle pin status.
  Future<void> _togglePin() async {
    final note = _note;
    final noteId = note?.id;

    if (note == null || noteId == null || _isUpdatingPin || _isDeleting) {
      return;
    }

    final newPinStatus = !note.isPinned;

    setState(() {
      _isUpdatingPin = true;
    });

    try {
      final updatedRows = await _repository.updatePinStatus(
        noteId,
        isPinned: newPinStatus,
      );

      if (!mounted) return;

      if (updatedRows == 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catatan tidak ditemukan.')),
        );
        return;
      }

      await _loadNote();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newPinStatus
                ? 'Catatan berhasil disematkan.'
                : 'Sematan catatan dilepas.',
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to update note pin: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status pin gagal diperbarui.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUpdatingPin = false;
        });
      }
    }
  }

  // DELETE: Delete note with confirmation.
  Future<void> _deleteNote() async {
    final note = _note;

    if (note == null || note.id == null || _isDeleting || _isUpdatingPin) {
      return;
    }

    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Hapus catatan?',
      message: 'Catatan "${note.title}" akan dihapus secara permanen.',
      confirmLabel: 'Hapus',
    );

    if (!confirmed || !mounted) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      final deletedRows = await _repository.deleteNote(note.id!);

      if (!mounted) return;

      if (deletedRows > 0) {
        Navigator.of(context).pop(true);
        return;
      }

      setState(() {
        _isDeleting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Catatan tidak ditemukan atau sudah dihapus.'),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to delete note: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isDeleting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Catatan gagal dihapus. Silakan coba lagi.'),
        ),
      );
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('d MMMM yyyy, HH:mm', 'id_ID').format(date);
  }

  Widget _buildMetadata(String label, DateTime date) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 116,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            _formatDate(date),
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 44,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'Terjadi kesalahan.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteContent(Note note) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(note.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 24),
          _buildMetadata('Dibuat', note.createdAt),
          const SizedBox(height: 8),
          _buildMetadata('Terakhir diedit', note.updatedAt),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 24),
          SelectableText(
            note.content,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.8),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final note = _note;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail catatan'),
        actions: [
          if (note != null) ...[
            IconButton(
              tooltip: note.isPinned ? 'Lepas sematan' : 'Sematkan',
              onPressed: _isDeleting || _isUpdatingPin ? null : _togglePin,
              icon: Icon(
                note.isPinned
                    ? Icons.push_pin_rounded
                    : Icons.push_pin_outlined,
                color: note.isPinned
                    ? AppColors.pinned
                    : AppColors.textSecondary,
              ),
            ),
            IconButton(
              tooltip: 'Edit catatan',
              onPressed: _isDeleting || _isUpdatingPin ? null : _editNote,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Hapus catatan',
              onPressed: _isDeleting || _isUpdatingPin ? null : _deleteNote,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ],
      ),
      body: _isLoading
          ? _buildLoadingState()
          : note == null
          ? _buildErrorState()
          : _buildNoteContent(note),
    );
  }
}
