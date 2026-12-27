import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/id_utils.dart';
import '../../models/calendar_source.dart';
import '../../models/user_preferences.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../services/seed_data_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/navigation/app_navigation_drawer.dart';

/// M6: Settings for calendars, appearance, preferences and local data.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const List<String> _palette = <String>[
    '0xFF1565C0',
    '0xFF00897B',
    '0xFF7B1FA2',
    '0xFFC62828',
    '0xFFEF6C00',
    '0xFF2E7D32',
  ];
  static const List<String> _calendarTypes = <String>[
    'work',
    'personal',
    'team',
    'other',
  ];

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    final UserPreferences prefs = state.preferences;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.spacing),
        children: <Widget>[
          const SectionHeader(
            title: 'Preferences',
            subtitle: 'Working hours, meeting defaults and focus time',
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.primaryContainer,
                child: Icon(Icons.tune_outlined,
                    color: colors.onPrimaryContainer),
              ),
              title: Text(prefs.displayName),
              subtitle: Text(
                'Work ${prefs.workdayStartHour}:00–${prefs.workdayEndHour}:00 · '
                '${prefs.preferredMeetingMinutes} min meetings · '
                '${prefs.focusBlockMinutesPerDay} min focus · '
                '${prefs.bufferMinutes} min buffer',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) => const OnboardingScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(
            title: 'Calendars',
            subtitle:
                '${state.calendars.where((CalendarSource c) => c.enabled).length} '
                'of ${state.calendars.length} merged into your agenda',
            trailing: TextButton.icon(
              onPressed: () => _addCalendar(context, state),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ),
          const SizedBox(height: 8),
          if (state.calendars.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.calendar_today_outlined),
                title: Text('No calendars'),
                subtitle: Text('Add a calendar source to start scheduling.'),
              ),
            )
          else
            Card(
              child: Column(
                children: <Widget>[
                  for (int i = 0; i < state.calendars.length; i++) ...<Widget>[
                    _CalendarTile(
                      calendar: state.calendars[i],
                      state: state,
                      canDelete: state.calendars.length > 1,
                    ),
                    if (i < state.calendars.length - 1)
                      const Divider(height: 1),
                  ],
                ],
              ),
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
                  selected: prefs.themeMode == mode,
                  onSelected: (_) => state.updatePreferences(
                    prefs.copyWith(themeMode: mode),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          const SectionHeader(
            title: 'Data',
            subtitle: 'Everything is stored locally on this device',
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.restart_alt),
                  title: const Text('Restore demo data'),
                  subtitle: const Text(
                    'Reload the sample calendars, events and booking link',
                  ),
                  onTap: () => _resetDemo(context, state),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_sweep_outlined, color: colors.error),
                  title: Text(
                    'Clear all data',
                    style: TextStyle(color: colors.error),
                  ),
                  subtitle: const Text(
                    'Remove calendars, events, booking links and bookings',
                  ),
                  onTap: () => _clearAll(context, state),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          const SectionHeader(title: 'About'),
          const SizedBox(height: 8),
          const Card(
            child: ListTile(
              leading: Icon(Icons.auto_awesome),
              title: Text('${AppConstants.appName} 1.0.0'),
              subtitle: Text(
                'Offline-first scheduling assistant · '
                '${AppConstants.packageId}',
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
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

  Future<void> _addCalendar(BuildContext context, AppState state) async {
    final CalendarSource? created = await showDialog<CalendarSource>(
      context: context,
      builder: (BuildContext dialogContext) => _CalendarEditorDialog(
        palette: _palette,
        types: _calendarTypes,
      ),
    );
    if (created == null) return;
    await state.addCalendar(
      name: created.name,
      colorHex: created.colorHex,
      type: created.type,
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Calendar "${created.name}" added.')),
    );
  }

  Future<void> _resetDemo(BuildContext context, AppState state) async {
    await state.resetDemoData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Demo data restored.')),
    );
  }

  Future<void> _clearAll(BuildContext context, AppState state) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This removes every calendar, event, booking link and booking from '
          'this device. It cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear everything'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await state.clearAllData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All local data cleared.')),
    );
  }
}

class _CalendarTile extends StatelessWidget {
  const _CalendarTile({
    required this.calendar,
    required this.state,
    required this.canDelete,
  });

  final CalendarSource calendar;
  final AppState state;
  final bool canDelete;

  @override
  Widget build(BuildContext context) {
    final Color color = SeedDataService.colorFromHex(calendar.colorHex);
    return ListTile(
      leading: CircleAvatar(
        radius: 12,
        backgroundColor: color,
        child: Icon(
          calendar.enabled ? Icons.check : Icons.remove,
          size: 14,
          color: Colors.white,
        ),
      ),
      title: Text(calendar.name),
      subtitle: Text(
        '${calendar.type[0].toUpperCase()}${calendar.type.substring(1)} · '
        '${calendar.enabled ? 'Shown in agenda' : 'Hidden'}',
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Switch(
            value: calendar.enabled,
            onChanged: (bool value) =>
                state.setCalendarEnabled(calendar.id, value),
          ),
          IconButton(
            tooltip: 'Delete calendar',
            icon: Icon(
              Icons.delete_outline,
              color: canDelete
                  ? Theme.of(context).colorScheme.error
                  : Theme.of(context).colorScheme.outline,
            ),
            onPressed: canDelete
                ? () => _confirmDelete(context)
                : null,
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text('Delete "${calendar.name}"?'),
        content: const Text(
          'Events on this calendar stay in storage but are no longer shown in '
          'your agenda.',
        ),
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
    if (confirmed != true) return;
    await state.deleteCalendar(calendar.id);
  }
}

class _CalendarEditorDialog extends StatefulWidget {
  const _CalendarEditorDialog({
    required this.palette,
    required this.types,
  });

  final List<String> palette;
  final List<String> types;

  @override
  State<_CalendarEditorDialog> createState() => _CalendarEditorDialogState();
}

class _CalendarEditorDialogState extends State<_CalendarEditorDialog> {
  final TextEditingController _nameController = TextEditingController();
  String _type = 'work';
  late String _colorHex;

  @override
  void initState() {
    super.initState();
    _colorHex = widget.palette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add calendar'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Calendar name',
                hintText: 'Side project',
              ),
            ),
            const SizedBox(height: 12),
            const Text('Type'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              children: <Widget>[
                for (final String type in widget.types)
                  ChoiceChip(
                    label: Text('${type[0].toUpperCase()}${type.substring(1)}'),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            const Text('Color'),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: <Widget>[
                for (final String hex in widget.palette)
                  ChoiceChip(
                    label: const SizedBox.shrink(),
                    avatar: CircleAvatar(
                      backgroundColor: SeedDataService.colorFromHex(hex),
                    ),
                    selected: _colorHex == hex,
                    onSelected: (_) => setState(() => _colorHex = hex),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final String name = _nameController.text.trim();
            Navigator.of(context).pop(
              CalendarSource(
                id: IdUtils.id('cal'),
                name: name.isEmpty ? 'New calendar' : name,
                colorHex: _colorHex,
                enabled: true,
                type: _type,
              ),
            );
          },
          child: const Text('Add calendar'),
        ),
      ],
    );
  }
}
