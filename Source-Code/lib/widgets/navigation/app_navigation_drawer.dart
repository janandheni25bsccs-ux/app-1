import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../state/app_state.dart';

/// Drawer navigation exposing all seven CalendarCraft destinations.
class AppNavigationDrawer extends StatelessWidget {
  const AppNavigationDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final AppState state = AppScope.stateOf(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    return NavigationDrawer(
      selectedIndex: state.selectedTab,
      onDestinationSelected: (int index) {
        Navigator.of(context).pop();
        state.setTab(index);
      },
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 20, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                AppConstants.appName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.primary,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                state.preferences.displayName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        for (int i = 0; i < AppConstants.navLabels.length; i++)
          NavigationDrawerDestination(
            icon: Icon(AppConstants.navIcons[i]),
            selectedIcon: Icon(AppConstants.navIcons[i]),
            label: Text(AppConstants.navLabels[i]),
          ),
      ],
    );
  }
}
