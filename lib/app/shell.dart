import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// The tab shell: Home, Tree and Profile in a Material navigation bar, or
/// in a rail at the side on a wide screen, and one button to log a
/// sighting: floating on Home and Tree, or at the head of the rail.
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
    final wide = !LogSightingButton.floats(context);
    void log() => unawaited(context.push(Routes.add));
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
                // Material's place for a rail's main action, on every tab.
                leading: Padding(
                  padding: const EdgeInsets.only(top: Insets.xs, bottom: Insets.md),
                  child: LogSightingButton(onPressed: log, inRail: true),
                ),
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
      floatingActionButton: wide || shell.currentIndex == _profile
          ? null
          : LogSightingButton(onPressed: log),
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

/// The app's one main action in Explorer orange: an extended floating
/// action button over the screen, or a flat one at the head of the rail.
class LogSightingButton extends StatelessWidget {
  const new({required this.onPressed, super.key, this.inRail = false});

  final VoidCallback onPressed;

  /// Sits in the navigation rail, flat and without its label.
  final bool inRail;

  /// Its height, and the gap Material keeps below it, so that screens can
  /// keep their own content clear of it.
  static const double height = 56;
  static const double margin = 16;

  /// The room to leave at the end of a screen it floats over.
  static const double clearance = height + margin * 2;

  /// Whether it floats over the screens, as it does below 600 dp. From
  /// there up it sits in the rail, clear of them.
  static bool floats(BuildContext context) => MediaQuery.sizeOf(context).width < Insets.railFrom;

  /// The room to leave at the end of a screen: clear of the button where
  /// it floats, and an ordinary margin where it does not.
  static double clearanceOf(BuildContext context) => floats(context) ? clearance : Insets.xl;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.addSighting;
    if (inRail) {
      return FloatingActionButton(
        onPressed: onPressed,
        tooltip: label,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        child: const Icon(Icons.add),
      );
    }
    // Its label says what it does, so it needs no tooltip.
    return FloatingActionButton.extended(
      onPressed: onPressed,
      icon: const Icon(Icons.add),
      label: Text(label),
    );
  }
}
