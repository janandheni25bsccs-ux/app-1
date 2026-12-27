import 'dart:ui' show Color;

import '../core/utils/date_time_utils.dart';
import '../core/utils/id_utils.dart';
import '../models/booking_link.dart';
import '../models/calendar_source.dart';
import '../models/event.dart';

/// Provides realistic demo data on first launch so the unified view is useful.
class SeedDataService {
  const SeedDataService();

  List<CalendarSource> calendars() => const <CalendarSource>[
        CalendarSource(
          id: 'cal_work',
          name: 'Work',
          colorHex: '0xFF1565C0',
          enabled: true,
          type: 'work',
        ),
        CalendarSource(
          id: 'cal_personal',
          name: 'Personal',
          colorHex: '0xFF00897B',
          enabled: true,
          type: 'personal',
        ),
        CalendarSource(
          id: 'cal_team',
          name: 'Team',
          colorHex: '0xFF7B1FA2',
          enabled: true,
          type: 'team',
        ),
      ];

  List<Event> events({DateTime? day, int focusMinutes = 90}) {
    final DateTime today = day ?? DateTime.now();
    final DateTime created = DateTime.now();
    final int focus = focusMinutes.clamp(30, 180);

    return <Event>[
      Event(
        id: IdUtils.id('evt'),
        calendarId: 'cal_work',
        title: 'Daily standup',
        start: DateTimeUtils.atTime(today, 9, 30),
        end: DateTimeUtils.atTime(today, 10, 0),
        location: 'Meet Room A',
        attendees: const <String>['Maya', 'Jordan'],
        createdAt: created,
      ),
      Event(
        id: IdUtils.id('evt'),
        calendarId: 'cal_team',
        title: 'Design review',
        start: DateTimeUtils.atTime(today, 13, 0),
        end: DateTimeUtils.atTime(today, 14, 0),
        location: 'Google Meet',
        attendees: const <String>['Priya', 'Sam'],
        createdAt: created,
      ),
      Event(
        id: IdUtils.id('evt'),
        calendarId: 'cal_personal',
        title: 'Dentist appointment',
        start: DateTimeUtils.atTime(today, 16, 0),
        end: DateTimeUtils.atTime(today, 16, 45),
        createdAt: created,
      ),
      Event(
        id: IdUtils.id('focus'),
        calendarId: 'cal_work',
        title: 'Focus time · Deep work',
        start: DateTimeUtils.atTime(today, 10, 15),
        end: DateTimeUtils.atTime(today, 10, 15).add(
          Duration(minutes: focus),
        ),
        notes: 'Automatically blocked for uninterrupted work.',
        isFocusBlock: true,
        createdAt: created,
      ),
    ];
  }

  List<BookingLink> bookingLinks({DateTime? now}) => <BookingLink>[
        BookingLink(
          id: IdUtils.id('link'),
          slug: 'alex-30min',
          title: '30-min intro chat',
          durationMinutes: 30,
          availableWindowStartHour: 9,
          availableWindowEndHour: 17,
          isActive: true,
          createdAt: now ?? DateTime.now(),
        ),
      ];

  /// Parses a "#RRGGBBAA" style hex string produced by [Color.value].
  static Color colorFromHex(String hex) {
    final String clean = hex.replaceAll('0x', '').replaceAll('#', '');
    final int value = int.tryParse(clean, radix: 16) ?? 0xFF1565C0;
    return Color(value);
  }
}
