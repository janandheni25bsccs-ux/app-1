/// An event on a calendar, including automatically blocked focus time.
class Event {
  const Event({
    required this.id,
    required this.calendarId,
    required this.title,
    required this.start,
    required this.end,
    this.location = '',
    this.notes = '',
    this.attendees = const <String>[],
    this.isFocusBlock = false,
    required this.createdAt,
  });

  final String id;
  final String calendarId;
  final String title;
  final DateTime start;
  final DateTime end;
  final String location;
  final String notes;
  final List<String> attendees;
  final bool isFocusBlock;
  final DateTime createdAt;

  int get durationMinutes => end.difference(start).inMinutes;

  bool overlaps(Event other) =>
      start.isBefore(other.end) && end.isAfter(other.start);

  Event copyWith({
    String? id,
    String? calendarId,
    String? title,
    DateTime? start,
    DateTime? end,
    String? location,
    String? notes,
    List<String>? attendees,
    bool? isFocusBlock,
    DateTime? createdAt,
  }) =>
      Event(
        id: id ?? this.id,
        calendarId: calendarId ?? this.calendarId,
        title: title ?? this.title,
        start: start ?? this.start,
        end: end ?? this.end,
        location: location ?? this.location,
        notes: notes ?? this.notes,
        attendees: attendees ?? this.attendees,
        isFocusBlock: isFocusBlock ?? this.isFocusBlock,
        createdAt: createdAt ?? this.createdAt,
      );

  factory Event.fromJson(Map<String, dynamic> json) => Event(
        id: json['id'] as String,
        calendarId: json['calendarId'] as String,
        title: json['title'] as String,
        start: DateTime.parse(json['start'] as String),
        end: DateTime.parse(json['end'] as String),
        location: json['location'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        attendees: (json['attendees'] as List<dynamic>? ?? const <dynamic>[])
            .map((dynamic e) => e.toString())
            .toList(),
        isFocusBlock: json['isFocusBlock'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'calendarId': calendarId,
        'title': title,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'location': location,
        'notes': notes,
        'attendees': attendees,
        'isFocusBlock': isFocusBlock,
        'createdAt': createdAt.toIso8601String(),
      };
}
