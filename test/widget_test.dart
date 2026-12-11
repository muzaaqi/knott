import 'package:flutter_test/flutter_test.dart';
import 'package:knott/app/app.dart';

import 'test_helpers/fake_note_repository.dart';

void main() {
  testWidgets('Knott application starts successfully', (tester) async {
    await tester.pumpWidget(KnottApp(noteRepository: FakeNoteRepository()));

    await tester.pumpAndSettle();

    expect(find.text('Knott'), findsOneWidget);
    expect(find.text('Belum ada catatan'), findsOneWidget);
  });
}
