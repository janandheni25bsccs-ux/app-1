import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../../models/calendar_source.dart';
import '../../models/event.dart';
import '../../services/seed_data_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/navigation/app_navigation_drawer.dart';
import '../event/event_editor_screen.dart';

/// Top-level overview: today's meetings, upcoming events, available hours
/// and protected focus time.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final DateTime now = DateTime.now();
    final Set<String> enabled = state.calendars
        .where((CalendarSource c) => c.enabled)
        .map((CalendarSource c) => c.id)
        .toSet();

    final List<Event> todayEvents = state.events
        .where((Event e) =>
            enabled.contains(e.calendarId) &&
            DateTimeUtils.sameDay(e.start, now))
        .toList()
      ..sort((Event a, Event b) => a.start.compareTo(b.start));

    final List<Event> meetingsToday =
        todayEvents.where((Event e) => !e.isFocusBlock).toList();
    final List<Event> focusBlocks =
        todayEvents.where((Event e) => e.isFocusBlock).toList();
    final int focusMinutes = focusBlocks.fold<int>(
      0,
      (int sum, Event e) => sum + e.durationMinutes,
    );
    final int focusGoal = state.preferences.focusBlockMinutesPerDay;

    final List<Event> upcoming = state.events
        .where((Event e) =>
            enabled.contains(e.calendarId) && e.start.isAfter(now))
        .toList()
      ..sort((Event a, Event b) => a.start.compareTo(b.start));
    final List<Event> upcomingPreview = upcoming.take(5).toList();

    final int availableMinutes = _availableMinutesToday(
      state,
      todayEvents,
      now,
    );

    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: <Widget>[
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
        onPressed: () => state.setTab(2),
        icon: const Icon(Icons.edit_calendar_outlined),
        label: const Text('Schedule meeting'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConstants.spacing,
          8,
          AppConstants.spacing,
          96,
        ),
        children: <Widget>[
          Text(
            'Hello, ${state.preferences.displayName}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '${DateTimeUtils.dateLabel(now)} · '
            '${state.preferences.workdayStartHour}:00–'
            '${state.preferences.workdayEndHour}:00 working day',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: <Widget>[
              _SummaryCard(
                icon: Icons.groups_outlined,
                label: "Today's meetings",
                value: '${meetingsToday.length}',
                detail: meetingsToday.length == 1 ? 'meeting' : 'meetings',
              ),
              _SummaryCard(
                icon: Icons.upcoming_outlined,
                label: 'Upcoming events',
                value: '${upcoming.length}',
                detail: 'after now',
              ),
              _SummaryCard(
                icon: Icons.free_breakfast_outlined,
                label: 'Available hours',
                value: DateTimeUtils.durationLabel(availableMinutes),
                detail: 'free today',
              ),
              _SummaryCard(
                icon: Icons.auto_awesome_outlined,
                label: 'Focus time',
                value: DateTimeUtils.durationLabel(focusMinutes),
                detail: 'of ${DateTimeUtils.durationLabel(focusGoal)} goal',
              ),
            ],
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(
            title: "Today's meetings",
            subtitle: meetingsToday.isEmpty
                ? 'No meetings on enabled calendars'
                : '${meetingsToday.length} scheduled for today',
            trailing: TextButton(
              onPressed: () => state.setTab(3),
              child: const Text('Availability'),
            ),
          ),
          const SizedBox(height: 8),
          if (meetingsToday.isEmpty)
            _EmptyMessage(
              text: 'You have no meetings today. '
                  'Use Schedule Meeting to add one.',
            )
          else
            for (final Event event in meetingsToday)
              _DashboardEventTile(
                event: event,
                calendar: state.calendarOrNull(event.calendarId),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => EventEditorScreen(eventId: event.id),
                  ),
                ),
              ),
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(
            title: 'Upcoming events',
            subtitle: upcoming.isEmpty
                ? 'Nothing scheduled after now'
                : 'Next ${upcomingPreview.length} of ${upcoming.length}',
          ),
          const SizedBox(height: 8),
          if (upcomingPreview.isEmpty)
            const _EmptyMessage(
              text: 'No upcoming events. Your calendar is clear.',
            )
          else
            for (final Event event in upcomingPreview)
              _DashboardEventTile(
                event: event,
                calendar: state.calendarOrNull(event.calendarId),
                showDate: true,
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => EventEditorScreen(eventId: event.id),
                  ),
                ),
              ),
          const SizedBox(height: AppConstants.largeSpacing),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              FilledButton.icon(
                onPressed: () => state.setTab(2),
                icon: const Icon(Icons.edit_calendar_outlined),
                label: const Text('Schedule Meeting'),
              ),
              OutlinedButton.icon(
                onPressed: () => state.setTab(3),
                icon: const Icon(Icons.schedule_outlined),
                label: const Text('Availability'),
              ),
              OutlinedButton.icon(
                onPressed: () => state.setTab(4),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('Focus Time'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Free minutes inside today's working window after subtracting buffered
  /// busy intervals from enabled calendars.
  static int _availableMinutesToday(
    AppState state,
    List<Event> todayEvents,
    DateTime now,
  ) {
    final DateTime dayStart = DateTimeUtils.atTime(
      now,
      state.preferences.workdayStartHour,
    );
    final DateTime dayEnd = DateTimeUtils.atTime(
      now,
      state.preferences.workdayEndHour,
    );
    final int total = dayEnd.difference(dayStart).inMinutes;
    if (total <= 0) return 0;

    final Duration buffer = Duration(minutes: state.preferences.bufferMinutes);
    final List<({DateTime start, DateTime end})> busy = todayEvents
        .map((Event e) => (
              start: e.start.subtract(buffer),
              end: e.end.add(buffer),
            ))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));

    int busyMinutes = 0;
    DateTime? cursorStart;
    DateTime? cursorEnd;
    for (final interval in busy) {
      final DateTime start = interval.start.isAfter(dayStart)
          ? interval.start
          : dayStart;
      final DateTime end =
          interval.end.isBefore(dayEnd) ? interval.end : dayEnd;
      if (!end.isAfter(start)) continue;
      if (cursorEnd == null || start.isAfter(cursorEnd)) {
        if (cursorStart != null && cursorEnd != null) {
          busyMinutes += cursorEnd.difference(cursorStart).inMinutes;
        }
        cursorStart = start;
        cursorEnd = end;
      } else if (end.isAfter(cursorEnd)) {
        cursorEnd = end;
      }
    }
    if (cursorStart != null && cursorEnd != null) {
      busyMinutes += cursorEnd.difference(cursorStart).inMinutes;
    }
    return math.max(0, total - busyMinutes);
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, size: 18, color: colors.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ),
              ],
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardEventTile extends StatelessWidget {
  const _DashboardEventTile({
    required this.event,
    required this.calendar,
    required this.onTap,
    this.showDate = false,
  });

  final Event event;
  final CalendarSource? calendar;
  final VoidCallback onTap;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final Color color = SeedDataService.colorFromHex(
      calendar?.colorHex ?? '0xFF1565C0',
    );
    final String when = showDate
        ? '${DateTimeUtils.dateLabel(event.start)} · '
            '${DateTimeUtils.timeLabel(event.start)}'
        : '${DateTimeUtils.timeLabel(event.start)} – '
            '${DateTimeUtils.timeLabel(event.end)}';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 4,
          height: 36,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        title: Text(
          event.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '$when · ${DateTimeUtils.durationLabel(event.durationMinutes)}'
          '${event.location.isEmpty ? '' : ' · ${event.location}'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}
