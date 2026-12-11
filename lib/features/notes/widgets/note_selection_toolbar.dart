import 'package:material_ui/material_ui.dart';

class NoteSelectionToolbar extends StatelessWidget
    implements PreferredSizeWidget {
  const NoteSelectionToolbar({
    super.key,
    required this.selectedCount,
    required this.canPin,
    required this.canUnpin,
    required this.onClose,
    required this.onPin,
    required this.onUnpin,
    required this.onDelete,
    this.isProcessing = false,
  });

  final int selectedCount;
  final bool canPin;
  final bool canUnpin;
  final bool isProcessing;

  final VoidCallback onClose;
  final VoidCallback onPin;
  final VoidCallback onUnpin;
  final VoidCallback onDelete;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: IconButton(
        tooltip: 'Batalkan pilihan',
        onPressed: isProcessing ? null : onClose,
        icon: const Icon(Icons.close_rounded),
      ),
      title: Text(
        '$selectedCount dipilih',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      actions: [
        if (canPin)
          IconButton(
            tooltip: 'Sematkan',
            onPressed: isProcessing ? null : onPin,
            icon: const Icon(Icons.push_pin_outlined),
          ),
        if (canUnpin)
          IconButton(
            tooltip: 'Lepas sematan',
            onPressed: isProcessing ? null : onUnpin,
            icon: const Icon(Icons.push_pin_rounded),
          ),
        IconButton(
          tooltip: 'Hapus catatan',
          onPressed: isProcessing ? null : onDelete,
          icon: Icon(
            Icons.delete_outline_rounded,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
      ],
    );
  }
}
