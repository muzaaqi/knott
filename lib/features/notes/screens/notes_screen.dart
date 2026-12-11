import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../models/note.dart';
import '../repositories/note_repository.dart';
import '../widgets/note_card.dart';
import '../widgets/note_empty_state.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, this.repository});

  final NoteRepository? repository;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  late final NoteRepository _repository;

  List<Note> _notes = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _repository = widget.repository ?? NoteRepository();

    _loadNotes();
  }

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

      setState(() {
        _notes = notes;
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

  Future<void> _openCreateNote() async {
    final result = await Navigator.of(context)
        .pushNamed<bool>(AppRoutes.noteForm);

    if (!mounted) return;

    if (result == true) {
      await _loadNotes();
    }
  }

  Future<void> _openNoteDetail(Note note) async {
    final noteId = note.id;

    if (noteId == null) return;

    await Navigator.of(context)
        .pushNamed<bool>(AppRoutes.noteDetail, arguments: noteId);

    if (!mounted) return;

    await _loadNotes();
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
            _SectionHeading(title: 'Disematkan', icon: Icons.push_pin_outlined),
            const SizedBox(height: 14),
            ...pinnedNotes.map(
              (note) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NoteCard(note: note, onTap: () => _openNoteDetail(note)),
              ),
            ),
          ],
          if (regularNotes.isNotEmpty) ...[
            const SizedBox(height: 24),
            _SectionHeading(
              title: pinnedNotes.isNotEmpty ? 'Lainnya' : 'Semua catatan',
            ),
            const SizedBox(height: 14),
            ...regularNotes.map(
              (note) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NoteCard(note: note, onTap: () => _openNoteDetail(note)),
              ),
            ),
          ],
        ],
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
      appBar: AppBar(
        title: Text('Knott', style: Theme.of(context).textTheme.titleLarge),
      ),
      body: body,
      floatingActionButton: hasNotes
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
