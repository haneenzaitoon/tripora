import 'package:flutter/foundation.dart';

/// Tabs of the main screen, in the order they appear in the navigation bar.
enum NavTab { home, explore, trips, favorites, profile }

/// Shared navigation state: which tab of [MainScreen] is currently selected.
///
/// Any screen inside a tab can switch tabs without pushing a duplicate route:
///   context.read<NavigationProvider>().goTo(NavTab.explore);
class NavigationProvider extends ChangeNotifier {
  int _index = 0;

  int get index => _index;
  NavTab get tab => NavTab.values[_index];

  void goTo(NavTab tab) => setIndex(tab.index);

  void setIndex(int index) {
    if (index < 0 || index >= NavTab.values.length || index == _index) return;
    _index = index;
    notifyListeners();
  }

  /// Back to the Home tab without notifying (used when MainScreen is created,
  /// e.g. after logging in again).
  void reset() => _index = 0;
}