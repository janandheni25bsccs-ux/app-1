import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/utils/id_utils.dart';
import '../../core/utils/slot_finder.dart';
import '../../models/calendar_source.dart';
import '../../models/event.dart';
import '../../screens/event/event_editor_screen.dart';
import '../../services/seed_data_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/navigation/app_navigation_drawer.dart';

/// M4: Smart free-slot finder over merged busy intervals with one-tap booking.
class FindSlotScreen extends StatefulWidget {
  const FindSlotScreen({super.key});

  @override
  State<FindSlotScreen> createState() => _FindSlotScreenState();
}

class _FindSlotScreenState extends State<FindSlotScreen> {
  static const List<int> _durationChoices = <int>[15, 30, 45, 60, 90];
  static const List<String> _preferences = <String>[
    'Balanced',
    'Morning',
    'Afternoon',
    'Back-to-back',
  ];

  final TextEditingController _titleController = TextEditingController(
    text: 'Quick meeting',
  );
  late int _durationMinutes;
  late String _preference;
  Set<String>? _includedCalendarIds;
  bool _booking = false;

  @override
  void initState() {
    super.initState();
    final AppState state = AppScope.stateWithoutListening(context);
    _durationMinutes = state.preferences.preferredMeetingMinutes;
    _preference = _preferences.contains(state.preferences.slotPreference)
        ? state.preferences.slotPreference
        : 'Balanced';
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final List<CalendarSource> enabledCalendars =
        state.calendars.where((CalendarSource c) => c.enabled).toList();
    final Set<String> includedIds = _includedCalendarIds == null
        ? enabledCalendars.map((CalendarSource c) => c.id).toSet()
        : _includedCalendarIds!
            .where((String id) =>
                enabledCalendars.any((CalendarSource c) => c.id == id))
            .toSet();
    if (includedIds.isEmpty) {
      includedIds.addAll(enabledCalendars.map((CalendarSource c) => c.id));
    }

    final List<Event> busy = state.events.where((Event e) {
      return DateTimeUtils.sameDay(e.start, state.selectedDay) &&
          includedIds.contains(e.calendarId);
    }).toList();

    final List<FreeSlot> slots = SlotFinder().findSlots(
      day: state.selectedDay,
      workdayStartHour: state.preferences.workdayStartHour,
      workdayEndHour: state.preferences.workdayEndHour,
      durationMinutes: _durationMinutes,
      busy: busy,
      bufferMinutes: state.preferences.bufferMinutes,
      preference: _preference,
      limit: 8,
    );

    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Availability'),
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
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacing),
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                tooltip: 'Previous day',
                icon: const Icon(Icons.chevron_left),
                onPressed: () => state.setDay(
                  state.selectedDay.subtract(const Duration(days: 1)),
                ),
              ),
              Expanded(
                child: Text(
                  DateTimeUtils.dateLabel(state.selectedDay),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              IconButton(
                tooltip: 'Next day',
                icon: const Icon(Icons.chevron_right),
                onPressed: () => state.setDay(
                  state.selectedDay.add(const Duration(days: 1)),
                ),
              ),
              TextButton(
                onPressed: () => state.setDay(DateTime.now()),
                child: const Text('Today'),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.compactSpacing),
          SectionHeader(
            title: 'Meeting length',
            subtitle:
                '${state.preferences.bufferMinutes} min buffer around busy events',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final int minutes in _durationChoices)
                ChoiceChip(
                  label: Text(DateTimeUtils.durationLabel(minutes)),
                  selected: _durationMinutes == minutes,
                  onSelected: (_) =>
                      setState(() => _durationMinutes = minutes),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing),
          SectionHeader(title: 'Calendars included'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final CalendarSource calendar in enabledCalendars)
                FilterChip(
                  label: Text(calendar.name),
                  selected: includedIds.contains(calendar.id),
                  showCheckmark: false,
                  avatar: CircleAvatar(
                    radius: 5,
                    backgroundColor: SeedDataService.colorFromHex(
                      calendar.colorHex,
                    ),
                  ),
                  onSelected: (bool selected) {
                    setState(() {
                      final Set<String> next = Set<String>.from(includedIds);
                      if (selected) {
                        next.add(calendar.id);
                      } else if (next.length > 1) {
                        next.remove(calendar.id);
                      }
                      _includedCalendarIds = next;
                    });
                  },
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spacing),
          SectionHeader(title: 'Suggestion style'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final String preference in _preferences)
                ChoiceChip(
                  label: Text(preference),
                  selected: _preference == preference,
                  onSelected: (_) =>
                      setState(() => _preference = preference),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Meeting title',
              hintText: 'Quick meeting',
              prefixIcon: Icon(Icons.title_outlined),
            ),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(
            title: 'Suggested free slots',
            subtitle: slots.isEmpty
                ? 'No open slots within working hours'
                : '${slots.length} conflict-free options ranked for you',
            trailing: Icon(Icons.auto_awesome_outlined,
                size: 20, color: colors.primary),
          ),
          const SizedBox(height: 12),
          if (slots.isEmpty)
            AppEmptyState(
              icon: Icons.event_busy_outlined,
              title: 'No free slots found',
              message: 'Try a shorter meeting, another day, or fewer calendars.',
            )
          else
            for (int i = 0; i < slots.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SlotCard(
                  rank: i + 1,
                  slot: slots[i],
                  isTop: i == 0,
                  booking: _booking,
                  onBook: () => _bookSlot(context, state, slots[i], busy),
                  onCustomize: () => _openEditor(context, slots[i]),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _bookSlot(
    BuildContext context,
    AppState state,
    FreeSlot slot,
    List<Event> busy,
  ) async {
    // Re-check live state right before saving to prevent double bookings.
    final List<Event> conflicts = state.conflictsFor(
      start: slot.start,
      end: slot.end,
    );
    if (state.calendars.isEmpty ||
        conflicts.isNotEmpty ||
        SlotFinder.hasConflict(
          start: slot.start,
          end: slot.end,
          busy: busy,
        )) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Slot is no longer free — double booking prevented.'),
        ),
      );
      return;
    }

    setState(() => _booking = true);
    final String title = _titleController.text.trim().isEmpty
        ? 'Quick meeting'
        : _titleController.text.trim();
    final Event event = Event(
      id: IdUtils.id('slot'),
      calendarId: state.calendars
          .firstWhere(
            (CalendarSource c) => c.enabled,
            orElse: () => state.calendars.first,
          )
          .id,
      title: title,
      start: slot.start,
      end: slot.end,
      notes: 'Booked from Find a Slot (${_preference.toLowerCase()}).',
      createdAt: DateTime.now(),
    );
    final List<Event> saveConflicts = await state.saveEvent(event);
    if (!context.mounted) return;
    setState(() => _booking = false);
    if (saveConflicts.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Double booking prevented — choose another time.'),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Booked ${DateTimeUtils.timeLabel(slot.start)} – '
          '${DateTimeUtils.timeLabel(slot.end)}',
        ),
      ),
    );
  }

  void _openEditor(BuildContext context, FreeSlot slot) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EventEditorScreen(
          initialStart: slot.start,
          initialDurationMinutes: slot.durationMinutes,
        ),
      ),
    );
  }
}

