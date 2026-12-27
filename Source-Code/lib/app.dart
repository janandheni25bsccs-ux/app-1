import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'navigation/app_router.dart';
import 'state/app_state.dart';

/// Root widget configuring Material 3 theming and app state scope.
class CalendarCraftApp extends StatelessWidget {
  const CalendarCraftApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'CalendarCraft',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: state.themeMode,
        initialRoute: _initialRoute(),
        onGenerateInitialRoutes: (String initialRoute) {
          final Route<dynamic>? deepLink = AppShell.onGenerateRoute(
            RouteSettings(name: initialRoute),
          );
          if (deepLink != null) return <Route<dynamic>>[deepLink];
          return <Route<dynamic>>[
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: '/'),
              builder: (_) => const AppShell(),
            ),
          ];
        },
        onGenerateRoute: AppShell.onGenerateRoute,
      ),
    );
  }

  /// Honors deep links such as `/event/new?start=...` on web.
  static String _initialRoute() {
    final Uri base = Uri.base;
    if (base.path.startsWith('/event/new') ||
        base.path.startsWith('/booking/') ||
        base.path == '/preferences') {
      return base.path + (base.hasQuery ? '?${base.query}' : '');
    }
    return '/';
  }
}
