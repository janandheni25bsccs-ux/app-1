import 'package:material_ui/material_ui.dart';

import '../../models/calendar_source.dart';
import '../../services/seed_data_service.dart';

/// Horizontal filter chips for toggling calendar sources.
class CalendarFilterChips extends StatelessWidget {
  const CalendarFilterChips({
    super.key,
    required this.calendars,
    required this.onToggle,
  });

  final List<CalendarSource> calendars;
  final void Function(CalendarSource calendar, bool enabled) onToggle;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final CalendarSource calendar in calendars) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: calendar.enabled,
                showCheckmark: false,
                avatar: CircleAvatar(
                  radius: 5,
                  backgroundColor:
                      SeedDataService.colorFromHex(calendar.colorHex),
                ),
                label: Text(calendar.name),
                onSelected: (bool value) => onToggle(calendar, value),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
