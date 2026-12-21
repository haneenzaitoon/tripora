import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/navigation_provider.dart';
import '../theme.dart';
import '../utils/responsive.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'planned_trips_screen.dart';
import 'profile_screens.dart';

class _TabInfo {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const _TabInfo(this.icon, this.selectedIcon, this.label);
}

/// Main screen: bottom navigation bar (side rail on wide screens) that hosts
/// Home, Explore, My Trips, Favorites and Profile.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const _tabs = [
    _TabInfo(Icons.home_outlined, Icons.home_rounded, 'Home'),
    _TabInfo(Icons.explore_outlined, Icons.explore_rounded, 'Explore'),
    _TabInfo(Icons.luggage_outlined, Icons.luggage_rounded, 'Trips'),
    _TabInfo(Icons.favorite_border_rounded, Icons.favorite_rounded, 'Favorites'),
    _TabInfo(Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
  ];

  // Tabs are built lazily the first time they are opened, then kept alive
  // by the IndexedStack so scroll position and loaded data are preserved.
  final Set<int> _visited = {0};

  @override
  void initState() {
    super.initState();
    context.read<NavigationProvider>().reset();
  }

  Widget _page(int index) {
    switch (NavTab.values[index]) {
      case NavTab.home:
        return const HomeScreen();
      case NavTab.explore:
        return const ExploreScreen();
      case NavTab.trips:
        return const PlannedTripsScreen();
      case NavTab.favorites:
        return const FavoritesScreen();
      case NavTab.profile:
        return const ProfileScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();
    final index = nav.index;
    _visited.add(index);

    final stackedPages = IndexedStack(
      index: index,
      children: [
        for (var i = 0; i < _tabs.length; i++)
          _TabPage(
            active: i == index,
            child: _visited.contains(i) ? _page(i) : const SizedBox.shrink(),
          ),
      ],
    );

    // Back button: first go back to Home, only then leave the app.
    return PopScope(
      canPop: index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) nav.setIndex(0);
      },
      child: Responsive.isWide(context)
          ? Scaffold(
              body: Row(
                children: [
                  _buildRail(nav),
                  const VerticalDivider(
                      width: 2.5, thickness: 2.5, color: AppTheme.ink),
                  Expanded(child: stackedPages),
                ],
              ),
            )
          : Scaffold(
              body: stackedPages,
              bottomNavigationBar: _buildBottomBar(nav),
            ),
    );
  }

  Widget _buildBottomBar(NavigationProvider nav) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.ink, width: 2.5)),
      ),
      child: NavigationBar(
        selectedIndex: nav.index,
        onDestinationSelected: nav.setIndex,
        destinations: [
          for (final t in _tabs)
            NavigationDestination(
              icon: Icon(t.icon),
              selectedIcon: Icon(t.selectedIcon),
              label: t.label,
              tooltip: t.label,
            ),
        ],
      ),
    );
  }

  Widget _buildRail(NavigationProvider nav) {
    return NavigationRail(
      selectedIndex: nav.index,
      onDestinationSelected: nav.setIndex,
      labelType: NavigationRailLabelType.all,
      destinations: [
        for (final t in _tabs)
          NavigationRailDestination(
            icon: Icon(t.icon),
            selectedIcon: Icon(t.selectedIcon),
            label: Text(t.label),
          ),
      ],
    );
  }
}

/// Fades a tab in each time it becomes the active one.
class _TabPage extends StatelessWidget {
  final bool active;
  final Widget child;

  const _TabPage({required this.active, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: active ? 1 : 0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      child: child,
    );
  }
}