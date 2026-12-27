import '../core/constants/app_constants.dart';
import '../core/utils/date_time_utils.dart';
import '../core/utils/slot_finder.dart';
import '../models/calendar_source.dart';
import '../models/event.dart';
import '../services/storage_service.dart';

/// CRUD and query layer for calendar sources and events.
class CalendarRepository {
  CalendarRepository(this._storage);

  final StorageService _storage;

  List<CalendarSource> _calendars = <CalendarSource>[];
  List<Event> _events = <Event>[];

  List<CalendarSource> get calendars => List.unmodifiable(_calendars);
  List<Event> get events => List.unmodifiable(_events);

  Set<String> get enabledCalendarIds => _calendars
      .where((CalendarSource c) => c.enabled)
      .map((CalendarSource c) => c.id)
      .toSet();

  Future<void> load() async {
    final List<Map<String, dynamic>> calJson =
        await _storage.readList(AppConstants.keyCalendars);
    final List<Map<String, dynamic>> evtJson =
        await _storage.readList(AppConstants.keyEvents);
    _calendars = calJson.map(CalendarSource.fromJson).toList();
    _events = evtJson.map(Event.fromJson).toList();
  }

  Future<void> save() async {
    await _storage.writeList(
      AppConstants.keyCalendars,
      _calendars.map((CalendarSource c) => c.toJson()).toList(),
    );
    await _storage.writeList(
      AppConstants.keyEvents,
      _events.map((Event e) => e.toJson()).toList(),
    );
  }

  Future<void> replaceAll({
    required List<CalendarSource> calendars,
    required List<Event> events,
  }) async {
    _calendars = List<CalendarSource>.from(calendars);
    _events = List<Event>.from(events);
    await save();
  }

  /// Events from enabled calendars, sorted by start time.
  List<Event> eventsForDay(DateTime day, {bool includeFocus = true}) {
    final Set<String> enabled = enabledCalendarIds;
    return _events
        .where((Event e) =>
            enabled.contains(e.calendarId) &&
            DateTimeUtils.sameDay(e.start, day) &&
            (includeFocus || !e.isFocusBlock))
        .toList()
      ..sort((Event a, Event b) => a.start.compareTo(b.start));
  }

  List<Event> conflictsFor({
    required DateTime start,
    required DateTime end,
    String? excludeEventId,
    int bufferMinutes = 0,
  }) {
    final Set<String> enabled = enabledCalendarIds;
    return _events
        .where((Event e) =>
            e.id != excludeEventId &&
            enabled.contains(e.calendarId) &&
            SlotFinder.hasConflict(
              start: start,
              end: end,
              busy: <Event>[e],
              bufferMinutes: bufferMinutes,
            ))
        .toList()
      ..sort((Event a, Event b) => a.start.compareTo(b.start));
  }

  Future<void> upsertEvent(Event event) async {
    final int index = _events.indexWhere((Event e) => e.id == event.id);
    if (index == -1) {
      _events.add(event);
    } else {
      _events[index] = event;
    }
    await save();
  }

  Future<void> deleteEvent(String id) async {
    _events.removeWhere((Event e) => e.id == id);
    await save();
  }

  Future<void> upsertCalendar(CalendarSource calendar) async {
    final int index =
        _calendars.indexWhere((CalendarSource c) => c.id == calendar.id);
    if (index == -1) {
      _calendars.add(calendar);
    } else {
      _calendars[index] = calendar;
    }
    await save();
  }

  Future<void> deleteCalendar(String id) async {
    _calendars.removeWhere((CalendarSource c) => c.id == id);
    _events.removeWhere((Event e) => e.calendarId == id);
    await save();
  }
}
