import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/domain/kingdom.dart';
import 'package:material_ui/material_ui.dart';

/// A round button on a surface, as used over photos and in headers: a
/// 44 px circle inside a 48 px touch target.
class CircleIconButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    super.key,
    this.size = 44,
  });

  final IconData icon;

  /// Read by screen readers and shown as a tooltip.
  final String label;
  final VoidCallback? onPressed;

  /// The circle's diameter.
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon, size: 22),
      style: IconButton.styleFrom(
        backgroundColor: colors.surface,
        foregroundColor: colors.ink,
        fixedSize: Size.square(size),
        minimumSize: Size.square(size),
        padding: EdgeInsets.zero,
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

/// A white card with the standard radius and padding.
class SurfaceCard extends StatelessWidget {
  const new({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(Insets.md),
    this.radius = Radii.card,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    // A Material, not a coloured box, so taps on rows inside ripple visibly.
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Rows in a card, with dividers between them.
class CardList extends StatelessWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(Radii.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: Insets.md, endIndent: Insets.md),
            child,
          ],
        ],
      ),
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
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: context.textStyles.titleLarge)),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
            child: Text(action!),
          ),
      ],
    );
  }
}

/// Small capitals above a group of controls: "NEAR YOU", "RECORDED BY".
class Overline extends StatelessWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: context.textStyles.overline.copyWith(
          color: context.colors.ink2,
          fontSize: 13,
          height: 18 / 13,
        ),
      ),
    );
  }
}

/// The share of species in each kingdom, as one rounded bar.
class KingdomBar extends StatelessWidget {
  const new({required this.counts, super.key, this.height = 10});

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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: segments.isEmpty
              ? ColoredBox(color: colors.divider)
              : Row(
                  // Childless boxes are as small as they're allowed to be.
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < segments.length; i++) ...[
                      if (i > 0) SizedBox(width: 2, child: ColoredBox(color: colors.surface)),
                      Expanded(
                        flex: segments[i].$2,
                        child: ColoredBox(color: colors.kingdom(segments[i].$1)),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

/// A thin bar for how much of a whole you have, such as species seen out of
/// a group's total. Decorative: say the numbers in text as well.
///
/// Any share above nothing shows at least a dot, so that one species out of
/// a million still registers.
class ProgressTrack extends StatelessWidget {
  const new({required this.value, super.key, this.height = 4});

  /// From 0 to 1.
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: ColoredBox(
            color: colors.divider,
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
      ),
    );
  }
}

/// A friendly message for an empty or failed screen, with an optional action.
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
            Icon(icon, size: 40, color: colors.ink3),
            const SizedBox(height: Insets.sm),
          ],
          Text(title, style: text.titleLarge, textAlign: TextAlign.center),
          if (message != null) ...[
            const SizedBox(height: Insets.xs),
            Text(
              message!,
              style: text.bodyMedium?.copyWith(color: colors.ink2),
              textAlign: TextAlign.center,
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: Insets.md),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

/// A screen header: back (or close) button and title, as in the mockups.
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
      height: Insets.touch,
      child: Row(
        children: [
          CircleIconButton(
            icon: close ? Icons.close_rounded : Icons.arrow_back_rounded,
            label: close ? 'Close' : 'Back',
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 10),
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
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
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
