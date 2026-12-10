import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// The tab shell: Home, Tree and Profile in a Material navigation bar, or
/// in a rail at the side on a wide screen, and one button to log a
/// sighting on Home and Tree.
///
/// "Nearby" joins the tabs with local packs in milestone 2.
class AppShell extends StatelessWidget {
  const new({required this.shell, super.key});

  final StatefulNavigationShell shell;

  /// The branch with no Log sighting button: Profile.
  static const int _profile = 2;

  void _goBranch(int index) {
    // Tapping the current tab returns it to its first screen.
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rule = BorderSide(color: context.colors.rule);
    final tabs = [
      (icon: Icons.home_outlined, selected: Icons.home, label: l10n.tabHome),
      (icon: Icons.account_tree_outlined, selected: Icons.account_tree, label: l10n.tabTree),
      (icon: Icons.person_outline, selected: Icons.person, label: l10n.tabProfile),
    ];
    final wide = MediaQuery.sizeOf(context).width >= Insets.railFrom;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // The same tree at any width, so the tabs keep their place when the
    // screen turns.
    return Scaffold(
      body: Row(
        children: [
          if (wide)
            DecoratedBox(
              decoration: BoxDecoration(border: BorderDirectional(end: rule)),
              child: NavigationRail(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _goBranch,
                destinations: [
                  for (final tab in tabs)
                    NavigationRailDestination(
                      icon: Icon(tab.icon),
                      selectedIcon: Icon(tab.selected),
                      label: Text(tab.label),
                    ),
                ],
              ),
            ),
          Expanded(
            // The rail keeps clear of the notch on its side.
            child: MediaQuery.removePadding(
              context: context,
              removeLeft: wide && !rtl,
              removeRight: wide && rtl,
              child: shell,
            ),
          ),
        ],
      ),
      floatingActionButton: shell.currentIndex == _profile
          ? null
          : LogSightingButton(onPressed: () => unawaited(context.push(Routes.add))),
      bottomNavigationBar: wide
          ? null
          : DecoratedBox(
              decoration: BoxDecoration(border: Border(top: rule)),
              child: NavigationBar(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: _goBranch,
                destinations: [
                  for (final tab in tabs)
                    NavigationDestination(
                      icon: Icon(tab.icon),
                      selectedIcon: Icon(tab.selected),
                      label: tab.label,
                    ),
                ],
              ),
            ),
    );
  }
}

/// The app's one main action, an extended floating action button in
/// Explorer orange.
class LogSightingButton extends StatelessWidget {
  const new({required this.onPressed, super.key});

  final VoidCallback onPressed;

  /// Its height, and the gap Material keeps below it, so that screens can
  /// keep their own content clear of it.
  static const double height = 56;
  static const double margin = 16;

  /// The room to leave at the end of a screen it floats over.
  static const double clearance = height + margin * 2;

  @override
  Widget build(BuildContext context) {
    // Its label says what it does, so it needs no tooltip.
    return FloatingActionButton.extended(
      onPressed: onPressed,
      icon: const Icon(Icons.add),
      label: Text(context.l10n.addSighting),
    );
  }
}
