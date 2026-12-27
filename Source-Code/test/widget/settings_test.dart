import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calendarcraft/models/calendar_source.dart';
import 'package:calendarcraft/screens/settings/settings_screen.dart';
import 'package:calendarcraft/services/storage_service.dart';
import 'package:calendarcraft/state/app_state.dart';

void main() {
  testWidgets('settings toggles calendars, switches theme and adds a calendar',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final AppState state = AppState(
      storage: StorageService(store: <String, String>{}),
    );
    await state.init();

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Calendars'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.textContaining('Work'), findsWidgets);

    final CalendarSource personal = state.calendars
        .firstWhere((CalendarSource c) => c.name == 'Personal');
    await tester.tap(find.byType(Switch).at(state.calendars.indexOf(personal)));
    await tester.pumpAndSettle();
    expect(
      state.calendars
          .firstWhere((CalendarSource c) => c.id == personal.id)
          .enabled,
      isFalse,
    );

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(state.themeMode, ThemeMode.light);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Side project');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add calendar'));
    await tester.pumpAndSettle();

    expect(
      state.calendars.any((CalendarSource c) => c.name == 'Side project'),
      isTrue,
    );
    expect(find.text('Side project'), findsOneWidget);
  });
}
