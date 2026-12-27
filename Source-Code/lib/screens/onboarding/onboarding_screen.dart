import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../../models/user_preferences.dart';
import '../../state/app_state.dart';
import '../../widgets/common/section_header.dart';

/// M5: Onboarding / preferences flow driving suggestions and focus blocks.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final TextEditingController _nameController;
  late int _workdayStartHour;
  late int _workdayEndHour;
  late int _preferredMeetingMinutes;
  late int _bufferMinutes;
  late int _focusBlockMinutesPerDay;
  late String _focusPreferredWindow;
  late String _slotPreference;
  late ThemeMode _themeMode;
  bool _autoBlockNow = true;
  bool _saving = false;

  static const List<int> _hours = <int>[
    6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22,
  ];
  static const List<int> _meetingLengths = <int>[15, 30, 45, 60, 90];
  static const List<int> _buffers = <int>[0, 5, 10, 15, 20];
  static const List<int> _focusGoals = <int>[30, 60, 90, 120, 180];
  static const List<String> _focusWindows = <String>[
    'Morning',
    'Afternoon',
    'Any',
  ];
  static const List<String> _slotPreferences = <String>[
    'Balanced',
    'Morning',
    'Afternoon',
    'Back-to-back',
  ];

  @override
  void initState() {
    super.initState();
    final UserPreferences prefs =
        AppScope.stateWithoutListening(context).preferences;
    _nameController = TextEditingController(text: prefs.displayName);
    _workdayStartHour = prefs.workdayStartHour;
    _workdayEndHour = prefs.workdayEndHour;
    _preferredMeetingMinutes = prefs.preferredMeetingMinutes;
    _bufferMinutes = prefs.bufferMinutes;
    _focusBlockMinutesPerDay = prefs.focusBlockMinutesPerDay;
    _focusPreferredWindow = _focusWindows.contains(prefs.focusPreferredWindow)
        ? prefs.focusPreferredWindow
        : 'Morning';
    _slotPreference = _slotPreferences.contains(prefs.slotPreference)
        ? prefs.slotPreference
        : 'Balanced';
    _themeMode = prefs.themeMode;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _hoursValid => _workdayEndHour > _workdayStartHour;

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Preferences')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacing),
        children: <Widget>[
          Text(
            'Tailor CalendarCraft to your day',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Preferences power free-slot ranking and automatic focus blocks.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          const SectionHeader(title: 'Profile'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Display name',
              hintText: 'Alex Morgan',
              prefixIcon: Icon(Icons.person_outline),
            ),
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          const SectionHeader(title: 'Working hours'),
          const SizedBox(height: 8),
          Wrap(
            spacing: AppConstants.spacing,
            runSpacing: 8,
            children: <Widget>[
              _hourDropdown(
                label: 'Start',
                value: _workdayStartHour,
                onChanged: (int? value) =>
                    setState(() => _workdayStartHour = value ?? 9),
              ),
              _hourDropdown(
                label: 'End',
                value: _workdayEndHour,
                onChanged: (int? value) =>
                    setState(() => _workdayEndHour = value ?? 17),
              ),
            ],
          ),
          if (!_hoursValid) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              'End hour must be after start hour.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
            ),
          ],
          const SizedBox(height: AppConstants.largeSpacing),
          const SectionHeader(title: 'Meeting defaults'),
          const SizedBox(height: 8),
          Text(
            'Preferred length',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final int minutes in _meetingLengths)
                ChoiceChip(
                  label: Text(DateTimeUtils.durationLabel(minutes)),
                  selected: _preferredMeetingMinutes == minutes,
                  onSelected: (_) =>
                      setState(() => _preferredMeetingMinutes = minutes),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Buffer around busy events',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final int minutes in _buffers)
                ChoiceChip(
                  label: Text(minutes == 0 ? 'None' : '$minutes min'),
                  selected: _bufferMinutes == minutes,
                  onSelected: (_) => setState(() => _bufferMinutes = minutes),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Suggestion style',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final String preference in _slotPreferences)
                ChoiceChip(
                  label: Text(preference),
                  selected: _slotPreference == preference,
                  onSelected: (_) =>
                      setState(() => _slotPreference = preference),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          const SectionHeader(title: 'Automatic focus time'),
          const SizedBox(height: 8),
          Text(
            'Daily focus goal',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final int minutes in _focusGoals)
                ChoiceChip(
                  label: Text(DateTimeUtils.durationLabel(minutes)),
                  selected: _focusBlockMinutesPerDay == minutes,
                  onSelected: (_) =>
                      setState(() => _focusBlockMinutesPerDay = minutes),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Preferred focus window',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final String window in _focusWindows)
                ChoiceChip(
                  label: Text(window),
                  selected: _focusPreferredWindow == window,
                  onSelected: (_) =>
                      setState(() => _focusPreferredWindow = window),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Re-block today immediately'),
            subtitle: const Text(
              'Regenerate today’s focus blocks when saving',
            ),
            value: _autoBlockNow,
            onChanged: (bool value) => setState(() => _autoBlockNow = value),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          const SectionHeader(title: 'Appearance'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final ThemeMode mode in ThemeMode.values)
                ChoiceChip(
                  label: Text(_themeLabel(mode)),
                  selected: _themeMode == mode,
                  onSelected: (_) => setState(() => _themeMode = mode),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          FilledButton.icon(
            onPressed: _hoursValid && !_saving ? () => _save(context, state) : null,
            icon: const Icon(Icons.check),
            label: Text(_saving ? 'Saving…' : 'Save preferences'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _hourDropdown({
    required String label,
    required int value,
    required ValueChanged<int?> onChanged,
  }) {
    return SizedBox(
      width: 140,
      child: DropdownButtonFormField<int>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        items: <DropdownMenuItem<int>>[
          for (final int hour in _hours)
            DropdownMenuItem<int>(
              value: hour,
              child: Text('${hour.toString().padLeft(2, '0')}:00'),
            ),
        ],
        onChanged: onChanged,
      ),
    );
  }

  static String _themeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  Future<void> _save(BuildContext context, AppState state) async {
    setState(() => _saving = true);
    final UserPreferences next = state.preferences.copyWith(
      displayName: _nameController.text.trim().isEmpty
          ? 'Alex Morgan'
          : _nameController.text.trim(),
      workdayStartHour: _workdayStartHour,
      workdayEndHour: _workdayEndHour,
      preferredMeetingMinutes: _preferredMeetingMinutes,
      bufferMinutes: _bufferMinutes,
      focusBlockMinutesPerDay: _focusBlockMinutesPerDay,
      focusPreferredWindow: _focusPreferredWindow,
      slotPreference: _slotPreference,
      themeMode: _themeMode,
      onboardingComplete: true,
    );
    await state.updatePreferences(next);
    final int created =
        _autoBlockNow ? await state.autoBlockFocusTime(state.selectedDay) : 0;
    if (!context.mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          created > 0
              ? 'Preferences saved · $created focus block(s) scheduled'
              : 'Preferences saved',
        ),
      ),
    );
  }
}
