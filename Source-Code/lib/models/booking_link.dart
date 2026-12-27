/// A shareable booking link allowing others to pick an available slot.
class BookingLink {
  const BookingLink({
    required this.id,
    required this.slug,
    required this.title,
    required this.durationMinutes,
    required this.availableWindowStartHour,
    required this.availableWindowEndHour,
    required this.isActive,
    required this.createdAt,
  });

  final String id;
  final String slug;
  final String title;
  final int durationMinutes;
  final int availableWindowStartHour;
  final int availableWindowEndHour;
  final bool isActive;
  final DateTime createdAt;

  String get displayUrl => 'calendarcraft.app/book/$slug';

  BookingLink copyWith({
    String? id,
    String? slug,
    String? title,
    int? durationMinutes,
    int? availableWindowStartHour,
    int? availableWindowEndHour,
    bool? isActive,
    DateTime? createdAt,
  }) =>
      BookingLink(
        id: id ?? this.id,
        slug: slug ?? this.slug,
        title: title ?? this.title,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        availableWindowStartHour:
            availableWindowStartHour ?? this.availableWindowStartHour,
        availableWindowEndHour:
            availableWindowEndHour ?? this.availableWindowEndHour,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt ?? this.createdAt,
      );

  factory BookingLink.fromJson(Map<String, dynamic> json) => BookingLink(
        id: json['id'] as String,
        slug: json['slug'] as String,
        title: json['title'] as String,
        durationMinutes: json['durationMinutes'] as int? ?? 30,
        availableWindowStartHour:
            json['availableWindowStartHour'] as int? ?? 9,
        availableWindowEndHour: json['availableWindowEndHour'] as int? ?? 17,
        isActive: json['isActive'] as bool? ?? true,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'slug': slug,
        'title': title,
        'durationMinutes': durationMinutes,
        'availableWindowStartHour': availableWindowStartHour,
        'availableWindowEndHour': availableWindowEndHour,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
      };
}
