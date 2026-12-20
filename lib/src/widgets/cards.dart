import 'package:flutter/material.dart';
import 'package:horizont/horizont.dart';

import '../theme.dart';

/// The one card of the menus, with the surface, edge and lift of [SwPlate]: a sign, a name, one line under it, and
/// sometimes a value at the end. Modes, save games, people nearby and the
/// answers of "who is playing?" all use it, so every menu of every game is
/// built from the same row.
class SwCard extends StatelessWidget {
  /// Creates a card.
  const SwCard({
    required this.title,
    this.leading,
    this.icon,
    this.subtitle,
    this.trailing,
    this.trailingText,
    this.onTap,
    this.selected = false,
    this.dense = false,
    super.key,
  }) : assert(leading == null || icon == null, 'leading or icon, not both');

  /// A sign in a round tinted field.
  final IconData? icon;

  /// Anything else in front: a face, a flag, a seat number.
  final Widget? leading;

  /// The name.
  final String title;

  /// One line under the name.
  final String? subtitle;

  /// A measured value at the end (stars, a best time, a count).
  final String? trailingText;

  /// A control at the end instead of [trailingText] (a pin, a switch).
  final Widget? trailing;

  /// Opens what the card stands for.
  final VoidCallback? onTap;

  /// Whether this is the current choice: tint and accent outline.
  final bool selected;

  /// A lower card for where several stand on a start page.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final hz = HorizontTheme.of(context);
    final c = hz.colors;
    final sw = SwTheme.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(SwRadius.plate),
      side: BorderSide(
        color: selected ? c.accent : sw.plateEdge,
        width: selected ? HzLine.focus : HzLine.hairline,
      ),
    );
    final lead =
        leading ??
        (icon == null
            ? null
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: c.accentTint,
                  shape: BoxShape.circle,
                ),
                child: SizedBox.square(
                  dimension: dense ? 36 : 44,
                  child: Icon(icon, size: dense ? 20 : 24, color: c.accentText),
                ),
              ));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HzSpace.s4),
      // Like the plate: light, lifted, so cards look the same in every sheet.
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(SwRadius.plate),
          boxShadow: sw.lift,
        ),
        child: Material(
          color: selected ? c.accentTint : sw.plate,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: dense ? 56 : 68),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: HzSpace.s12,
                  vertical: dense ? HzSpace.s8 : HzSpace.s12,
                ),
                child: Row(
                  children: [
                    if (lead != null) ...[
                      lead,
                      const SizedBox(width: HzSpace.s12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            style: horizontTextStyle(
                              HzType.body,
                              c.text,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                          if (subtitle case final s?)
                            Text(
                              s,
                              style: horizontTextStyle(
                                HzType.caption,
                                c.textMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (trailingText case final t?) ...[
                      const SizedBox(width: HzSpace.s8),
                      Text(t, style: hz.data.copyWith(color: c.textMuted)),
                    ],
                    if (trailing case final t?) ...[
                      const SizedBox(width: HzSpace.s4),
                      t,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The world of the game behind a menu, darkened at the top and the bottom
/// so the name and the plate stand on it.
///
/// [child] is the game's own picture (a living town, a demo round, a still).
/// It is excluded from semantics and does not take input.
class SwBackdrop extends StatelessWidget {
  /// Creates a backdrop.
  const SwBackdrop({required this.child, super.key});

  /// The picture.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(child: IgnorePointer(child: child)),
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x73000000),
                  Color(0x00000000),
                  Color(0x8C000000),
                ],
                stops: [0, .45, 1],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
