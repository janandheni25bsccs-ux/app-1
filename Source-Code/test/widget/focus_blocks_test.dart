import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:calendarcraft/core/utils/date_time_utils.dart';
import 'package:calendarcraft/screens/focus/focus_blocks_screen.dart';
import 'package:calendarcraft/screens/onboarding/onboarding_screen.dart';
import 'package:calendarcraft/services/storage_service.dart';
import 'package:calendarcraft/state/app_state.dart';

void main() {
  testWidgets('focus blocks screen auto-blocks time and shows protected minutes',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final AppState state = AppState(
      storage: StorageService(store: <String, String>{}),
    );
    await state.init();
    await state.removeAutoFocusBlocks(state.selectedDay);
    expect(
      state.events.any((e) =>
          e.isFocusBlock && DateTimeUtils.sameDay(e.start, state.selectedDay)),
      isFalse,
    );

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(home: FocusBlocksScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Focus blocks'), findsWidgets);
    expect(find.text('Auto-block focus time'), findsWidgets);
    await tester.tap(find.text('Auto-block focus time').first);
    await tester.pumpAndSettle();

    expect(
      state.events.any((e) =>
          e.isFocusBlock && DateTimeUtils.sameDay(e.start, state.selectedDay)),
      isTrue,
    );
    expect(find.textContaining('min protected'), findsOneWidget);
  });

  testWidgets('preferences screen saves working hours and focus goal',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final AppState state = AppState(
      storage: StorageService(store: <String, String>{}),
    );
    await state.init();

    await tester.pumpWidget(
      AppScope(
        state: state,
        child: const MaterialApp(home: OnboardingScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Automatic focus time'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('2 hr'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('2 hr'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Save preferences'),
      600,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save preferences'));
    await tester.pumpAndSettle();

    expect(state.preferences.focusBlockMinutesPerDay, 120);
    expect(state.preferences.onboardingComplete, isTrue);
  });
}
