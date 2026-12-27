import 'package:flutter_test/flutter_test.dart';

import 'package:calendarcraft/core/utils/date_time_utils.dart';
import 'package:calendarcraft/core/utils/slot_finder.dart';
import 'package:calendarcraft/models/calendar_source.dart';
import 'package:calendarcraft/models/event.dart';
import 'package:calendarcraft/services/storage_service.dart';
import 'package:calendarcraft/state/app_state.dart';

void main() {
  final DateTime day = DateTime(2026, 12, 26);

  Event makeEvent(String id, int startHour, int startMinute, int minutes) =>
      Event(
        id: id,
        calendarId: 'cal_work',
        title: 'Event $id',
        start: DateTimeUtils.atTime(day, startHour, startMinute),
        end: DateTimeUtils.atTime(day, startHour, startMinute)
            .add(Duration(minutes: minutes)),
        createdAt: day,
      );

  group('DateTimeUtils', () {
    test('overlap returns false for touching endpoints', () {
      final Event a = makeEvent('a', 9, 0, 30);
      final Event b = makeEvent('b', 9, 30, 30);
      expect(a.overlaps(b), isFalse);
    });

    test('overlap returns true for intersecting intervals', () {
      final Event a = makeEvent('a', 9, 0, 45);
      final Event b = makeEvent('b', 9, 30, 30);
      expect(a.overlaps(b), isTrue);
    });
  });

  group('Event / CalendarSource serialization', () {
    test('event JSON round-trip preserves fields', () {
      final Event event = makeEvent('e1', 10, 15, 60).copyWith(
        attendees: const <String>['Maya', 'Sam'],
        isFocusBlock: true,
        notes: 'Deep work',
      );
      final Event decoded = Event.fromJson(event.toJson());
      expect(decoded.id, event.id);
      expect(decoded.start, event.start);
      expect(decoded.end, event.end);
      expect(decoded.attendees, event.attendees);
      expect(decoded.isFocusBlock, isTrue);
    });

    test('calendar JSON round-trip preserves enabled flag', () {
      const CalendarSource cal = CalendarSource(
        id: 'cal_personal',
        name: 'Personal',
        colorHex: '0xFF00897B',
        enabled: false,
        type: 'personal',
      );
      final CalendarSource decoded =
          CalendarSource.fromJson(cal.toJson());
      expect(decoded.enabled, isFalse);
      expect(decoded.name, 'Personal');
    });
  });

  group('SlotFinder', () {
    test('finds free slots that never overlap busy events', () {
      final List<Event> busy = <Event>[
        makeEvent('standup', 9, 30, 30),
        makeEvent('review', 13, 0, 60),
      ];
      final List<FreeSlot> slots = const SlotFinder().findSlots(
        day: day,
        workdayStartHour: 9,
        workdayEndHour: 17,
        durationMinutes: 30,
        busy: busy,
        bufferMinutes: 10,
      );
      expect(slots, isNotEmpty);
      for (final FreeSlot slot in slots) {
        expect(
          SlotFinder.hasConflict(
            start: slot.start,
            end: slot.end,
            busy: busy,
            bufferMinutes: 10,
          ),
          isFalse,
        );
      }
    });

    test('ranks morning slots highest for Morning preference', () {
      final List<Event> busy = <Event>[
        makeEvent('standup', 9, 30, 30),
      ];
      final List<FreeSlot> slots = const SlotFinder().findSlots(
        day: day,
        workdayStartHour: 9,
        workdayEndHour: 17,
        durationMinutes: 30,
        busy: busy,
        bufferMinutes: 0,
        preference: 'Morning',
        limit: 3,
      );
      expect(slots, hasLength(3));
      for (final FreeSlot slot in slots) {
        expect(slot.start.hour, lessThan(12));
      }
      expect(slots.first.start.isBefore(slots.last.start), isTrue);
    });

    test('bufferMinutes excludes slots adjacent to busy events', () {
      final List<Event> busy = <Event>[makeEvent('meeting', 10, 0, 30)];
      final List<FreeSlot> slots = const SlotFinder().findSlots(
        day: day,
        workdayStartHour: 9,
        workdayEndHour: 17,
        durationMinutes: 30,
        busy: busy,
        bufferMinutes: 15,
      );
      expect(
        slots.any((FreeSlot s) =>
            s.start.isAfter(DateTimeUtils.atTime(day, 9, 30)) &&
            s.start.isBefore(DateTimeUtils.atTime(day, 10, 30))),
        isFalse,
      );
    });
  });

  group('Conflict prevention', () {
    test('saveEvent blocks overlapping event on another calendar', () async {
      final AppState state = AppState(
        storage: StorageService(store: <String, String>{}),
      );
      await state.init();
      final Event existing = state.events.first;
      final Event overlapping = Event(
        id: 'test_overlap',
        calendarId: 'cal_personal',
        title: 'Overlapping meeting',
        start: existing.start.add(const Duration(minutes: 5)),
        end: existing.end.add(const Duration(minutes: 5)),
        createdAt: day,
      );

      final List<Event> conflicts = await state.saveEvent(overlapping);
      expect(conflicts, isNotEmpty);
      expect(state.events.any((Event e) => e.id == 'test_overlap'), isFalse);
    });

    test('saveEvent accepts a non-overlapping slot', () async {
      final AppState state = AppState(
        storage: StorageService(store: <String, String>{}),
      );
      await state.init();
      final Event free = Event(
        id: 'test_free',
        calendarId: 'cal_personal',
        title: 'Free slot meeting',
        start: DateTimeUtils.atTime(day, 12, 0),
        end: DateTimeUtils.atTime(day, 12, 30),
        createdAt: day,
      );
      final List<Event> conflicts = await state.saveEvent(free);
      expect(conflicts, isEmpty);
      expect(state.events.any((Event e) => e.id == 'test_free'), isTrue);
    });
  });
}
