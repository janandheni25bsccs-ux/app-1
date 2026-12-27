import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AppState state = AppState();
  await state.init();
  runApp(CalendarCraftApp(state: state));
}
