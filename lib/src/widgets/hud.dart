import 'package:flutter/material.dart';
import 'package:horizont/horizont.dart';

import '../theme.dart';
import 'scaled.dart';

/// The frame of every HUD: seven places around the round, and nothing in
/// the middle.
///
/// ```
/// topStart        top        topEnd
/// start                         end
///              (toast)
/// bottomStart   bottom    bottomEnd
/// ```
///
/// A game fills only the places it needs. The frame keeps the rules that
/// make two different HUDs feel alike:
///
/// * plates keep one margin to the safe area ([SwForm.margin]; on a
///   television the title-safe area),
/// * the centred places ([top], [bottom]) never grow wider than
///   [SwSize.hud], so a tool bar does not stretch across a tablet,
/// * everything grows by [SwForm.scale] on a tablet and a television,
///   as one piece, instead of each plate choosing its own size,
/// * on a phone held upright the corner places give way: [top] moves under
///   the corner row instead of squeezing between them.
class SwHud extends StatelessWidget {
  /// Creates the frame.
  const SwHud({
    this.topStart,
    this.top,
    this.topEnd,
    this.start,
    this.end,
    this.bottomStart,
    this.bottom,
    this.bottomEnd,
    this.toast,
    this.scale,
    super.key,
  });

  /// Where the player leaves or pauses: menu, back.
  final Widget? topStart;

  /// What the round is about: the values, the goal, the clock.
  final Widget? top;

  /// Secondary controls: speed, sound, camera, map.
  final Widget? topEnd;

  /// A column at the start edge (team, feed).
  final Widget? start;

  /// A column at the end edge (side controls, inventory).
  final Widget? end;

  /// The thumb of the start hand (a stick).
  final Widget? bottomStart;

  /// The tools of the moment: an `SwToolBar`.
  final Widget? bottom;

  /// The thumb of the end hand (fire, the main action).
  final Widget? bottomEnd;

  /// A message over [bottom]; usually an `AnimatedSwitcher` around an
  /// `SwToast`, so the place stays when the message goes.
  final Widget? toast;

  /// Overrides [SwForm.scale], for a game that lets the player choose.
  final double? scale;

  @override
  Widget build(BuildContext context) {
    return SwScaled(
      scale: scale,
      builder: (context, form, size, pad) {
        final narrow = size.width < HzBreakpoint.medium;
        Widget centred(Widget child) => ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SwSize.hud),
          child: child,
        );
        Widget row(Widget? a, Widget? b, Widget? c, CrossAxisAlignment x) =>
            Row(
              crossAxisAlignment: x,
              children: [
                ?a,
                Expanded(
                  child: b == null
                      ? const SizedBox()
                      : Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: HzSpace.s8,
                          ),
                          child: Center(child: centred(b)),
                        ),
                ),
                ?c,
              ],
            );
        return Padding(
          padding: pad,
          child: Column(
            children: [
              if (narrow) ...[
                row(topStart, null, topEnd, CrossAxisAlignment.start),
                if (top != null) ...[
                  const SizedBox(height: HzSpace.s8),
                  Center(child: top),
                ],
              ] else
                row(topStart, top, topEnd, CrossAxisAlignment.start),
              Expanded(
                child: Row(
                  children: [
                    if (start != null) Center(child: start),
                    const Spacer(),
                    if (end != null) Center(child: end),
                  ],
                ),
              ),
              if (toast != null) ...[
                Center(child: centred(toast!)),
                const SizedBox(height: HzSpace.s8),
              ],
              if (narrow &&
                  bottom != null &&
                  (bottomStart ?? bottomEnd) != null) ...[
                row(bottomStart, null, bottomEnd, CrossAxisAlignment.end),
                const SizedBox(height: HzSpace.s8),
                bottom!,
              ] else
                row(bottomStart, bottom, bottomEnd, CrossAxisAlignment.end),
            ],
          ),
        );
      },
    );
  }
}
