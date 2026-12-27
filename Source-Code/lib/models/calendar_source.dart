/// A user-managed calendar source merged into the unified view.
class CalendarSource {
  const CalendarSource({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.enabled,
    required this.type,
  });

  final String id;
  final String name;
  final String colorHex;
  final bool enabled;
  final String type; // work | personal | team | other

  CalendarSource copyWith({
    String? id,
    String? name,
    String? colorHex,
    bool? enabled,
    String? type,
  }) =>
      CalendarSource(
        id: id ?? this.id,
        name: name ?? this.name,
        colorHex: colorHex ?? this.colorHex,
        enabled: enabled ?? this.enabled,
        type: type ?? this.type,
      );

  factory CalendarSource.fromJson(Map<String, dynamic> json) => CalendarSource(
        id: json['id'] as String,
        name: json['name'] as String,
        colorHex: json['colorHex'] as String,
        enabled: json['enabled'] as bool? ?? true,
        type: json['type'] as String? ?? 'other',
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'colorHex': colorHex,
        'enabled': enabled,
        'type': type,
      };
}
