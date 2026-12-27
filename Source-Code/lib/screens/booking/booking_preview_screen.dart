import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/utils/slot_finder.dart';
import '../../models/booking_link.dart';
import '../../models/calendar_source.dart';
import '../../models/event.dart';
import '../../state/app_state.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/section_header.dart';

/// M6: Public booking page where guests pick a conflict-free slot.
class BookingPreviewScreen extends StatefulWidget {
  const BookingPreviewScreen({super.key, required this.slug});

  final String slug;

  @override
  State<BookingPreviewScreen> createState() => _BookingPreviewScreenState();
}

class _BookingPreviewScreenState extends State<BookingPreviewScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  int _dayOffset = 0;
  DateTime? _selectedStart;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  DateTime get _today {
    final DateTime now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  DateTime get _day => _today.add(Duration(days: _dayOffset));

  BookingLink? _linkFor(AppState state) {
    for (final BookingLink link in state.bookingLinks) {
      if (link.slug == widget.slug) return link;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    final BookingLink? link = _linkFor(state);

    if (link == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Book a meeting')),
        body: const AppEmptyState(
          icon: Icons.link_off_outlined,
          title: 'Booking link not found',
          message: 'This link may have been deleted or is typed incorrectly.',
        ),
      );
    }

    if (!link.isActive) {
      return Scaffold(
        appBar: AppBar(title: Text(link.title)),
        body: const AppEmptyState(
          icon: Icons.pause_circle_outline,
          title: 'This link is paused',
          message: 'The owner is not accepting new bookings right now.',
        ),
      );
    }

    final Set<String> enabledIds = state.calendars
        .where((CalendarSource c) => c.enabled)
        .map((CalendarSource c) => c.id)
        .toSet();
    final List<Event> busy = state.events
        .where(
          (Event e) =>
              DateTimeUtils.sameDay(e.start, _day) &&
              (enabledIds.isEmpty || enabledIds.contains(e.calendarId)),
        )
        .toList();

    final List<FreeSlot> slots = SlotFinder().findSlots(
      day: _day,
      workdayStartHour: link.availableWindowStartHour,
      workdayEndHour: link.availableWindowEndHour,
      durationMinutes: link.durationMinutes,
      busy: busy,
      bufferMinutes: state.preferences.bufferMinutes,
      preference: state.preferences.slotPreference,
      limit: 8,
    );
    final bool selectionStillValid = _selectedStart != null &&
        slots.any((FreeSlot s) => s.start == _selectedStart);

    return Scaffold(
      appBar: AppBar(title: Text(link.title)),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacing),
        children: <Widget>[
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Pick a time with ${state.preferences.displayName}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context)
                              .colorScheme
                              .onSecondaryContainer,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${DateTimeUtils.durationLabel(link.durationMinutes)} · '
                    '${link.availableWindowStartHour}:00–'
                    '${link.availableWindowEndHour}:00 · '
                    'Only conflict-free times are shown',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSecondaryContainer,
                        ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          const SectionHeader(title: 'Choose a day'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (int offset = 0; offset < 7; offset++)
                ChoiceChip(
                  label: Text(
                    offset == 0
                        ? 'Today'
                        : offset == 1
                            ? 'Tomorrow'
                            : DateTimeUtils.dateLabel(
                                _today.add(Duration(days: offset)),
                              ),
                  ),
                  selected: _dayOffset == offset,
                  onSelected: (_) => setState(() {
                    _dayOffset = offset;
                    _selectedStart = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(
            title: 'Available slots',
            subtitle: slots.isEmpty
                ? 'No open times on ${DateTimeUtils.dateLabel(_day)}'
                : '${slots.length} open time(s) on '
                    '${DateTimeUtils.dateLabel(_day)}',
          ),
          const SizedBox(height: 8),
          if (slots.isEmpty)
            const AppEmptyState(
              icon: Icons.event_busy_outlined,
              title: 'Nothing available',
              message: 'Try another day to find an open slot.',
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final FreeSlot slot in slots)
                  ChoiceChip(
                    label: Text(
                      DateTimeUtils.timeLabel(slot.start),
                    ),
                    selected: _selectedStart == slot.start,
                    onSelected: (_) =>
                        setState(() => _selectedStart = slot.start),
                  ),
              ],
            ),
          const SizedBox(height: AppConstants.largeSpacing),
          const SectionHeader(title: 'Your details'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Your name',
              hintText: 'Jordan Lee',
              prefixIcon: Icon(Icons.person_outline),
            ),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              labelText: 'Agenda (optional)',
              prefixIcon: Icon(Icons.notes_outlined),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: AppConstants.spacing),
          FilledButton.icon(
            onPressed: selectionStillValid && !_submitting
                ? () => _confirm(context, state, link)
                : null,
            icon: const Icon(Icons.event_available),
            label: Text(
              selectionStillValid
                  ? 'Confirm ${DateTimeUtils.timeLabel(_selectedStart!)} – '
                      '${DateTimeUtils.timeLabel(_selectedStart!.add(Duration(minutes: link.durationMinutes)))}'
                  : 'Select a slot to continue',
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _confirm(
    BuildContext context,
    AppState state,
    BookingLink link,
  ) async {
    final DateTime? start = _selectedStart;
    if (start == null) return;
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name to book.')),
      );
      return;
    }
    setState(() => _submitting = true);
    final bool booked = await state.bookFromLink(
      link: link,
      start: start,
      requesterName: name,
    );
    if (!mounted || !context.mounted) return;
    setState(() {
      _submitting = false;
      _selectedStart = null;
    });
    final String endLabel =
        DateTimeUtils.timeLabel(start.add(Duration(minutes: link.durationMinutes)));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          booked
              ? 'Booked for $name · ${DateTimeUtils.dateLabel(start)} '
                  '${DateTimeUtils.timeLabel(start)} – $endLabel'
              : 'Sorry, that slot was just taken — pick another time.',
        ),
      ),
    );
  }
}
