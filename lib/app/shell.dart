import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// The tab shell: Home, Tree, Lists and Profile in a Material navigation
/// bar, or in a rail at the side on a wide screen, and one button to log a
/// sighting alongside the tabs so it never covers a record.
class AppShell extends StatelessWidget {
  const new({required this.shell, super.key});

  final StatefulNavigationShell shell;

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
      (icon: Icons.fact_check_outlined, selected: Icons.fact_check, label: l10n.tabLists),
      (icon: Icons.person_outline, selected: Icons.person, label: l10n.tabProfile),
    ];
    final wide = MediaQuery.sizeOf(context).width >= Insets.railFrom;
    void log() => unawaited(context.push(Routes.add));
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // The same tree at any width, so the tabs keep their place when the
    // screen turns.
    return Scaffold(
      body: Row(
        children: [
          if (wide)
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(border: BorderDirectional(end: rule)),
              child: NavigationRail(
                scrollable: true,
                // Material's place for a rail's main action, on every tab.
                leading: Padding(
                  padding: const EdgeInsets.only(top: Insets.xs, bottom: Insets.md),
                  child: _LogButton(onPressed: log, compact: true),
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
      bottomNavigationBar: wide
          ? null
          : DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(border: Border(top: rule)),
              child: SafeArea(
                top: false,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // Keep each tab about 64 dp wide beside the extended
                    // log action, which collapses to its labelled icon on
                    // phones and with enlarged text.
                    final compact =
                        constraints.maxWidth < _extendedLogWidth + tabs.length * 64 ||
                        MediaQuery.textScalerOf(context).scale(15) > 18;
                    return Row(
                      children: [
                        Expanded(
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
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: Insets.xs,
                            end: Insets.md,
                          ),
                          child: _LogButton(onPressed: log, compact: compact),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
    );
  }
}

/// The extended log action and its margins, at the standard text size.
const _extendedLogWidth = 170.0;

class _LogButton extends StatelessWidget {
  const new({required this.onPressed, required this.compact});

  final VoidCallback onPressed;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.addSighting;
    if (compact) {
      return IconButton.filled(
        tooltip: label,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          foregroundColor: context.colors.onAction,
          backgroundColor: context.colors.action,
        ),
        icon: const Icon(Icons.add),
      );
    }
    return FilledButton.icon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: Insets.md),
        shape: const StadiumBorder(),
      ),
      icon: const Icon(Icons.add, size: 20),
      label: Text(label),
    );
  }
}
