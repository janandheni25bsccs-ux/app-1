import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calendarcraft/core/utils/id_utils.dart';
import 'package:calendarcraft/models/event.dart';
import 'package:calendarcraft/screens/event/event_editor_screen.dart';
import 'package:calendarcraft/services/storage_service.dart';
import 'package:calendarcraft/state/app_state.dart';

void main() {
  testWidgets('event editor shows conflict banner and blocks save on overlap',
      (WidgetTester tester) async {
    final AppState state = AppState(
      storage: StorageService(store: <String, String>{}),
    );
    await state.init();

    // Compute the default start used by EventEditorScreen for a new event.
    final DateTime now = DateTime.now();
    final int hour = now.hour < state.preferences.workdayStartHour
        ? state.preferences.workdayStartHour
        : (now.hour >= state.preferences.workdayEndHour
            ? state.preferences.workdayStartHour
            : now.hour);
    final int minute = hour == now.hour ? ((now.minute ~/ 15) + 1) * 15 : 0;
    final DateTime defaultStart = hour == now.hour && minute >= 60
        ? DateTime(now.year, now.month, now.day, hour + 1)
        : DateTime(now.year, now.month, now.day, hour, minute % 60);

    await state.saveEvent(
      Event(
        id: IdUtils.id('busy'),
        calendarId: 'cal_team',
        title: 'Already booked meeting',
        start: defaultStart,
        end: defaultStart.add(const Duration(minutes: 30)),
        createdAt: now,
      ),
      allowConflicts: true,
    );

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(home: EventEditorScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Double booking prevented'), findsOneWidget);
    expect(find.textContaining('Already booked meeting'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Add event'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final int before = state.events.length;
    await tester.tap(find.text('Add event'));
    await tester.pumpAndSettle();
    expect(state.events.length, before);
  });
}
