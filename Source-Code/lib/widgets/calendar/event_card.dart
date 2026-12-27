import 'package:material_ui/material_ui.dart';

import '../../core/utils/date_time_utils.dart';
import '../../models/calendar_source.dart';
import '../../models/event.dart';
import '../../services/seed_data_service.dart';

/// Compact agenda card for a single event, colored by its calendar source.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    this.calendar,
    this.onTap,
  });

  final Event event;
  final CalendarSource? calendar;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = calendar == null
        ? Theme.of(context).colorScheme.primary
        : SeedDataService.colorFromHex(calendar!.colorHex);
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 4,
          height: 44,
          decoration: BoxDecoration(
            color: event.isFocusBlock ? colors.tertiary : color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        title: Text(
          event.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${DateTimeUtils.timeLabel(event.start)} – '
          '${DateTimeUtils.timeLabel(event.end)}'
          '${calendar == null ? '' : ' · ${calendar!.name}'}',
        ),
        trailing: event.isFocusBlock
            ? Icon(Icons.auto_awesome_outlined, color: colors.tertiary)
            : const Icon(Icons.chevron_right),
      ),
    );
  }
}
