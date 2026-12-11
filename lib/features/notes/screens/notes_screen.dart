import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../models/note.dart';
import '../repositories/note_repository.dart';
import '../widgets/note_card.dart';
import '../widgets/note_empty_state.dart';
import '../widgets/note_selection_toolbar.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, this.repository});

  final NoteRepository? repository;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  late final NoteRepository _repository;

  List<Note> _notes = [];

  final Set<int> _selectedNoteIds = {};

  bool _isLoading = true;
  bool _isProcessingBulk = false;
  bool _isUpdatingPin = false;

  String? _errorMessage;

  bool get _isSelectionMode => _selectedNoteIds.isNotEmpty;

  List<Note> get _selectedNotes {
    return _notes.where((note) => _selectedNoteIds.contains(note.id)).toList();
  }

  bool get _canPinSelected {
    return _selectedNotes.any((note) => !note.isPinned);
  }

  bool get _canUnpinSelected {
    return _selectedNotes.any((note) => note.isPinned);
  }

  @override
  void initState() {
    super.initState();

    _repository = widget.repository ?? NoteRepository();

    _loadNotes();
  }

  // READ: Load all notes.
  Future<void> _loadNotes({bool showLoading = true}) async {
    if (showLoading && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final notes = await _repository.getAllNotes();

      if (!mounted) return;

      final availableIds = notes
          .map((note) => note.id)
          .whereType<int>()
          .toSet();

      setState(() {
        _notes = notes;

        _selectedNoteIds.removeWhere((id) => !availableIds.contains(id));

        _isLoading = false;
        _errorMessage = null;
      });
    } catch (error, stackTrace) {
      debugPrint('Failed to load notes: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = 'Catatan gagal dimuat.';
      });
    }
  }

  // NAVIGATION: Open create note screen.
  Future<void> _openCreateNote() async {
    final result = await Navigator.of(context)
        .pushNamed<bool>(AppRoutes.noteForm);

    if (!mounted) return;

    if (result == true) {
      await _loadNotes();
    }
  }

  // NAVIGATION: Open note detail screen.
  Future<void> _openNoteDetail(Note note) async {
    final noteId = note.id;

    if (noteId == null) return;

    await Navigator.of(context)
        .pushNamed<bool>(AppRoutes.noteDetail, arguments: noteId);

    if (!mounted) return;

    await _loadNotes();
  }

  // SELECTION: Enter or update selection mode.
  void _toggleNoteSelection(Note note) {
    final noteId = note.id;

    if (noteId == null || _isProcessingBulk) return;

    setState(() {
      if (_selectedNoteIds.contains(noteId)) {
        _selectedNoteIds.remove(noteId);
      } else {
        _selectedNoteIds.add(noteId);
      }
    });
  }

  // SELECTION: Handle normal tap and selection tap.
  void _handleNoteTap(Note note) {
    if (_isProcessingBulk) return;

    if (_isSelectionMode) {
      _toggleNoteSelection(note);
    } else {
      _openNoteDetail(note);
    }
  }

  // SELECTION: Exit selection mode.
  void _closeSelectionMode() {
    if (_isProcessingBulk) return;

    setState(() {
      _selectedNoteIds.clear();
    });
  }

  // PIN: Toggle pin status for a single note.
  Future<void> _togglePin(Note note) async {
    final noteId = note.id;

    if (noteId == null || _isUpdatingPin || _isSelectionMode) {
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

      if (updatedRows > 0) {
        await _loadNotes(showLoading: false);
      }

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

  // PIN: Update pin status for selected notes.
  Future<void> _updateSelectedPinStatus(bool isPinned) async {
    if (_selectedNoteIds.isEmpty || _isProcessingBulk) return;

    final selectedIds = Set<int>.from(_selectedNoteIds);

    setState(() {
      _isProcessingBulk = true;
    });

    try {
      final updatedRows = await _repository.updatePinStatusBulk(
        selectedIds,
        isPinned: isPinned,
      );

      if (!mounted) return;

      setState(() {
        _selectedNoteIds.clear();
      });

      await _loadNotes();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$updatedRows catatan berhasil '
            '${isPinned ? 'disematkan' : 'dilepas sematannya'}.',
          ),
        ),
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to update selected notes: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catatan gagal diperbarui.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingBulk = false;
        });
      }
    }
  }

  // DELETE: Delete selected notes with confirmation.
  Future<void> _deleteSelectedNotes() async {
    if (_selectedNoteIds.isEmpty || _isProcessingBulk) return;

    final selectedIds = Set<int>.from(_selectedNoteIds);
    final selectedCount = selectedIds.length;

    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Hapus $selectedCount catatan?',
      message: 'Seluruh catatan yang dipilih akan dihapus secara permanen.',
      confirmLabel: 'Hapus semua',
    );

    if (!confirmed || !mounted) return;

    setState(() {
      _isProcessingBulk = true;
    });

    try {
      final deletedRows = await _repository.deleteNotes(selectedIds);

      if (!mounted) return;

      setState(() {
        _selectedNoteIds.clear();
      });

      await _loadNotes();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$deletedRows catatan berhasil dihapus.')),
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to delete selected notes: $error');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Catatan gagal dihapus.')));
    } finally {
      if (mounted) {
        setState(() {
          _isProcessingBulk = false;
        });
      }
    }
  }

  // UI: Loading state.
  Widget _buildLoadingState() {
    return const Center(child: CircularProgressIndicator());
  }

  // UI: Error state.
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 44,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Terjadi kesalahan',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Gagal memuat catatan.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _loadNotes,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }

  // UI: Notes list.
  Widget _buildNotesList() {
    final pinnedNotes = _notes.where((note) => note.isPinned).toList();

    final regularNotes = _notes.where((note) => !note.isPinned).toList();

    return RefreshIndicator(
      onRefresh: () => _loadNotes(showLoading: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
        children: [
          Text('Catatanmu', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text(
            'Semua ide dan hal penting tersimpan di sini.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary),
          ),
          if (pinnedNotes.isNotEmpty) ...[
            const SizedBox(height: 32),
            const _SectionHeading(
              title: 'Disematkan',
              icon: Icons.push_pin_outlined,
            ),
            const SizedBox(height: 14),
            ...pinnedNotes.map((note) => _buildNoteCard(note)),
          ],
          if (regularNotes.isNotEmpty) ...[
            const SizedBox(height: 24),
            _SectionHeading(
              title: pinnedNotes.isNotEmpty ? 'Lainnya' : 'Semua catatan',
            ),
            const SizedBox(height: 14),
            ...regularNotes.map((note) => _buildNoteCard(note)),
          ],
        ],
      ),
    );
  }

  // UI: Build individual note card.
  Widget _buildNoteCard(Note note) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NoteCard(
        note: note,
        isSelectionMode: _isSelectionMode,
        isSelected: _selectedNoteIds.contains(note.id),
        onTap: () => _handleNoteTap(note),
        onLongPress: () => _toggleNoteSelection(note),
        onTogglePin: () => _togglePin(note),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasNotes = _notes.isNotEmpty;

    Widget body;

    if (_isLoading && !hasNotes) {
      body = _buildLoadingState();
    } else if (_errorMessage != null && !hasNotes) {
      body = _buildErrorState();
    } else if (!hasNotes) {
      body = NoteEmptyState(onCreateNote: _openCreateNote);
    } else {
      body = _buildNotesList();
    }

    return Scaffold(
      appBar: _isSelectionMode
          ? NoteSelectionToolbar(
              selectedCount: _selectedNoteIds.length,
              canPin: _canPinSelected,
              canUnpin: _canUnpinSelected,
              isProcessing: _isProcessingBulk,
              onClose: _closeSelectionMode,
              onPin: () => _updateSelectedPinStatus(true),
              onUnpin: () => _updateSelectedPinStatus(false),
              onDelete: _deleteSelectedNotes,
            )
          : AppBar(
              title: Text(
                'Knott',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
      body: body,
      floatingActionButton: hasNotes && !_isSelectionMode
          ? FloatingActionButton.extended(
              onPressed: _openCreateNote,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Catatan baru'),
            )
          : null,
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, this.icon});

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 17, color: AppColors.textSecondary),
          const SizedBox(width: 8),
        ],
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
