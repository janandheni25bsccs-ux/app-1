import 'package:material_ui/material_ui.dart';

/// Shared constants for CalendarCraft.
class AppConstants {
  const AppConstants._();

  static const String appName = 'CalendarCraft';
  static const String packageId = 'com.example.calendarcraft';

  static const double compactSpacing = 8.0;
  static const double spacing = 16.0;
  static const double largeSpacing = 24.0;
  static const double maxContentWidth = 900.0;

  /// Storage keys (shared_preferences JSON payloads).
  static const String keyCalendars = 'calendarcraft_calendars';
  static const String keyEvents = 'calendarcraft_events';
  static const String keyPreferences = 'calendarcraft_preferences';
  static const String keyBookingLinks = 'calendarcraft_booking_links';
  static const String keyBookings = 'calendarcraft_bookings';
  static const String keySeeded = 'calendarcraft_seeded';
  static const String keyThemeMode = 'calendarcraft_theme_mode';

  static const List<String> navLabels = <String>[
    'Dashboard',
    'My Calendars',
    'Schedule Meeting',
    'Availability',
    'Focus Time',
    'Booking Links',
    'Settings',
  ];

  static const List<IconData> navIcons = <IconData>[
    Icons.dashboard_outlined,
    Icons.calendar_month_outlined,
    Icons.edit_calendar_outlined,
    Icons.schedule_outlined,
    Icons.auto_awesome_outlined,
    Icons.link_outlined,
    Icons.settings_outlined,
  ];

  /// Brand seed colors.
  static const Color seedLight = Color(0xFF00695C);
  static const Color seedDark = Color(0xFF80CBC4);
}
