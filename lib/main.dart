
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding, runApp;
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID');

  runApp(const KnottApp());
}
