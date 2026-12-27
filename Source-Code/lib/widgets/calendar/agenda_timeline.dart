import 'package:material_ui/material_ui.dart';

import '../../models/calendar_source.dart';
import '../../models/event.dart';
import '../common/app_empty_state.dart';
import 'event_card.dart';

/// Vertical agenda list of events sorted by start time.
class AgendaTimeline extends StatelessWidget {
  const AgendaTimeline({
    super.key,
    required this.events,
    required this.calendarById,
    this.onEventTap,
  });

  final List<Event> events;
  final CalendarSource? Function(String id) calendarById;
  final void Function(Event event)? onEventTap;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const AppEmptyState(
        icon: Icons.event_available_outlined,
        title: 'Nothing scheduled',
        message: 'Your selected calendars are free for this day.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (final Event event in events) ...<Widget>[
          EventCard(
            event: event,
            calendar: calendarById(event.calendarId),
            onTap: onEventTap == null ? null : () => onEventTap!(event),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
