import 'package:flutter/material.dart';
import 'package:horizont/horizont.dart';

import '../theme.dart';
import 'plate.dart';

/// One tool or action in an [SwToolBar].
@immutable
class SwTool {
  /// Creates a tool.
  const SwTool({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.enabled = true,
    this.onLongPress,
    this.badge,
  });

  /// The sign.
  final IconData icon;

  /// The word under the sign; one word.
  final String label;

  /// Picks the tool.
  final VoidCallback onTap;

  /// Whether this is the tool in hand.
  final bool selected;

  /// Whether the tool can be picked now.
  final bool enabled;

  /// A second way in, such as the history behind undo.
  final VoidCallback? onLongPress;

  /// A small count on the sign (items left, charges).
  final String? badge;
}

/// The tool bar of a game: one plate at the bottom edge with the few tools
/// of the moment, sign over word, the one in hand on the tint of the
/// selection.
///
/// It keeps its height whatever is selected, and never wraps: more than
/// fits belongs behind one of the tools.
class SwToolBar extends StatelessWidget {
  /// Creates a tool bar.
  const SwToolBar({required this.tools, super.key});

  /// The tools from start to end; three to six.
  final List<SwTool> tools;

  @override
  Widget build(BuildContext context) {
    return SwPlate(
      radius: SwRadius.stage,
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [for (final t in tools) Expanded(child: SwToolButton(t))],
      ),
    );
  }
}

/// One tool of an [SwToolBar] on its own, for a bar a game lays out itself
/// (tools in groups, a bar with a divider). Give each the same width.
class SwToolButton extends StatelessWidget {
  /// Creates the button for [tool].
  const SwToolButton(this.tool, {super.key});

  /// The tool it shows.
  final SwTool tool;

  @override
  Widget build(BuildContext context) {
    final c = HorizontTheme.of(context).colors;
    final fg = !tool.enabled
        ? c.textFaint
        : tool.selected
        ? c.accentText
        : c.textMuted;
    Widget sign = Icon(tool.icon, size: 24, color: fg);
    if (tool.badge case final badge?) {
      sign = Badge(
        label: Text(badge),
        backgroundColor: c.accent,
        textColor: c.onAccent,
        child: sign,
      );
    }
    return Semantics(
      button: true,
      selected: tool.selected,
      enabled: tool.enabled,
      label: tool.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(SwRadius.tool),
        onTap: tool.enabled ? tool.onTap : null,
        onLongPress: tool.enabled ? tool.onLongPress : null,
        child: AnimatedContainer(
          duration: resolveMotion(context, HzMotion.base),
          curve: HzMotion.standard,
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: tool.selected ? c.accentTint : Colors.transparent,
            borderRadius: BorderRadius.circular(SwRadius.tool),
          ),
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                sign,
                const SizedBox(height: 2),
                // The word shrinks before it breaks: the bar must not
                // change its height with the language.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    tool.label,
                    maxLines: 1,
                    softWrap: false,
                    style: horizontTextStyle(
                      HzType.caption,
                      fg,
                    ).copyWith(fontWeight: FontWeight.w600),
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
