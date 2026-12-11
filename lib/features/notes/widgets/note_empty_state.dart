
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class NoteEmptyState extends StatelessWidget {
  const NoteEmptyState({
    super.key,
    required this.onCreateNote,
  });

  final VoidCallback onCreateNote;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.note_alt_outlined,
              size: 52,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 20),
            Text(
              'Belum ada catatan',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Mulai tulis ide, pikiran, atau hal penting '
              'yang ingin kamu simpan.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreateNote,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Buat catatan pertama'),
            ),
          ],
        ),
      ),
    );
  }
}

