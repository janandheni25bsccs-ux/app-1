import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calendarcraft/core/utils/date_time_utils.dart';
import 'package:calendarcraft/screens/find_slot/find_slot_screen.dart';
import 'package:calendarcraft/services/storage_service.dart';
import 'package:calendarcraft/state/app_state.dart';

void main() {
  testWidgets('find slot screen suggests free slots and books one without conflicts',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final AppState state = AppState(
      storage: StorageService(store: <String, String>{}),
    );
    await state.init();
    final int initialCount = state.events.length;

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(home: FindSlotScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Suggested free slots'), findsOneWidget);
    expect(find.textContaining('Best · Book'), findsOneWidget);
    expect(find.text('No free slots found'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Best · Book'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Best · Book'));
    await tester.pumpAndSettle();

    expect(state.events.length, initialCount + 1);
    expect(state.conflictsFor(
      start: state.events.last.start,
      end: state.events.last.end,
      excludeEventId: state.events.last.id,
    ), isEmpty);
    expect(DateTimeUtils.sameDay(state.events.last.start, state.selectedDay),
        isTrue);
  });
}
