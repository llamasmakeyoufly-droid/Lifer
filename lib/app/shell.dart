import 'package:go_router/go_router.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

/// The tab shell: Life list · Tree · (＋ Add) · Profile.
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
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
          // The add button stays in the centre, with the tabs shared out on
          // either side of it. Nearby joins the right-hand side later.
          child: Row(
            children: [
              _half([
                _TabButton(
                  icon: Icons.checklist_rounded,
                  label: l10n.tabLifeList,
                  selected: currentIndex == 0,
                  onTap: () => onTab(0),
                ),
                _TabButton(
                  icon: Icons.account_tree_rounded,
                  label: l10n.tabTree,
                  selected: currentIndex == 1,
                  onTap: () => onTab(1),
                ),
              ]),
              _AddButton(label: l10n.addSighting, onTap: onAdd),
              _half([
                _TabButton(
                  icon: Icons.person_rounded,
                  label: l10n.tabProfile,
                  selected: currentIndex == 2,
                  onTap: () => onTab(2),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// One side of the tab bar: its tabs spaced evenly, each narrowing if the
/// screen is small.
Widget _half(List<Widget> tabs) => Expanded(
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [for (final tab in tabs) Flexible(child: tab)],
  ),
);

class _TabButton extends StatelessWidget {
  const new({required this.icon, required this.label, required this.selected, required this.onTap});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.accent : colors.ink3;
    // The tap handler sits inside the screen-reader item, so it can be pressed.
    return Semantics(
      container: true,
      selected: selected,
      button: true,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: ExcludeSemantics(
          child: SizedBox(
            width: 72,
            height: 52,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    height: 14 / 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: color,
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
        child: Material(
          color: colors.accent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: ExcludeSemantics(
              child: SizedBox.square(
                dimension: 56,
                child: Icon(Icons.add_rounded, color: colors.onAccent, size: 30),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
