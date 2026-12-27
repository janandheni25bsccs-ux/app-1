import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../screens/booking/booking_link_screen.dart';
import '../screens/booking/booking_preview_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/find_slot/find_slot_screen.dart';
import '../screens/focus/focus_blocks_screen.dart';
import '../screens/home/unified_calendar_screen.dart';
import '../screens/meeting/schedule_meeting_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/event/event_editor_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../state/app_state.dart';

/// App shell hosting the seven top-level destinations. Each screen exposes
/// the shared navigation drawer from its app bar.
class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static const List<Widget> _screens = <Widget>[
    DashboardScreen(),
    UnifiedCalendarScreen(),
    ScheduleMeetingScreen(),
    FindSlotScreen(),
    FocusBlocksScreen(),
    BookingLinkScreen(),
    SettingsScreen(),
  ];

  /// Generates routes for pushed screens (e.g. booking previews).
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final String? name = settings.name;
    if (name != null && name.startsWith('/event/new')) {
      final Uri uri = Uri.parse(name);
      final DateTime? start =
          DateTime.tryParse(uri.queryParameters['start'] ?? '');
      final int? duration = int.tryParse(uri.queryParameters['duration'] ?? '');
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => EventEditorScreen(
          initialStart: start,
          initialDurationMinutes: duration,
        ),
      );
    }
    if (name == '/preferences') {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const OnboardingScreen(),
      );
    }
    if (name != null && name.startsWith('/booking/')) {
      final String slug = name.substring('/booking/'.length);
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => BookingPreviewScreen(slug: slug),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) => Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: AppConstants.maxContentWidth,
                maxHeight: constraints.maxHeight,
              ),
              child: IndexedStack(
                index: state.selectedTab,
                children: _screens,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
