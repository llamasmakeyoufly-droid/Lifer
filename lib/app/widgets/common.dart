import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/domain/kingdom.dart';
import 'package:material_ui/material_ui.dart';

/// An icon button for headers. Plain on the page; over a photograph it sits
/// on a paper disc so it stays legible whatever the picture.
class HeaderIconButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
    this.overPhoto = false,
  });

  final IconData icon;

  /// Read by screen readers and shown as a tooltip.
  final String label;
  final VoidCallback? onPressed;

  /// Puts the icon on a disc, for buttons laid over a photograph.
  final bool overPhoto;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon, size: 24),
      style: IconButton.styleFrom(
        backgroundColor: overPhoto ? colors.paper.withValues(alpha: 0.92) : null,
        foregroundColor: colors.ink,
        fixedSize: overPhoto ? const Size.square(40) : null,
        minimumSize: overPhoto ? const Size.square(40) : null,
        padding: overPhoto ? EdgeInsets.zero : null,
        shape: overPhoto ? const CircleBorder() : null,
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}

/// Something to tap that screen readers treat as one button: the text
/// inside read together (or [label] instead), and pressable.
///
/// Use it rather than an [InkWell] with its own [Semantics]: a tap handler
/// beneath a [Semantics] that excludes its children cannot be pressed by a
/// screen reader, and one beside a label lands on a different item.
class PressableSurface extends StatelessWidget {
  const new({
    required this.onTap,
    required this.child,
    super.key,
    this.label,
    this.color = Colors.transparent,
    this.radius = 0,
  });

  final VoidCallback? onTap;
  final Widget child;

  /// Read instead of the text inside.
  final String? label;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          clipBehavior: radius > 0 ? Clip.antiAlias : Clip.none,
          child: InkWell(
            onTap: onTap,
            child: label == null ? child : ExcludeSemantics(child: child),
          ),
        ),
      ),
    );
  }
}

/// A recessed panel in the second neutral, for a note or a small group of
/// facts that belong together. Never put one inside another.
class Well extends StatelessWidget {
  const new({required this.child, super.key, this.padding = const EdgeInsets.all(Insets.md)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    // A Material, not a coloured box, so taps on rows inside show.
    return Material(
      color: context.colors.paper2,
      borderRadius: BorderRadius.circular(Radii.box),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Rows on the page with a hairline between each, like a ruled register.
///
/// Lay it edge to edge: rows bring their own screen margin, and the rules
/// line up with it.
class RuledList extends StatelessWidget {
  const new({required this.children, super.key, this.top = false, this.bottom = false});

  final List<Widget> children;

  /// Whether to draw a rule above the first row and below the last.
  final bool top;
  final bool bottom;

  @override
  Widget build(BuildContext context) {
    const rule = Divider(indent: Insets.screen, endIndent: Insets.screen);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (top && children.isNotEmpty) rule,
        for (final (i, child) in children.indexed) ...[if (i > 0) rule, child],
        if (bottom && children.isNotEmpty) rule,
      ],
    );
  }
}

/// A section title with an optional link on the right.
class SectionHeader extends StatelessWidget {
  const new(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: context.textStyles.titleLarge)),
        ),
        if (action case final action?) InlineLink(label: action, onPressed: onAction),
      ],
    );
  }
}

/// A text link set flush with the column it sits in: no side padding, so its
/// first letter lines up with the text above, and a full-height touch target.
class InlineLink extends StatelessWidget {
  const new({required this.label, required this.onPressed, super.key, this.icon});

  final String label;
  final VoidCallback? onPressed;

  /// Drawn before the label, such as a location pin or a spinner.
  final Widget? icon;

  static final ButtonStyle _flush = TextButton.styleFrom(
    padding: EdgeInsets.zero,
    minimumSize: const Size(0, Insets.touch),
    tapTargetSize: MaterialTapTargetSize.padded,
  );

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return icon == null
        ? TextButton(style: _flush, onPressed: onPressed, child: Text(label))
        : TextButton.icon(style: _flush, onPressed: onPressed, icon: icon, label: Text(label));
  }
}

/// A label over a group of controls, such as "Near you" or "Recorded by":
/// the body face a step smaller, in sentence case.
class GroupLabel extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: context.textStyles.labelMedium?.copyWith(color: context.colors.muted),
      ),
    );
  }
}

/// The share of species in each kingdom, as one flat bar of plate colours.
class KingdomBar extends StatelessWidget {
  const new({required this.counts, super.key, this.height = 6});

  final Map<Kingdom, int> counts;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final segments = [
      for (final kingdom in Kingdom.values)
        if ((counts[kingdom] ?? 0) > 0) (kingdom, counts[kingdom]!),
    ];
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: segments.isEmpty
            ? ColoredBox(color: colors.rule)
            : Row(
                // Childless boxes are as small as they're allowed to be.
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < segments.length; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(
                      flex: segments[i].$2,
                      child: ColoredBox(color: colors.kingdom(segments[i].$1)),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

/// A thin bar for how much of a whole you have, such as species seen out of
/// a group's total. Decorative: say the numbers in text as well.
///
/// Any share above nothing shows at least a sliver, so that one species out
/// of a million still registers.
class ProgressTrack extends StatelessWidget {
  const new({required this.value, super.key, this.height = 3});

  /// From 0 to 1.
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: ColoredBox(
          color: colors.rule,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final share = value.clamp(0.0, 1.0) * constraints.maxWidth;
              return Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: value > 0 ? share.clamp(height, constraints.maxWidth) : 0,
                  height: height,
                  child: ColoredBox(color: colors.accent),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// A message for an empty or failed screen, with an optional action.
class MessageView extends StatelessWidget {
  const new({
    required this.title,
    super.key,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.all(Insets.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 28, color: colors.muted),
            const SizedBox(height: Insets.sm),
          ],
          Text(title, style: text.titleLarge, textAlign: TextAlign.center),
          if (message != null) ...[
            const SizedBox(height: Insets.xs),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Text(
                message!,
                style: text.bodyMedium?.copyWith(color: colors.muted),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: Insets.lg),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// A screen header: back (or close) button and title.
class ScreenHeader extends StatelessWidget {
  const new({
    required this.title,
    super.key,
    this.close = false,
    this.onBack,
    this.actions = const [],
  });

  final String title;

  /// Shows a close (×) button instead of back, for full-screen flows.
  final bool close;
  final VoidCallback? onBack;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          _BackButton(
            icon: close ? Icons.close : Icons.arrow_back,
            label: close ? 'Close' : 'Back',
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: Insets.xs),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: context.textStyles.headlineSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// Back or close, with its glyph on the screen margin and the touch target
/// reaching in from there.
class _BackButton extends StatelessWidget {
  const new({required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(Radii.box),
          child: SizedBox.square(
            dimension: Insets.touch,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Icon(icon, size: 24, color: context.colors.ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// A screen's main action, pinned above the system bar so it stays in reach
/// however far the page scrolls. Use it as a [Scaffold.bottomNavigationBar].
class BottomActionBar extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.paper,
        border: Border(top: BorderSide(color: colors.rule)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.sm, Insets.screen, Insets.sm),
          child: child,
        ),
      ),
    );
  }
}
