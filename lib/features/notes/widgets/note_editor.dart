
import 'package:material_ui/material_ui.dart';

class NoteEditor extends StatelessWidget {
  const NoteEditor({
    super.key,
    required this.titleController,
    required this.contentController,
  });

  final TextEditingController titleController;
  final TextEditingController contentController;

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bagian ini wajib diisi.';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: titleController,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Judul',
            hintText: 'Apa yang ingin kamu catat?',
            alignLabelWithHint: true,
          ),
          validator: _validateRequired,
        ),
        const SizedBox(height: 20),
        TextFormField(
          controller: contentController,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          minLines: 10,
          maxLines: null,
          textAlignVertical: TextAlignVertical.top,
          decoration: const InputDecoration(
            labelText: 'Isi catatan',
            hintText: 'Mulai tulis sesuatu...',
            alignLabelWithHint: true,
          ),
          validator: _validateRequired,
        ),
      ],
    );
  }
}

