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

/// M3: Create or edit an event with real-time double-booking prevention.
class EventEditorScreen extends StatefulWidget {
  const EventEditorScreen({
    super.key,
    this.eventId,
    this.initialStart,
    this.initialDurationMinutes,
    this.initialTitle,
    this.initialIsFocusBlock = false,
  });

  final String? eventId;
  final DateTime? initialStart;
  final int? initialDurationMinutes;
  final String? initialTitle;
  final bool initialIsFocusBlock;

  @override
  State<EventEditorScreen> createState() => _EventEditorScreenState();
}

class _EventEditorScreenState extends State<EventEditorScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  late DateTime _start;
  late int _durationMinutes;
  late String _calendarId;
  late bool _isFocusBlock;
  bool _saving = false;

  static const List<int> _durationChoices = <int>[15, 30, 45, 60, 90];

  @override
  void initState() {
    super.initState();
    final AppState state = AppScope.stateWithoutListening(context);
    final Event? existing = widget.eventId == null
        ? null
        : state.events
            .cast<Event?>()
            .firstWhere((Event? e) => e?.id == widget.eventId, orElse: () => null);

    if (existing != null) {
      _titleController.text = existing.title;
      _locationController.text = existing.location;
      _notesController.text = existing.notes;
      _start = existing.start;
      _durationMinutes = existing.durationMinutes;
      _calendarId = existing.calendarId;
      _isFocusBlock = existing.isFocusBlock;
    } else if (widget.initialStart != null) {
      _titleController.text = widget.initialTitle ?? '';
      _start = widget.initialStart!;
      _durationMinutes = widget.initialDurationMinutes ??
          (widget.initialIsFocusBlock
              ? state.preferences.focusBlockMinutesPerDay
              : state.preferences.preferredMeetingMinutes);
      _calendarId = state.calendars.isNotEmpty
          ? state.calendars
              .firstWhere(
                (CalendarSource c) => c.enabled,
                orElse: () => state.calendars.first,
              )
              .id
          : '';
      _isFocusBlock = widget.initialIsFocusBlock;
    } else {
      final DateTime now = DateTime.now();
      // Default to the next quarter-hour inside working hours.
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
      _calendarId = state.calendars.isNotEmpty ? state.calendars.first.id : '';
      _isFocusBlock = false;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  DateTime get _end =>
      _start.add(Duration(minutes: _durationMinutes));

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final List<Event> conflicts = state.conflictsFor(
      start: _start,
      end: _end,
      excludeEventId: widget.eventId,
    );
    final bool isEditing = widget.eventId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit event' : 'New event'),
        actions: <Widget>[
          if (isEditing)
            IconButton(
              tooltip: 'Delete event',
              icon: Icon(Icons.delete_outline, color: colors.error),
              onPressed: () => _confirmDelete(context, state),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacing),
        children: <Widget>[
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Event title',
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
          _DateTimeTile(
            icon: Icons.calendar_today_outlined,
            label: 'Date',
            value: DateTimeUtils.dateLabel(_start),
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
          _DateTimeTile(
            icon: Icons.schedule_outlined,
            label: 'Start time',
            value: DateTimeUtils.timeLabel(_start),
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
            const SizedBox(height: AppConstants.spacing),
          ] else
            Padding(
              padding: const EdgeInsets.only(bottom: AppConstants.spacing),
              child: Row(
                children: <Widget>[
                  Icon(Icons.verified_outlined,
                      size: 18, color: colors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'No conflicts on enabled calendars',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.primary,
                        ),
                  ),
                ],
              ),
            ),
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
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: 'Notes',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.notes_outlined),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              _isFocusBlock ? 'Protected focus block' : 'Mark as focus block',
            ),
            subtitle: const Text('Blocks this time from new meetings'),
            value: _isFocusBlock,
            onChanged: (bool value) => setState(() => _isFocusBlock = value),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          FilledButton.icon(
            onPressed: conflicts.isNotEmpty || _saving || _calendarId.isEmpty
                ? null
                : () => _save(context, state),
            icon: const Icon(Icons.check),
            label: Text(isEditing ? 'Save changes' : 'Add event'),
          ),
        ],
      ),
    );
  }

  Future<void> _save(BuildContext context, AppState state) async {
    setState(() => _saving = true);
    final String title = _titleController.text.trim().isEmpty
        ? 'Untitled event'
        : _titleController.text.trim();
    final Event event = Event(
      id: widget.eventId ?? IdUtils.id('evt'),
      calendarId: _calendarId,
      title: title,
      start: _start,
      end: _end,
      location: _locationController.text.trim(),
      notes: _notesController.text.trim(),
      isFocusBlock: _isFocusBlock,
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
    Navigator.of(context).pop(true);
  }

  Future<void> _confirmDelete(BuildContext context, AppState state) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Delete event?'),
        content: const Text('This will remove the event from your calendars.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm != true || widget.eventId == null || !context.mounted) return;
    await state.deleteEvent(widget.eventId!);
    if (!context.mounted) return;
    Navigator.of(context).pop(true);
  }
}

class _DateTimeTile extends StatelessWidget {
  const _DateTimeTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      leading: Icon(icon),
      title: Text(label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              )),
      subtitle: Text(value,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.edit_outlined, size: 18),
      onTap: onTap,
    );
  }
}
