import '../../models/event.dart';
import 'date_time_utils.dart';

/// A contiguous interval of protected focus time.
typedef FocusInterval = ({DateTime start, DateTime end});

/// Result of automatic focus-block generation.
class FocusPlan {
  const FocusPlan({
    required this.blocks,
    required this.totalMinutes,
  });

  final List<FocusInterval> blocks;
  final int totalMinutes;

  int get blockCount => blocks.length;
}

/// Allocates daily focus minutes inside the preferred window while respecting
/// working hours, existing events and the minimum meeting buffer.
class FocusScheduler {
  const FocusScheduler();

  FocusPlan generate({
    required DateTime day,
    required int workdayStartHour,
    required int workdayEndHour,
    required int targetMinutes,
    required String preferredWindow,
    required List<Event> busy,
    int bufferMinutes = 0,
    int chunkMinutes = 15,
  }) {
    final int target = targetMinutes.clamp(30, 180);
    final int step = chunkMinutes.clamp(5, 60);
    final DateTime workStart =
        DateTimeUtils.atTime(day, workdayStartHour);
    final DateTime workEnd = DateTimeUtils.atTime(day, workdayEndHour);
    if (!workEnd.isAfter(workStart)) {
      return const FocusPlan(blocks: <FocusInterval>[], totalMinutes: 0);
    }

    final DateTime noon = DateTimeUtils.atTime(day, 12);
    final DateTime windowStart;
    final DateTime windowEnd;
    switch (preferredWindow) {
      case 'Morning':
        windowStart = workStart;
        windowEnd = noon.isBefore(workEnd) ? noon : workEnd;
      case 'Afternoon':
        windowStart = noon.isAfter(workStart) ? noon : workStart;
        windowEnd = workEnd;
      default: // Any
        windowStart = workStart;
        windowEnd = workEnd;
    }
    if (!windowEnd.isAfter(windowStart)) {
      return const FocusPlan(blocks: <FocusInterval>[], totalMinutes: 0);
    }

    final List<FocusInterval> blocked = <FocusInterval>[];
    final Duration buffer = Duration(minutes: bufferMinutes);
    for (final Event event in busy) {
      final DateTime start =
          event.start.subtract(buffer).isBefore(windowStart)
              ? windowStart
              : event.start.subtract(buffer);
      final DateTime end = event.end.add(buffer).isAfter(windowEnd)
          ? windowEnd
          : event.end.add(buffer);
      if (end.isAfter(start) && start.isBefore(windowEnd) && end.isAfter(windowStart)) {
        blocked.add((start: start, end: end));
      }
    }
    blocked.sort((FocusInterval a, FocusInterval b) =>
        a.start.compareTo(b.start));

    final List<FocusInterval> merged = <FocusInterval>[];
    for (final FocusInterval interval in blocked) {
      if (merged.isEmpty || interval.start.isAfter(merged.last.end)) {
        merged.add(interval);
      } else if (interval.end.isAfter(merged.last.end)) {
        merged[merged.length - 1] =
            (start: merged.last.start, end: interval.end);
      }
    }

    final List<FocusInterval> gaps = <FocusInterval>[];
    DateTime cursor = windowStart;
    for (final FocusInterval interval in merged) {
      if (interval.start.difference(cursor) >= Duration(minutes: step)) {
        gaps.add((start: cursor, end: interval.start));
      }
      if (interval.end.isAfter(cursor)) cursor = interval.end;
    }
    if (windowEnd.difference(cursor) >= Duration(minutes: step)) {
      gaps.add((start: cursor, end: windowEnd));
    }
    // Prefer the largest continuous gaps to minimize fragmentation.
    gaps.sort((FocusInterval a, FocusInterval b) =>
        b.end.difference(b.start).compareTo(a.end.difference(a.start)));

    final List<FocusInterval> chosen = <FocusInterval>[];
    int remaining = target;
    for (final FocusInterval gap in gaps) {
      if (remaining <= 0) break;
      DateTime start = gap.start;
      final int overshoot = start.minute % step;
      if (overshoot != 0) {
        start = start.add(Duration(minutes: step - overshoot));
      }
      while (remaining >= step &&
          !start.add(Duration(minutes: step)).isAfter(gap.end)) {
        final DateTime end = start.add(Duration(minutes: step));
        if (chosen.isNotEmpty && chosen.last.end == start) {
          chosen[chosen.length - 1] =
              (start: chosen.last.start, end: end);
        } else {
          chosen.add((start: start, end: end));
        }
        remaining -= step;
        start = end;
      }
    }

    final int total = chosen.fold<int>(
      0,
      (int sum, FocusInterval block) =>
          sum + block.end.difference(block.start).inMinutes,
    );
    return FocusPlan(blocks: chosen, totalMinutes: total);
  }
}
