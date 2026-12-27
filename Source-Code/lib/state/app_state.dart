import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_time_utils.dart';
import '../core/utils/focus_scheduler.dart';
import '../core/utils/id_utils.dart';
import '../models/booking_link.dart';
import '../models/booking_request.dart';
import '../models/calendar_source.dart';
import '../models/event.dart';
import '../models/user_preferences.dart';
import '../repositories/booking_repository.dart';
import '../repositories/calendar_repository.dart';
import '../repositories/preferences_repository.dart';
import '../services/seed_data_service.dart';
import '../services/storage_service.dart';

/// App-wide state coordinating repositories, scheduling logic and UI.
class AppState extends ChangeNotifier {
  AppState({StorageService? storage}) : this._(storage ?? StorageService());

  AppState._(StorageService storage)
      : _storage = storage,
        _preferencesRepo = PreferencesRepository(storage),
        _calendarRepo = CalendarRepository(storage),
        _bookingRepo = BookingRepository(storage);

  final StorageService _storage;
  final PreferencesRepository _preferencesRepo;
  final CalendarRepository _calendarRepo;
  final BookingRepository _bookingRepo;
  final SeedDataService _seedData = const SeedDataService();

  ThemeMode _themeMode = ThemeMode.system;
  int _selectedTab = 0;
  DateTime _selectedDay = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
  bool _initialized = false;

  ThemeMode get themeMode => _themeMode;
  int get selectedTab => _selectedTab;
  DateTime get selectedDay => _selectedDay;
  bool get initialized => _initialized;

  UserPreferences get preferences => _preferencesRepo.preferences;
  List<CalendarSource> get calendars => _calendarRepo.calendars;
  List<Event> get events => _calendarRepo.events;
  List<BookingLink> get bookingLinks => _bookingRepo.links;
  List<BookingRequest> get bookingRequests => _bookingRepo.requests;

