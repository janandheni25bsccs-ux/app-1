import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../../core/utils/id_utils.dart';
import '../../models/booking_link.dart';
import '../../state/app_state.dart';
import '../../widgets/common/section_header.dart';

/// Creates or edits a shareable [BookingLink].
class BookingLinkEditorScreen extends StatefulWidget {
  const BookingLinkEditorScreen({super.key, this.link});

  final BookingLink? link;

  @override
  State<BookingLinkEditorScreen> createState() =>
      _BookingLinkEditorScreenState();
}

class _BookingLinkEditorScreenState extends State<BookingLinkEditorScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _slugController = TextEditingController();

  late int _durationMinutes;
  late int _startHour;
  late int _endHour;
  late bool _isActive;
  bool _saving = false;

  static const List<int> _durationChoices = <int>[15, 30, 45, 60, 90];
  static const List<int> _hours = <int>[
    6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22,
  ];

  @override
  void initState() {
    super.initState();
    final AppState state = AppScope.stateWithoutListening(context);
    final BookingLink? existing = widget.link;
    if (existing != null) {
      _titleController.text = existing.title;
      _slugController.text = existing.slug;
      _durationMinutes = existing.durationMinutes;
      _startHour = existing.availableWindowStartHour;
      _endHour = existing.availableWindowEndHour;
      _isActive = existing.isActive;
    } else {
      _titleController.text = '30-min intro chat';
      _slugController.text = IdUtils.slug();
      _durationMinutes = state.preferences.preferredMeetingMinutes;
      if (!_durationChoices.contains(_durationMinutes)) {
        _durationMinutes = 30;
      }
      _startHour = state.preferences.workdayStartHour;
      _endHour = state.preferences.workdayEndHour;
      _isActive = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _slugController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool windowValid = _endHour > _startHour;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.link == null ? 'New booking link' : 'Edit booking link',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacing),
        children: <Widget>[
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Link title',
              hintText: 'e.g. 30-min intro chat',
              prefixIcon: Icon(Icons.link_outlined),
            ),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppConstants.spacing),
          TextField(
            controller: _slugController,
            decoration: const InputDecoration(
              labelText: 'Slug',
              hintText: 'alex-30min',
              prefixIcon: Icon(Icons.alternate_email),
              helperText: 'calendarcraft.app/book/<slug>',
            ),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(title: 'Meeting length'),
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
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(
            title: 'Available window',
            subtitle: 'Only open slots inside this window are offered',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: AppConstants.spacing,
            runSpacing: 8,
            children: <Widget>[
              SizedBox(
                width: 140,
                child: DropdownButtonFormField<int>(
                  initialValue: _startHour,
                  decoration: const InputDecoration(
                    labelText: 'Start',
                    border: OutlineInputBorder(),
                  ),
                  items: <DropdownMenuItem<int>>[
                    for (final int hour in _hours)
                      DropdownMenuItem<int>(
                        value: hour,
                        child: Text('${hour.toString().padLeft(2, '0')}:00'),
                      ),
                  ],
                  onChanged: (int? value) =>
                      setState(() => _startHour = value ?? 9),
                ),
              ),
              SizedBox(
                width: 140,
                child: DropdownButtonFormField<int>(
                  initialValue: _endHour,
                  decoration: const InputDecoration(
                    labelText: 'End',
                    border: OutlineInputBorder(),
                  ),
                  items: <DropdownMenuItem<int>>[
                    for (final int hour in _hours)
                      DropdownMenuItem<int>(
                        value: hour,
                        child: Text('${hour.toString().padLeft(2, '0')}:00'),
                      ),
                  ],
                  onChanged: (int? value) =>
                      setState(() => _endHour = value ?? 17),
                ),
              ),
            ],
          ),
          if (!windowValid) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              'End hour must be after start hour.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.error,
                  ),
            ),
          ],
          const SizedBox(height: AppConstants.spacing),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Link is active'),
            subtitle: const Text('Guests can book open slots'),
            value: _isActive,
            onChanged: (bool value) => setState(() => _isActive = value),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          FilledButton.icon(
            onPressed:
                windowValid && !_saving ? () => _save(context, state) : null,
            icon: const Icon(Icons.check),
            label: Text(widget.link == null ? 'Create link' : 'Save changes'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _save(BuildContext context, AppState state) async {
    final String rawSlug = _slugController.text.trim().toLowerCase();
    final String slug = rawSlug
        .replaceAll(RegExp(r'[^a-z0-9-]+'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    final String finalSlug = slug.isEmpty ? IdUtils.slug() : slug;
    final bool duplicate = state.bookingLinks.any(
      (BookingLink link) =>
          link.slug == finalSlug && link.id != widget.link?.id,
    );
    if (duplicate) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('That slug is already used by another link.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final String title = _titleController.text.trim().isEmpty
        ? 'Book a meeting'
        : _titleController.text.trim();
    final BookingLink link = widget.link == null
        ? BookingLink(
            id: IdUtils.id('link'),
            slug: finalSlug,
            title: title,
            durationMinutes: _durationMinutes,
            availableWindowStartHour: _startHour,
            availableWindowEndHour: _endHour,
            isActive: _isActive,
            createdAt: DateTime.now(),
          )
        : widget.link!.copyWith(
            slug: finalSlug,
            title: title,
            durationMinutes: _durationMinutes,
            availableWindowStartHour: _startHour,
            availableWindowEndHour: _endHour,
            isActive: _isActive,
          );
    await state.upsertBookingLink(link);
    if (!context.mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop(true);
  }
}
