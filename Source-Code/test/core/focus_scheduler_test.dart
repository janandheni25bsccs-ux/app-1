import 'package:flutter_test/flutter_test.dart';

import 'package:calendarcraft/core/utils/date_time_utils.dart';
import 'package:calendarcraft/core/utils/focus_scheduler.dart';
import 'package:calendarcraft/models/event.dart';
import 'package:calendarcraft/services/storage_service.dart';
import 'package:calendarcraft/state/app_state.dart';

void main() {
  final DateTime day = DateTime(2026, 12, 26);

  Event makeEvent(String id, int startHour, int startMinute, int minutes,
          {bool isFocusBlock = false, String notes = ''}) =>
      Event(
        id: id,
        calendarId: 'cal_work',
        title: 'Event $id',
        start: DateTimeUtils.atTime(day, startHour, startMinute),
        end: DateTimeUtils.atTime(day, startHour, startMinute)
            .add(Duration(minutes: minutes)),
        isFocusBlock: isFocusBlock,
        notes: notes,
        createdAt: day,
      );

  group('FocusScheduler', () {
    test('places focus time in the preferred morning window avoiding busy events',
        () {
      final FocusPlan plan = const FocusScheduler().generate(
        day: day,
        workdayStartHour: 9,
        workdayEndHour: 17,
        targetMinutes: 90,
        preferredWindow: 'Morning',
        busy: <Event>[makeEvent('standup', 9, 30, 30)],
        bufferMinutes: 10,
      );
      expect(plan.totalMinutes, 90);
      expect(plan.blocks, isNotEmpty);
      for (final FocusInterval block in plan.blocks) {
        expect(block.start.hour, lessThan(12));
        expect(block.end.isAfter(DateTimeUtils.atTime(day, 12)), isFalse);
      }
    });

    test('respects Afternoon window', () {
      final FocusPlan plan = const FocusScheduler().generate(
        day: day,
        workdayStartHour: 9,
        workdayEndHour: 17,
        targetMinutes: 60,
        preferredWindow: 'Afternoon',
        busy: <Event>[makeEvent('review', 13, 0, 60)],
        bufferMinutes: 0,
      );
      expect(plan.totalMinutes, 60);
      for (final FocusInterval block in plan.blocks) {
        expect(block.start.isBefore(DateTimeUtils.atTime(day, 12)), isFalse);
      }
    });

    test('splits focus time across gaps when no single gap fits', () {
      final FocusPlan plan = const FocusScheduler().generate(
        day: day,
        workdayStartHour: 9,
        workdayEndHour: 11,
        targetMinutes: 90,
        preferredWindow: 'Morning',
        busy: <Event>[makeEvent('sync', 10, 0, 30)],
        bufferMinutes: 0,
      );
      expect(plan.totalMinutes, 90);
      expect(plan.blockCount, greaterThan(1));
    });

    test('returns an empty plan when the day is fully booked', () {
      final FocusPlan plan = const FocusScheduler().generate(
        day: day,
        workdayStartHour: 9,
        workdayEndHour: 11,
        targetMinutes: 60,
        preferredWindow: 'Morning',
        busy: <Event>[makeEvent('marathon', 9, 0, 120)],
        bufferMinutes: 0,
      );
      expect(plan.blocks, isEmpty);
      expect(plan.totalMinutes, 0);
    });
  });

  group('Focus block integration', () {
    test('autoBlockFocusTime is idempotent and focus blocks block meetings',
        () async {
      final AppState state = AppState(
        storage: StorageService(store: <String, String>{}),
      );
      await state.init();
      state.setDay(day);

      final int first = await state.autoBlockFocusTime(day);
      expect(first, greaterThan(0));
      final int firstCount = state.events.length;
      final int second = await state.autoBlockFocusTime(day);
      expect(second, first);
      expect(state.events.length, firstCount);

      final Event autoFocus = state.events
          .firstWhere((Event e) => e.isFocusBlock && e.start.day == day.day);
      final List<Event> overlap = await state.saveEvent(
        Event(
          id: 'meeting_overlap',
          calendarId: 'cal_work',
          title: 'Meeting overlapping focus',
          start: autoFocus.start,
          end: autoFocus.end,
          createdAt: day,
        ),
      );
      expect(overlap, isNotEmpty);

      final int removed = await state.removeAutoFocusBlocks(day);
      expect(removed, first);
      expect(state.events.any((Event e) => e.isFocusBlock && e.start.day == day.day),
          isFalse);
    });

    test('updating preferences changes the generated focus window', () async {
      final AppState state = AppState(
        storage: StorageService(store: <String, String>{}),
      );
      await state.init();
      state.setDay(day);
      await state.updatePreferences(
        state.preferences.copyWith(
          focusPreferredWindow: 'Afternoon',
          focusBlockMinutesPerDay: 60,
          bufferMinutes: 0,
        ),
      );
      await state.autoBlockFocusTime(day);
      final List<Event> blocks = state.events
          .where((Event e) => e.isFocusBlock && e.start.day == day.day)
          .toList();
      expect(blocks, isNotEmpty);
      for (final Event block in blocks) {
        expect(block.start.hour, greaterThanOrEqualTo(12));
      }
    });
  });
}