  Future<void> init() async {
    await _preferencesRepo.load();
    await _calendarRepo.load();
    await _bookingRepo.load();
    _themeMode = _preferencesRepo.themeMode;

    if (!await _preferencesRepo.isSeeded() && _calendarRepo.calendars.isEmpty) {
      await _seedDemoData();
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> _seedDemoData() async {
    await _calendarRepo.replaceAll(
      calendars: _seedData.calendars(),
      events: _seedData.events(
        day: _selectedDay,
        focusMinutes: _preferencesRepo.preferences.focusBlockMinutesPerDay,
      ),
    );
    await _bookingRepo.replaceAll(links: _seedData.bookingLinks());
    await _preferencesRepo.markSeeded();
  }

  void setTab(int index) {
    if (index < 0 ||
        index >= AppConstants.navLabels.length ||
        _selectedTab == index) {
      return;
    }
    _selectedTab = index;
    notifyListeners();
  }

  void setDay(DateTime day) {
    final DateTime normalized = DateTime(day.year, day.month, day.day);
    if (DateTimeUtils.sameDay(_selectedDay, normalized)) return;
    _selectedDay = normalized;
    notifyListeners();
  }

  Future<void> updatePreferences(UserPreferences next) async {
    await _preferencesRepo.save(next);
    _themeMode = next.themeMode;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    final ThemeMode next = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await updatePreferences(preferences.copyWith(themeMode: next));
  }

  List<Event> eventsForSelectedDay({bool includeFocus = true}) =>
      _calendarRepo.eventsForDay(_selectedDay, includeFocus: includeFocus);

  List<Event> conflictsFor({
    required DateTime start,
    required DateTime end,
    String? excludeEventId,
    int? bufferMinutes,
  }) =>
      _calendarRepo.conflictsFor(
        start: start,
        end: end,
        excludeEventId: excludeEventId,
        bufferMinutes: bufferMinutes ?? preferences.bufferMinutes,
      );

  /// Returns conflicting events (empty when saved). Caller decides whether to
  /// block on conflicts.
  Future<List<Event>> saveEvent(
    Event event, {
    bool allowConflicts = false,
  }) async {
    final List<Event> conflicts = conflictsFor(
      start: event.start,
      end: event.end,
      excludeEventId: event.id,
      bufferMinutes: allowConflicts ? 0 : preferences.bufferMinutes,
    );
    if (conflicts.isNotEmpty && !allowConflicts) {
      return conflicts;
    }
    await _calendarRepo.upsertEvent(event);
    notifyListeners();
    return const <Event>[];
  }

  Future<void> deleteEvent(String id) async {
    await _calendarRepo.deleteEvent(id);
    notifyListeners();
  }

  Future<void> setCalendarEnabled(String id, bool enabled) async {
    final CalendarSource? calendar = _calendarRepo.calendars
        .cast<CalendarSource?>()
        .firstWhere((CalendarSource? c) => c?.id == id, orElse: () => null);
    if (calendar == null) return;
    await _calendarRepo.upsertCalendar(calendar.copyWith(enabled: enabled));
    notifyListeners();
  }

  Future<void> addCalendar({
    required String name,
    required String colorHex,
    required String type,
  }) async {
    await _calendarRepo.upsertCalendar(
      CalendarSource(
        id: IdUtils.id('cal'),
        name: name.trim().isEmpty ? 'New calendar' : name.trim(),
        colorHex: colorHex,
        enabled: true,
        type: type,
      ),
    );
    notifyListeners();
  }

  Future<void> deleteCalendar(String id) async {
    await _calendarRepo.deleteCalendar(id);
    notifyListeners();
  }

  static const String autoFocusMarker = 'Automatically blocked';

  bool _isAutoFocus(Event event) =>
      event.isFocusBlock && event.notes.contains(autoFocusMarker);

  /// Removes auto-generated focus blocks on [day] while keeping manually
  /// created focus blocks and all other events intact.
  Future<int> removeAutoFocusBlocks(DateTime day) async {
    final List<Event> autoBlocks = _calendarRepo
        .eventsForDay(day)
        .where(_isAutoFocus)
        .toList();
    for (final Event event in autoBlocks) {
      await _calendarRepo.deleteEvent(event.id);
    }
    if (autoBlocks.isNotEmpty) notifyListeners();
    return autoBlocks.length;
  }

  /// Regenerates focus blocks on [day] from the current preferences using
  /// [FocusScheduler]. Returns the number of blocks created.
  Future<int> autoBlockFocusTime(DateTime day) async {
    final UserPreferences prefs = preferences;
    await removeAutoFocusBlocks(day);
    final List<Event> busy = _calendarRepo.eventsForDay(day);
    final FocusPlan plan = const FocusScheduler().generate(
      day: day,
      workdayStartHour: prefs.workdayStartHour,
      workdayEndHour: prefs.workdayEndHour,
      targetMinutes: prefs.focusBlockMinutesPerDay,
      preferredWindow: prefs.focusPreferredWindow,
      busy: busy,
      bufferMinutes: prefs.bufferMinutes,
    );
    if (plan.blocks.isEmpty) {
      notifyListeners();
      return 0;
    }

    final String focusCalendarId = _calendarRepo.calendars.isNotEmpty
        ? _calendarRepo.calendars
            .firstWhere(
              (CalendarSource c) => c.enabled,
              orElse: () => _calendarRepo.calendars.first,
            )
            .id
        : 'cal_work';
    for (final FocusInterval block in plan.blocks) {
      await _calendarRepo.upsertEvent(
        Event(
          id: IdUtils.id('focus'),
          calendarId: focusCalendarId,
          title: 'Focus time · Deep work',
          start: block.start,
          end: block.end,
          notes: '$autoFocusMarker based on your preferences.',
          isFocusBlock: true,
          createdAt: DateTime.now(),
        ),
      );
    }
    notifyListeners();
    return plan.blocks.length;
  }

  Future<void> upsertBookingLink(BookingLink link) async {
    await _bookingRepo.upsertLink(link);
    notifyListeners();
  }

  Future<void> deleteBookingLink(String id) async {
    await _bookingRepo.deleteLink(id);
    notifyListeners();
  }

  /// Books a slot from a booking link; enforces no double bookings.
  Future<bool> bookFromLink({
    required BookingLink link,
    required DateTime start,
    required String requesterName,
  }) async {
    final DateTime end = start.add(Duration(minutes: link.durationMinutes));
    final List<Event> conflicts = _calendarRepo.conflictsFor(
      start: start,
      end: end,
      bufferMinutes: preferences.bufferMinutes,
    );
    if (conflicts.isNotEmpty) return false;

    final String calendarId = _calendarRepo.calendars.isNotEmpty
        ? _calendarRepo.calendars
            .firstWhere(
              (CalendarSource c) => c.enabled,
              orElse: () => _calendarRepo.calendars.first,
            )
            .id
        : 'cal_work';
    await _calendarRepo.upsertEvent(
      Event(
        id: IdUtils.id('booking'),
        calendarId: calendarId,
        title: 'Booking · $requesterName',
        start: start,
        end: end,
        notes: 'Booked via ${link.displayUrl}',
        createdAt: DateTime.now(),
      ),
    );
    await _bookingRepo.addRequest(
      BookingRequest(
        id: IdUtils.id('req'),
        bookingLinkId: link.id,
        requesterName: requesterName.trim().isEmpty
            ? 'Guest'
            : requesterName.trim(),
        slotStart: start,
        slotEnd: end,
        status: 'confirmed',
      ),
    );
    notifyListeners();
    return true;
  }

  Future<void> resetDemoData() async {
    await _calendarRepo.replaceAll(
      calendars: _seedData.calendars(),
      events: _seedData.events(
        day: _selectedDay,
        focusMinutes: preferences.focusBlockMinutesPerDay,
      ),
    );
    await _bookingRepo.replaceAll(links: _seedData.bookingLinks());
    await _preferencesRepo.markSeeded();
    notifyListeners();
  }

  Future<CalendarSource?> calendarById(String id) async =>
      _calendarRepo.calendars
          .cast<CalendarSource?>()
          .firstWhere((CalendarSource? c) => c?.id == id, orElse: () => null);

  CalendarSource? calendarOrNull(String id) {
    for (final CalendarSource calendar in _calendarRepo.calendars) {
      if (calendar.id == id) return calendar;
    }
    return null;
  }

  Future<void> clearAllData() async {
    await _storage.remove(AppConstants.keyCalendars);
    await _storage.remove(AppConstants.keyEvents);
    await _storage.remove(AppConstants.keyBookingLinks);
    await _storage.remove(AppConstants.keyBookings);
    await _preferencesRepo.clearSeeded();
    await _calendarRepo
        .replaceAll(calendars: const <CalendarSource>[], events: const <Event>[]);
    await _bookingRepo.replaceAll(links: const <BookingLink>[]);
    notifyListeners();
  }
}

/// Inherited widget exposing [AppState] to the widget tree and rebuilding
/// dependents whenever state changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState stateOf(BuildContext context) {
    final AppScope? scope =
        context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this widget.');
    return scope!.notifier!;
  }

  /// Reads state without subscribing (safe to call from [State.initState]).
  static AppState stateWithoutListening(BuildContext context) {
    final AppScope? scope =
        context.findAncestorWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope found above this widget.');
    return scope!.notifier!;
  }
}
