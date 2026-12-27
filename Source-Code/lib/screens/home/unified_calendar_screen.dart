import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../../models/calendar_source.dart';
import '../../models/event.dart';
import '../../state/app_state.dart';
import '../../widgets/calendar/agenda_timeline.dart';
import '../../widgets/calendar/calendar_filter_chips.dart';
import '../../widgets/common/conflict_banner.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/navigation/app_navigation_drawer.dart';
import '../event/event_editor_screen.dart';

/// M2: Merged agenda across all enabled calendars with conflict indicators.
class UnifiedCalendarScreen extends StatelessWidget {
  const UnifiedCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final List<Event> events = state.eventsForSelectedDay();
    final int enabledCount = state.calendars
        .where((CalendarSource calendar) => calendar.enabled)
        .length;
    final List<String> conflictTitles = _conflictTitles(events);

    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('My Calendars'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Today',
            icon: const Icon(Icons.today_outlined),
            onPressed: () => state.setDay(DateTime.now()),
          ),
          IconButton(
            tooltip: 'Toggle theme',
            icon: Icon(
              state.themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: state.toggleTheme,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (_) => const EventEditorScreen(),
          ),
        ),
        icon: const Icon(Icons.add),
        label: const Text('New event'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacing,
          8,
          AppConstants.spacing,
          96,
        ),
        children: <Widget>[
          _DaySelector(
            day: state.selectedDay,
            onDayChanged: state.setDay,
          ),
          const SizedBox(height: AppConstants.spacing),
          SectionHeader(
            title: DateTimeUtils.dateLabel(state.selectedDay),
            subtitle: '$enabledCount calendar${enabledCount == 1 ? '' : 's'} merged · '
                '${events.length} item${events.length == 1 ? '' : 's'} · '
                '${conflictTitles.isEmpty ? 'No double bookings' : '${conflictTitles.length} conflict(s)'}',
            trailing: Icon(
              conflictTitles.isEmpty
                  ? Icons.verified_outlined
                  : Icons.warning_amber_rounded,
              color: conflictTitles.isEmpty
                  ? colors.primary
                  : colors.error,
            ),
          ),
          const SizedBox(height: 12),
          if (conflictTitles.isNotEmpty) ...<Widget>[
            ConflictBanner(titles: conflictTitles),
            const SizedBox(height: 12),
          ],
          CalendarFilterChips(
            calendars: state.calendars,
            onToggle: (CalendarSource calendar, bool enabled) =>
                state.setCalendarEnabled(calendar.id, enabled),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(
            title: 'Unified agenda',
            subtitle: 'All enabled calendars in one conflict-free view',
            trailing: TextButton.icon(
              onPressed: () => state.setTab(3),
              icon: const Icon(Icons.auto_awesome_outlined, size: 18),
              label: const Text('Find a slot'),
            ),
          ),
          const SizedBox(height: 12),
          AgendaTimeline(
            events: events,
            calendarById: state.calendarOrNull,
            onEventTap: (Event event) => Navigator.of(context).push<void>(
              MaterialPageRoute<void>(
                builder: (_) => EventEditorScreen(eventId: event.id),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Detects overlapping pairs among enabled calendars for the day.
  static List<String> _conflictTitles(List<Event> events) {
    final List<String> titles = <String>[];
    for (int i = 0; i < events.length; i++) {
      for (int j = i + 1; j < events.length; j++) {
        if (events[i].overlaps(events[j])) {
          titles.add('${events[i].title} / ${events[j].title}');
        }
      }
    }
    return titles;
  }
}

class _DaySelector extends StatelessWidget {
  const _DaySelector({
    required this.day,
    required this.onDayChanged,
  });

  final DateTime day;
  final ValueChanged<DateTime> onDayChanged;

  @override
  Widget build(BuildContext context) {
    final bool isToday = DateTimeUtils.sameDay(day, DateTime.now());
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          children: <Widget>[
            IconButton(
              tooltip: 'Previous day',
              icon: const Icon(Icons.chevron_left),
              onPressed: () =>
                  onDayChanged(day.subtract(const Duration(days: 1))),
            ),
            Expanded(
              child: Column(
                children: <Widget>[
                  Text(
                    DateTimeUtils.dateLabel(day),
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    isToday ? 'Today' : '${day.year}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Next day',
              icon: const Icon(Icons.chevron_right),
              onPressed: () => onDayChanged(day.add(const Duration(days: 1))),
            ),
          ],
        ),
      ),
    );
  }
}
