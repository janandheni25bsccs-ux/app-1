import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calendarcraft/app.dart';
import 'package:calendarcraft/services/storage_service.dart';
import 'package:calendarcraft/state/app_state.dart';

void main() {
  testWidgets('CalendarCraft shell shows dashboard and seven destinations',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final AppState state = AppState(
      storage: StorageService(store: <String, String>{}),
    );
    await state.init();
    await tester.pumpWidget(CalendarCraftApp(state: state));
    await tester.pumpAndSettle();

    // Dashboard summary cards.
    expect(find.text("Today's meetings"), findsWidgets);
    expect(find.text('Upcoming events'), findsWidgets);
    expect(find.text('Available hours'), findsOneWidget);
    expect(find.text('Focus time'), findsWidgets);

    // Open the drawer and verify all seven destinations.
    await tester.tap(find.byTooltip('Open navigation menu').first);
    await tester.pumpAndSettle();
    expect(find.byType(NavigationDrawerDestination), findsNWidgets(7));
    for (final String label in <String>[
      'Dashboard',
      'My Calendars',
      'Schedule Meeting',
      'Availability',
      'Focus Time',
      'Booking Links',
      'Settings',
    ]) {
      expect(find.text(label), findsWidgets, reason: 'missing $label');
    }

    await tester.tap(find.text('Availability').last);
    await tester.pumpAndSettle();
    expect(state.selectedTab, 3);
    expect(find.text('Suggested free slots'), findsOneWidget);
  });
}
