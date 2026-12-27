import '../../models/event.dart';

/// A candidate free meeting slot produced by [SlotFinder].
class FreeSlot {
  const FreeSlot({
    required this.start,
    required this.end,
    required this.score,
    required this.reason,
  });

  final DateTime start;
  final DateTime end;
  final double score;
  final String reason;

  int get durationMinutes => end.difference(start).inMinutes;
}

/// Computes free slots and ranks them according to user preferences.
class SlotFinder {
  const SlotFinder();

  /// Returns ranked free slots of [durationMinutes] within working hours.
  ///
  /// [busy] must contain all events from enabled calendars (including focus
  /// blocks) to enforce no double bookings. [bufferMinutes] is applied around
  /// each busy interval.
  List<FreeSlot> findSlots({
    required DateTime day,
    required int workdayStartHour,
    required int workdayEndHour,
    required int durationMinutes,
    required List<Event> busy,
    int bufferMinutes = 10,
    int stepMinutes = 15,
    String preference = 'Balanced',
    int limit = 6,
  }) {
    if (durationMinutes <= 0 || stepMinutes <= 0) return const <FreeSlot>[];

    final DateTime dayStart =
        DateTime(day.year, day.month, day.day, workdayStartHour);
    final DateTime dayEnd =
        DateTime(day.year, day.month, day.day, workdayEndHour);
    if (!dayEnd.isAfter(dayStart)) return const <FreeSlot>[];

    final List<({DateTime start, DateTime end})> blocked =
        _bufferedIntervals(busy, bufferMinutes);
    final List<FreeSlot> slots = <FreeSlot>[];
    final Duration step = Duration(minutes: stepMinutes);
    final Duration duration = Duration(minutes: durationMinutes);

    for (DateTime candidate = dayStart;
        !candidate.add(duration).isAfter(dayEnd);
        candidate = candidate.add(step)) {
      final DateTime candidateEnd = candidate.add(duration);
      if (hasConflict(
        start: candidate,
        end: candidateEnd,
        busy: busy,
        bufferMinutes: bufferMinutes,
      )) {
        continue;
      }

      final double hour = candidate.hour + candidate.minute / 60.0;
      double score = 100.0;
      String reason = 'Open on all calendars';
      switch (preference) {
        case 'Morning':
          score -= (hour - workdayStartHour).abs() * 4;
          reason = 'Morning focus-friendly slot';
        case 'Afternoon':
          score -= (hour - (workdayStartHour + workdayEndHour) / 2).abs() * 4;
          reason = 'Afternoon slot';
        case 'Back-to-back':
          score -= _gapPenalty(candidate, blocked);
          reason = 'Efficient use of your day';
        default:
          score -= (hour - 11.0).abs() * 2;
      }
      slots.add(FreeSlot(
        start: candidate,
        end: candidateEnd,
        score: score,
        reason: reason,
      ));
    }

    slots.sort((FreeSlot a, FreeSlot b) => b.score.compareTo(a.score));
    return slots.take(limit).toList();
  }

  List<({DateTime start, DateTime end})> _bufferedIntervals(
    List<Event> busy,
    int bufferMinutes,
  ) {
    final Duration buffer = Duration(minutes: bufferMinutes);
    return busy
        .map((Event e) => (
              start: e.start.subtract(buffer),
              end: e.end.add(buffer),
            ))
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  double _gapPenalty(
    DateTime candidate,
    List<({DateTime start, DateTime end})> blocked,
  ) {
    double best = 240.0;
    for (final interval in blocked) {
      final int before = candidate.difference(interval.end).inMinutes;
      final int after = interval.start.difference(candidate).inMinutes;
      if (before >= 0 && before < best) best = before.toDouble();
      if (after >= 0 && after < best) best = after.toDouble();
    }
    return best / 4.0;
  }

  /// Exact overlap check used for both slot finding and booking validation.
  static bool hasConflict({
    required DateTime start,
    required DateTime end,
    required List<Event> busy,
    int bufferMinutes = 0,
  }) {
    final DateTime bufferedStart =
        start.subtract(Duration(minutes: bufferMinutes));
    final DateTime bufferedEnd = end.add(Duration(minutes: bufferMinutes));
    return busy.any((Event event) =>
        bufferedStart.isBefore(event.end) && bufferedEnd.isAfter(event.start));
  }
}