class _SlotCard extends StatelessWidget {
  const _SlotCard({
    required this.rank,
    required this.slot,
    required this.isTop,
    required this.booking,
    required this.onBook,
    required this.onCustomize,
  });

  final int rank;
  final FreeSlot slot;
  final bool isTop;
  final bool booking;
  final VoidCallback onBook;
  final VoidCallback onCustomize;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints box) {
        final double cardWidth = box.hasBoundedWidth ? box.maxWidth : 800.0;
        return SizedBox(
          width: cardWidth,
          child: Card(
            elevation: isTop ? 2 : 0,
            color: isTop ? colors.secondaryContainer : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacing,
                vertical: 12,
              ),
              child: Row(
                children: <Widget>[
                  CircleAvatar(
                    backgroundColor: isTop
                        ? colors.primary
                        : colors.surfaceContainerHighest,
                    foregroundColor:
                        isTop ? colors.onPrimary : colors.onSurfaceVariant,
                    child: Text('$rank'),
                  ),
                  const SizedBox(width: AppConstants.spacing),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${DateTimeUtils.timeLabel(slot.start)} – '
                          '${DateTimeUtils.timeLabel(slot.end)}',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          slot.reason,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: IconButton(
                      tooltip: 'Customize event',
                      icon: const Icon(Icons.tune_outlined),
                      onPressed: onCustomize,
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 140),
                    child: FilledButton(
                      onPressed: booking ? null : onBook,
                      child: Text(isTop ? 'Best · Book' : 'Book'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
