import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Lays [builder]'s widget out at `1 / scale` of the space and paints it
/// `scale` times as large: every plate, sign and number grows together and
/// the places stay where they are. This is how a menu or a HUD reaches a
/// tablet and a television without a second layout.
///
/// The builder gets the form and the margin to keep to the edge, already
/// divided by the scale (safe area included), so the margin is true on
/// screen.
class SwScaled extends StatelessWidget {
  /// Creates a scaled layout.
  const SwScaled({required this.builder, this.scale, super.key});

  /// Overrides [SwForm.scale], for a game that lets the player choose.
  final double? scale;

  /// Builds the content for a box of [size] with [margin] to its edges.
  final Widget Function(
    BuildContext context,
    SwForm form,
    Size size,
    EdgeInsets margin,
  )
  builder;

  @override
  Widget build(BuildContext context) {
    final form = SwScope.formOf(context);
    final s = scale ?? form.scale;
    return LayoutBuilder(
      builder: (context, box) {
        final size = Size(box.maxWidth / s, box.maxHeight / s);
        final margin = (MediaQuery.paddingOf(context) + form.margin) / s;
        if (s == 1) return builder(context, form, size, margin);
        final media = MediaQuery.of(context);
        // A tight box: under loose constraints (a Scaffold's body) the
        // FittedBox would take the child's size and scale nothing.
        return SizedBox(
          width: box.maxWidth,
          height: box.maxHeight,
          child: FittedBox(
            fit: BoxFit.fill,
            child: SizedBox.fromSize(
              size: size,
              child: MediaQuery(
                data: media.copyWith(
                  size: size,
                  padding: EdgeInsets.zero,
                  viewPadding: EdgeInsets.zero,
                ),
                child: Builder(
                  builder: (context) => builder(context, form, size, margin),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
