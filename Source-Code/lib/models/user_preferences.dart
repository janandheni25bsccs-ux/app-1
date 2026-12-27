import 'package:material_ui/material_ui.dart';

/// Scheduling preferences used for suggestions and automatic focus blocks.
class UserPreferences {
  const UserPreferences({
    this.displayName = 'Alex Morgan',
    this.workdayStartHour = 9,
    this.workdayEndHour = 17,
    this.preferredMeetingMinutes = 30,
    this.bufferMinutes = 10,
    this.focusBlockMinutesPerDay = 90,
    this.focusPreferredWindow = 'Morning',
    this.slotPreference = 'Balanced',
    this.themeMode = ThemeMode.system,
    this.onboardingComplete = false,
  });

  final String displayName;
  final int workdayStartHour;
  final int workdayEndHour;
  final int preferredMeetingMinutes;
  final int bufferMinutes;
  final int focusBlockMinutesPerDay;
  final String focusPreferredWindow; // Morning | Afternoon | Any
  final String slotPreference; // Balanced | Morning | Afternoon | Back-to-back
  final ThemeMode themeMode;
  final bool onboardingComplete;

  UserPreferences copyWith({
    String? displayName,
    int? workdayStartHour,
    int? workdayEndHour,
    int? preferredMeetingMinutes,
    int? bufferMinutes,
    int? focusBlockMinutesPerDay,
    String? focusPreferredWindow,
    String? slotPreference,
    ThemeMode? themeMode,
    bool? onboardingComplete,
  }) =>
      UserPreferences(
        displayName: displayName ?? this.displayName,
        workdayStartHour: workdayStartHour ?? this.workdayStartHour,
        workdayEndHour: workdayEndHour ?? this.workdayEndHour,
        preferredMeetingMinutes:
            preferredMeetingMinutes ?? this.preferredMeetingMinutes,
        bufferMinutes: bufferMinutes ?? this.bufferMinutes,
        focusBlockMinutesPerDay:
            focusBlockMinutesPerDay ?? this.focusBlockMinutesPerDay,
        focusPreferredWindow: focusPreferredWindow ?? this.focusPreferredWindow,
        slotPreference: slotPreference ?? this.slotPreference,
        themeMode: themeMode ?? this.themeMode,
        onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      );

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      UserPreferences(
        displayName: json['displayName'] as String? ?? 'Alex Morgan',
        workdayStartHour: json['workdayStartHour'] as int? ?? 9,
        workdayEndHour: json['workdayEndHour'] as int? ?? 17,
        preferredMeetingMinutes:
            json['preferredMeetingMinutes'] as int? ?? 30,
        bufferMinutes: json['bufferMinutes'] as int? ?? 10,
        focusBlockMinutesPerDay:
            json['focusBlockMinutesPerDay'] as int? ?? 90,
        focusPreferredWindow:
            json['focusPreferredWindow'] as String? ?? 'Morning',
        slotPreference: json['slotPreference'] as String? ?? 'Balanced',
        themeMode: ThemeMode.values.firstWhere(
          (ThemeMode mode) => mode.name == json['themeMode'],
          orElse: () => ThemeMode.system,
        ),
        onboardingComplete: json['onboardingComplete'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'displayName': displayName,
        'workdayStartHour': workdayStartHour,
        'workdayEndHour': workdayEndHour,
        'preferredMeetingMinutes': preferredMeetingMinutes,
        'bufferMinutes': bufferMinutes,
        'focusBlockMinutesPerDay': focusBlockMinutesPerDay,
        'focusPreferredWindow': focusPreferredWindow,
        'slotPreference': slotPreference,
        'themeMode': themeMode.name,
        'onboardingComplete': onboardingComplete,
      };
}
