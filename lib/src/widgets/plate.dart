import 'package:flutter/material.dart';
import 'package:horizont/horizont.dart';

import '../theme.dart';

/// The floating plate: the surface, a little see-through, with one quiet
/// outline and a shadow that lifts it off the world behind.
///
/// This is where Spielwerk leaves Horizont ("lines, not shadows; nothing
/// floats"): a plate over a moving picture needs the lift to stay readable.
/// Inside menus that stand on their own ground, use Horizont's surfaces.
///
/// No blur behind it: a backdrop filter recomputes with every frame of the
/// world and costs battery for a difference nobody sees at 94 % fill.
class SwPlate extends StatelessWidget {
  /// Creates a plate.
  const SwPlate({
    required this.child,
    this.padding = const EdgeInsets.all(HzSpace.s12),
    this.radius = SwRadius.plate,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  /// What the plate carries.
  final Widget child;

  /// Space between the outline and [child].
  final EdgeInsetsGeometry padding;

  /// Corner radius; [SwRadius.stage] for the one plate that carries a menu.
  final double radius;

  /// Makes the whole plate one button.
  final VoidCallback? onTap;

  /// Name of the button for screen readers when [onTap] is set and [child]
  /// carries no text.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final sw = SwTheme.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: sw.plateEdge),
    );
    final body = Material(
      color: sw.plate,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );
    return Semantics(
      button: onTap != null ? true : null,
      label: semanticLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: sw.lift,
        ),
        child: body,
      ),
    );
  }
}

/// A value on the HUD: a sign, a number, nothing else. A pill, so a row of
/// them reads as loose counters, not as a table.
class SwPill extends StatelessWidget {
  /// Creates a pill.
  const SwPill({
    required this.icon,
    required this.text,
    required this.semanticLabel,
    this.color,
    this.onTap,
    super.key,
  });

  /// The sign in front of the value.
  final IconData icon;

  /// The value, already formatted.
  final String text;

  /// What a screen reader says instead of sign and value ("120 Taler").
  final String semanticLabel;

  /// Colour of the sign; the text colour by default.
  final Color? color;

  /// Opens the detail behind the value.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hz = HorizontTheme.of(context);
    return Semantics(
      label: semanticLabel,
      button: onTap != null ? true : null,
      child: ExcludeSemantics(
        child: SwPlate(
          radius: 999,
          onTap: onTap,
          padding: const EdgeInsets.symmetric(
            horizontal: HzSpace.s12,
            vertical: HzSpace.s8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: color ?? hz.colors.text),
              const SizedBox(width: 6),
              Text(
                text,
                maxLines: 1,
                style: hz.data.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of values in one pill, for where a phone has no room for a pill
/// each. Values are separated by a hairline.
class SwPillRow extends StatelessWidget {
  /// Creates the row.
  const SwPillRow({required this.children, super.key});

  /// The values, each usually an [SwValue].
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final line = HorizontTheme.of(context).colors.line;
    return SwPlate(
      radius: 999,
      padding: const EdgeInsets.symmetric(
        horizontal: HzSpace.s12,
        vertical: HzSpace.s8,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 16,
                margin: const EdgeInsets.symmetric(horizontal: HzSpace.s8),
                color: line,
              ),
            Flexible(child: child),
          ],
        ],
      ),
    );
  }
}

/// A sign and a number without a plate of its own, for an [SwPillRow] or
/// the inside of a larger plate.
class SwValue extends StatelessWidget {
  /// Creates a value.
  const SwValue({
    required this.icon,
    required this.text,
    required this.semanticLabel,
    this.color,
    super.key,
  });

  /// The sign in front of the value.
  final IconData icon;

  /// The value, already formatted.
  final String text;

  /// What a screen reader says instead of sign and value.
  final String semanticLabel;

  /// Colour of the sign; the text colour by default.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final hz = HorizontTheme.of(context);
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color ?? hz.colors.text),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: hz.data.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A round button on the HUD: pause, menu, speed, camera. One sign, 44
/// points, on a plate of its own.
class SwRoundButton extends StatelessWidget {
  /// Creates a round button.
  const SwRoundButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  /// The sign.
  final IconData icon;

  /// Name for screen readers and the tooltip.
  final String label;

  /// What the button does; `null` disables it.
  final VoidCallback? onTap;

  /// Whether the state the button stands for is on (sound, fast forward).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final sw = SwTheme.of(context);
    final c = HorizontTheme.of(context).colors;
    final fg = onTap == null
        ? c.textFaint
        : selected
        ? c.accentText
        : c.text;
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: DecoratedBox(
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: sw.lift),
          child: Material(
            color: selected ? c.accentTint : sw.plate,
            shape: CircleBorder(side: BorderSide(color: sw.plateEdge)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox.square(
                dimension: SwSize.round,
                child: ExcludeSemantics(child: Icon(icon, size: 24, color: fg)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A short message over the round that goes away by itself: the inverse of
/// the ground, so it never reads as part of the HUD.
class SwToast extends StatelessWidget {
  /// Creates a toast.
  const SwToast({required this.text, this.icon, super.key});

  /// The message, one sentence.
  final String text;

  /// A sign in front of it.
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final sw = SwTheme.of(context);
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: sw.toast,
          borderRadius: BorderRadius.circular(999),
          boxShadow: sw.lift,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: HzSpace.s16,
            vertical: 10,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: sw.toastSign),
                const SizedBox(width: HzSpace.s8),
              ],
              Flexible(
                child: Text(
                  text,
                  style: horizontTextStyle(
                    HzType.label,
                    sw.onToast,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
