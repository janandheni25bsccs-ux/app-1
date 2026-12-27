import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calendarcraft/models/booking_link.dart';
import 'package:calendarcraft/models/event.dart';
import 'package:calendarcraft/screens/booking/booking_link_screen.dart';
import 'package:calendarcraft/screens/booking/booking_preview_screen.dart';
import 'package:calendarcraft/services/storage_service.dart';
import 'package:calendarcraft/state/app_state.dart';

Future<AppState> seededState() async {
  final AppState state = AppState(
    storage: StorageService(store: <String, String>{}),
  );
  await state.init();
  return state;
}

void main() {
  testWidgets('booking page lists free slots and books one without conflicts',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final AppState state = await seededState();
    final BookingLink link = state.bookingLinks.first;
    final int eventsBefore = state.events.length;

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(home: BookingPreviewScreen(slug: link.slug)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(link.title), findsOneWidget);
    expect(find.text('Available slots'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Jordan Guest');
    await tester.pumpAndSettle();

    final Finder timeChip = find.byWidgetPredicate(
      (Widget w) =>
          w is ChoiceChip &&
          w.label is Text &&
          RegExp(r'^\d{1,2}:\d{2} (AM|PM)$')
              .hasMatch((w.label as Text).data ?? ''),
    );
    expect(timeChip, findsWidgets);
    await tester.tap(timeChip.first);
    await tester.pumpAndSettle();

    final Finder confirm = find.textContaining('Confirm');
    await tester.scrollUntilVisible(
      confirm,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(confirm);
    await tester.pumpAndSettle();

    expect(state.bookingRequests, hasLength(1));
    expect(state.bookingRequests.first.requesterName, 'Jordan Guest');
    expect(state.events.length, eventsBefore + 1);
    expect(
      state.events.any((Event e) => e.title.contains('Jordan Guest')),
      isTrue,
    );
  });

  testWidgets('booking links screen creates a link and opens its page',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final AppState state = await seededState();
    final int before = state.bookingLinks.length;

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(home: BookingLinkScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('30-min intro chat'), findsOneWidget);
    await tester.tap(find.text('Create booking link'));
    await tester.pumpAndSettle();
    expect(find.text('New booking link'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'Coffee chat');
    await tester.enterText(find.byType(TextField).at(1), 'coffee-chat');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Create link'));
    await tester.pumpAndSettle();

    expect(state.bookingLinks.length, before + 1);
    expect(
      state.bookingLinks.any((BookingLink l) =>
          l.title == 'Coffee chat' && l.slug == 'coffee-chat'),
      isTrue,
    );
    expect(find.text('Coffee chat'), findsOneWidget);
  });

  test('bookFromLink rejects an overlapping slot', () async {
    final AppState state = await seededState();
    final BookingLink link = state.bookingLinks.first;
    final Event standup = state.events.firstWhere(
      (Event e) => e.title == 'Daily standup',
    );
    final bool booked = await state.bookFromLink(
      link: link,
      start: standup.start,
      requesterName: 'Late Guest',
    );
    expect(booked, isFalse);
    expect(state.bookingRequests, isEmpty);
  });
}
