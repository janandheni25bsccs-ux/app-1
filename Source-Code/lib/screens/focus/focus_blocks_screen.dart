import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_time_utils.dart';
import '../../models/event.dart';
import '../../screens/event/event_editor_screen.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../services/seed_data_service.dart';
import '../../state/app_state.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/section_header.dart';
import '../../widgets/navigation/app_navigation_drawer.dart';

/// M5: Automatic + manual focus blocks with preferences and day timeline.
class FocusBlocksScreen extends StatelessWidget {
  const FocusBlocksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final List<Event> dayEvents = state.eventsForSelectedDay();
    final List<Event> focusBlocks =
        dayEvents.where((Event e) => e.isFocusBlock).toList();
    final int goal = state.preferences.focusBlockMinutesPerDay.clamp(30, 180);
    final int scheduled = focusBlocks.fold<int>(
      0,
      (int sum, Event e) => sum + e.durationMinutes,
    );

    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Focus Time'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Preferences',
            icon: const Icon(Icons.tune_outlined),
            onPressed: () => _openPreferences(context),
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
          Card(
            color: colors.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(Icons.auto_awesome_outlined,
                          color: colors.onSecondaryContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$scheduled of $goal min protected',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: colors.onSecondaryContainer,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: (scheduled / goal).clamp(0.0, 1.0),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Preferred window: ${state.preferences.focusPreferredWindow} · '
                    '${state.preferences.workdayStartHour}:00–'
                    '${state.preferences.workdayEndHour}:00 · '
                    '${state.preferences.bufferMinutes} min buffer',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSecondaryContainer.withValues(
                            alpha: 0.85,
                          ),
                        ),
                  ),
                  const SizedBox(height: AppConstants.spacing),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton.icon(
                        onPressed: () => _autoBlock(context, state),
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Auto-block focus time'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => _openPreferences(context),
                        icon: const Icon(Icons.tune_outlined),
                        label: const Text('Edit preferences'),
                      ),
                      if (focusBlocks.isNotEmpty)
                        TextButton.icon(
                          onPressed: () => _clearAutoBlocks(context, state),
                          icon: const Icon(Icons.clear_all_outlined),
                          label: const Text('Clear auto blocks'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(
            title: 'Day timeline',
            subtitle: 'Focus time and meetings on ${DateTimeUtils.dateLabel(state.selectedDay)}',
          ),
          const SizedBox(height: 12),
          if (dayEvents.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No events scheduled for this day.'),
            )
          else
            for (final Event event in dayEvents) ...<Widget>[
              _TimelineRow(event: event, state: state),
              const SizedBox(height: 8),
            ],
          const SizedBox(height: AppConstants.largeSpacing),
          SectionHeader(
            title: 'Focus blocks',
            subtitle: focusBlocks.isEmpty
                ? 'No focus time protected yet'
                : '${focusBlocks.length} block(s) · $scheduled min total',
            trailing: TextButton.icon(
              onPressed: () => _addManualBlock(context, state),
              icon: const Icon(Icons.add),
              label: const Text('Add manually'),
            ),
          ),
          const SizedBox(height: 12),
          if (focusBlocks.isEmpty)
            AppEmptyState(
              icon: Icons.auto_awesome_outlined,
              title: 'Protect your focus time',
              message: 'Auto-block based on your preferences or add a block manually.',
              action: FilledButton.icon(
                onPressed: () => _autoBlock(context, state),
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Auto-block focus time'),
              ),
            )
          else
            for (final Event block in focusBlocks) ...<Widget>[
              _FocusBlockCard(
                block: block,
                state: state,
                onDelete: () => _deleteBlock(context, state, block),
                onEdit: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => EventEditorScreen(eventId: block.id),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _openPreferences(BuildContext context) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
    );
  }

  Future<void> _autoBlock(BuildContext context, AppState state) async {
    final int created = await state.autoBlockFocusTime(state.selectedDay);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          created > 0
              ? 'Blocked $created focus block(s) for uninterrupted work.'
              : 'No room for focus time in your preferred window.',
        ),
      ),
    );
  }

  Future<void> _clearAutoBlocks(BuildContext context, AppState state) async {
    final int removed = await state.removeAutoFocusBlocks(state.selectedDay);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed $removed auto-generated block(s).')),
    );
  }

  Future<void> _deleteBlock(
    BuildContext context,
    AppState state,
    Event block,
  ) async {
    await state.deleteEvent(block.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Focus block removed.')),
    );
  }

  Future<void> _addManualBlock(BuildContext context, AppState state) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => EventEditorScreen(
          initialStart: DateTimeUtils.atTime(
            state.selectedDay,
            state.preferences.workdayStartHour,
          ),
          initialDurationMinutes: state.preferences.focusBlockMinutesPerDay,
          initialTitle: 'Focus time · Deep work',
          initialIsFocusBlock: true,
        ),
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({required this.event, required this.state});

  final Event event;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Color calendarColor =
        SeedDataService.colorFromHex(
          state.calendarOrNull(event.calendarId)?.colorHex ?? '0xFF1565C0',
        );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: event.isFocusBlock
            ? colors.tertiaryContainer.withValues(alpha: 0.55)
            : colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(
            color: event.isFocusBlock ? colors.tertiary : calendarColor,
            width: 4,
          ),
        ),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 108,
            child: Text(
              DateTimeUtils.timeLabel(event.start),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  '${DateTimeUtils.durationLabel(event.durationMinutes)}'
                  '${event.isFocusBlock ? ' · Focus' : ''}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          Icon(
            event.isFocusBlock ? Icons.auto_awesome : Icons.event_outlined,
            size: 18,
            color: event.isFocusBlock ? colors.tertiary : calendarColor,
          ),
        ],
      ),
    );
  }
}

class _FocusBlockCard extends StatelessWidget {
  const _FocusBlockCard({
    required this.block,
    required this.state,
    required this.onDelete,
    required this.onEdit,
  });

  final Event block;
  final AppState state;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isAuto = block.notes.contains(AppState.autoFocusMarker);
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: colors.tertiaryContainer,
          child: Icon(Icons.auto_awesome_outlined,
              color: colors.onTertiaryContainer),
        ),
        title: Text(block.title),
        subtitle: Text(
          '${DateTimeUtils.timeLabel(block.start)} – '
          '${DateTimeUtils.timeLabel(block.end)} · '
          '${DateTimeUtils.durationLabel(block.durationMinutes)} · '
          '${isAuto ? 'Auto' : 'Manual'}',
        ),
        trailing: Wrap(
          spacing: 0,
          children: <Widget>[
            IconButton(
              tooltip: 'Edit focus block',
              icon: const Icon(Icons.edit_outlined),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Delete focus block',
              icon: Icon(Icons.delete_outline, color: colors.error),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
