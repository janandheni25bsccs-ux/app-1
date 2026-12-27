import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/utils/id_utils.dart';
import '../../models/calendar_source.dart';
import '../../models/event.dart';
import '../../services/seed_data_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common/conflict_banner.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/navigation/app_navigation_drawer.dart';

/// Tab-friendly meeting form with live double-booking prevention.
class ScheduleMeetingScreen extends StatefulWidget {
  const ScheduleMeetingScreen({super.key});

  @override
  State<ScheduleMeetingScreen> createState() => _ScheduleMeetingScreenState();
}

class _ScheduleMeetingScreenState extends State<ScheduleMeetingScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _attendeesController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  static const List<int> _durationChoices = <int>[15, 30, 45, 60, 90];

  late DateTime _start;
  late int _durationMinutes;
  late String _calendarId;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final AppState state = AppScope.stateWithoutListening(context);
    final DateTime now = DateTime.now();
    final int hour = now.hour < state.preferences.workdayStartHour
        ? state.preferences.workdayStartHour
        : (now.hour >= state.preferences.workdayEndHour
            ? state.preferences.workdayStartHour
            : now.hour);
    final int minute = hour == now.hour ? ((now.minute ~/ 15) + 1) * 15 : 0;
    _start = hour == now.hour && minute >= 60
        ? DateTime(now.year, now.month, now.day, hour + 1)
        : DateTime(now.year, now.month, now.day, hour, minute % 60);
    _durationMinutes = state.preferences.preferredMeetingMinutes;
    _calendarId = state.calendars.isNotEmpty
        ? state.calendars
            .firstWhere(
              (CalendarSource c) => c.enabled,
              orElse: () => state.calendars.first,
            )
            .id
        : '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _attendeesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  DateTime get _end => _start.add(Duration(minutes: _durationMinutes));

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final List<Event> conflicts = state.conflictsFor(
      start: _start,
      end: _end,
    );

    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Schedule Meeting'),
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
          Text(
            'Plan a conflict-free meeting',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'CalendarCraft checks every enabled calendar before it saves.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Meeting title',
              hintText: 'e.g. Product sync',
              prefixIcon: Icon(Icons.event_outlined),
            ),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppConstants.spacing),
          SectionHeader(title: 'Calendar'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final CalendarSource calendar in state.calendars)
                ChoiceChip(
                  label: Text(calendar.name),
                  selected: _calendarId == calendar.id,
                  showCheckmark: false,
                  avatar: CircleAvatar(
                    radius: 5,
                    backgroundColor:
                        SeedDataService.colorFromHex(calendar.colorHex),
                  ),
                  onSelected: (_) =>
                      setState(() => _calendarId = calendar.id),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(title: 'When'),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colors.outlineVariant),
            ),
            leading: const Icon(Icons.calendar_today_outlined),
            title: const Text('Date'),
            subtitle: Text(
              DateTimeUtils.dateLabel(_start),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            trailing: const Icon(Icons.edit_outlined, size: 18),
            onTap: () async {
              final DateTime? picked = await showDatePicker(
                context: context,
                initialDate: _start,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
              );
              if (picked != null && mounted) {
                setState(() => _start = DateTime(
                      picked.year,
                      picked.month,
                      picked.day,
                      _start.hour,
                      _start.minute,
                    ));
              }
            },
          ),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: colors.outlineVariant),
            ),
            leading: const Icon(Icons.schedule_outlined),
            title: const Text('Start time'),
            subtitle: Text(
              DateTimeUtils.timeLabel(_start),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            trailing: const Icon(Icons.edit_outlined, size: 18),
            onTap: () async {
              final TimeOfDay? picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay.fromDateTime(_start),
              );
              if (picked != null && mounted) {
                setState(() => _start = DateTime(
                      _start.year,
                      _start.month,
                      _start.day,
                      picked.hour,
                      picked.minute,
                    ));
              }
            },
          ),
          const SizedBox(height: 12),
          Text('Duration', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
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
          const SizedBox(height: 8),
          Text(
            '${DateTimeUtils.timeLabel(_start)} – '
            '${DateTimeUtils.timeLabel(_end)}',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          if (conflicts.isNotEmpty) ...<Widget>[
            ConflictBanner(
              titles: conflicts.map((Event e) => e.title).toList(),
            ),
            const SizedBox(height: 8),
            Text(
              'Pick another time to avoid a double booking.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onErrorContainer,
                  ),
            ),
          ] else
            Row(
              children: <Widget>[
                Icon(Icons.verified_outlined, size: 18, color: colors.primary),
                const SizedBox(width: 8),
                Text(
                  'No conflicts on enabled calendars',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                      ),
                ),
              ],
            ),
          const SizedBox(height: AppConstants.spacing),
          TextField(
            controller: _locationController,
            decoration: const InputDecoration(
              labelText: 'Location',
              hintText: 'Room or meeting link',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: AppConstants.spacing),
          TextField(
            controller: _attendeesController,
            decoration: const InputDecoration(
              labelText: 'Attendees',
              hintText: 'Comma-separated names or emails',
              prefixIcon: Icon(Icons.people_outline),
            ),
          ),
          const SizedBox(height: AppConstants.spacing),
          TextField(
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: 'Agenda / notes',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.notes_outlined),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          FilledButton.icon(
            onPressed: conflicts.isNotEmpty || _saving || _calendarId.isEmpty
                ? null
                : () => _save(context, state),
            icon: const Icon(Icons.check),
            label: const Text('Schedule meeting'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _save(BuildContext context, AppState state) async {
    setState(() => _saving = true);
    final String title = _titleController.text.trim().isEmpty
        ? 'Untitled meeting'
        : _titleController.text.trim();
    final List<String> attendees = _attendeesController.text
        .split(',')
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty)
        .toList();
    final Event event = Event(
      id: IdUtils.id('mtg'),
      calendarId: _calendarId,
      title: title,
      start: _start,
      end: _end,
      location: _locationController.text.trim(),
      notes: _notesController.text.trim(),
      attendees: attendees,
      createdAt: DateTime.now(),
    );
    final List<Event> conflicts = await state.saveEvent(event);
    if (!context.mounted) return;
    setState(() => _saving = false);
    if (conflicts.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Double booking prevented — choose another time.'),
        ),
      );
      return;
    }
    _titleController.clear();
    _locationController.clear();
    _attendeesController.clear();
    _notesController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Meeting scheduled · ${DateTimeUtils.dateLabel(_start)} '
          '${DateTimeUtils.timeLabel(_start)}',
        ),
      ),
    );
  }
}
