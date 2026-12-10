import 'package:go_router/go_router.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// The tab shell: Home, Tree, Add and Profile.
///
/// "Nearby" joins the bar with local packs in milestone 2.
class AppShell extends StatelessWidget {
  const new({required this.shell, super.key});

  final StatefulNavigationShell shell;

  void _goBranch(int index) {
    // Tapping the current tab returns it to its first screen.
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      bottomNavigationBar: LiferTabBar(
        currentIndex: shell.currentIndex,
        onTab: _goBranch,
        onAdd: () => context.push('/add'),
      ),
    );
  }
}

class LiferTabBar extends StatelessWidget {
  const new({required this.currentIndex, required this.onTab, required this.onAdd, super.key});

  final int currentIndex;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.paper2,
        border: Border(top: BorderSide(color: colors.rule)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          // Equal columns, so the gaps match. With Nearby as a fifth, the
          // add button lands in the middle.
          child: Row(
            children: [
              for (final item in [
                _TabButton(
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home,
                  label: l10n.tabHome,
                  selected: currentIndex == 0,
                  onTap: () => onTab(0),
                ),
                _TabButton(
                  icon: Icons.account_tree_outlined,
                  selectedIcon: Icons.account_tree,
                  label: l10n.tabTree,
                  selected: currentIndex == 1,
                  onTap: () => onTab(1),
                ),
                _AddButton(label: l10n.addSighting, onTap: onAdd),
                _TabButton(
                  icon: Icons.person_outline,
                  selectedIcon: Icons.person,
                  label: l10n.tabProfile,
                  selected: currentIndex == 2,
                  onTap: () => onTab(2),
                ),
              ])
                Expanded(child: Center(heightFactor: 1, child: item)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A tab: the selected one in ink, with a short green mark along the top
/// edge like an index tab; the others muted.
class _TabButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedIcon,
  });

  final IconData icon;
  final IconData? selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.ink : colors.muted;
    // The tap handler sits inside the screen-reader item, so it can be pressed.
    return Semantics(
      container: true,
      selected: selected,
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        child: ExcludeSemantics(
          child: SizedBox(
            width: 76,
            height: 60,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: Motion.of(context, Motion.short),
                  curve: Motion.easeOut,
                  width: selected ? 28 : 0,
                  height: 2,
                  color: colors.accent,
                ),
                const SizedBox(height: 8),
                Icon(selected ? (selectedIcon ?? icon) : icon, color: color, size: 24),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The add button: a green key in the bar, labelled like the tabs beside it.
class _AddButton extends StatelessWidget {
  const new({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        container: true,
        button: true,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Radii.box),
          child: ExcludeSemantics(
            child: SizedBox(
              width: 76,
              height: 60,
              // Laid out like a tab, so that the labels share a baseline and
              // the green key ends level with the icons.
              child: Column(
                children: [
                  const SizedBox(height: 2),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.accent,
                      borderRadius: BorderRadius.circular(Radii.box),
                    ),
                    child: SizedBox(
                      width: 48,
                      height: 32,
                      child: Icon(Icons.add, color: colors.onAccent, size: 24),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Add',
                    style: context.textStyles.labelSmall?.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
