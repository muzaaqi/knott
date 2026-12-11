import 'package:flutter_test/flutter_test.dart';
import 'package:knott/app/app.dart';

void main() {
  testWidgets('Knott app displays foundation screen', (tester) async {
    await tester.pumpWidget(const KnottApp());

    expect(find.text('Knott'), findsOneWidget);
    expect(find.text('Catatanmu, tanpa ribet.'), findsOneWidget);
    expect(find.text('Fondasi aplikasi berhasil disiapkan.'), findsOneWidget);
  });
}
