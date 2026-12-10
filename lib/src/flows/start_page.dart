import 'package:flutter/material.dart';
import 'package:horizont/horizont.dart';

import '../game.dart';
import '../strings.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/plate.dart';
import '../widgets/scaled.dart';

/// One way to play, as the start page and the list of all modes show it.
@immutable
class SwMode {
  /// Creates a mode.
  const SwMode({
    required this.id,
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  /// Stable name, kept as the pinned mode.
  final String id;

  /// The sign.
  final IconData icon;

  /// The name.
  final String label;

  /// One line that says what happens there.
  final String subtitle;

  /// Progress in this mode (stars, a best time), if any.
  final String? trailing;

  /// Starts it.
  final VoidCallback onTap;
}

/// An action in the row of signs under the modes: achievements, the
/// introduction, the settings.
@immutable
class SwStartAction {
  /// Creates an action.
  const SwStartAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  /// The sign.
  final IconData icon;

  /// Name for the tooltip and screen readers.
  final String label;

  /// Opens it.
  final VoidCallback onTap;

  /// A count on the sign.
  final String? badge;
}

/// The start page of a game: its world behind, its name on top, and one
/// centred plate with the few ways to play.
///
/// The page shows at most three modes ([modes]) and sends everything else
/// behind [onMore] (see [showSwModes]), so the first screen is a choice,
/// not a catalogue. [header] is the game's own piece above the modes: a
/// save game, a pilot, the last round. [notice] is a quiet line above the
/// plate (kids' mode on, server away).
class SwStartPage extends StatelessWidget {
  /// Creates a start page.
  const SwStartPage({
    required this.backdrop,
    required this.modes,
    required this.strings,
    this.title,
    this.subtitle,
    this.header,
    this.onMore,
    this.moreSubtitle,
    this.actions = const [],
    this.notice,
    this.footer,
    super.key,
  });

  /// The world behind the menu; wrapped in an [SwBackdrop].
  final Widget backdrop;

  /// The game's name; the product's display name by default.
  final String? title;

  /// The line under the name.
  final String? subtitle;

  /// The game's own piece at the top of the plate.
  final Widget? header;

  /// The modes on the page itself, at most three.
  final List<SwMode> modes;

  /// Opens the list of all modes; without it the row is left out.
  final VoidCallback? onMore;

  /// The line under "more ways to play", naming a few.
  final String? moreSubtitle;

  /// The row of signs at the foot of the plate.
  final List<SwStartAction> actions;

  /// A quiet line above the plate.
  final Widget? notice;

  /// The game's own piece under the plate (legal links, a version).
  final Widget? footer;

  /// The shared words.
  final SwStrings strings;

  @override
  Widget build(BuildContext context) {
    final sw = SwTheme.of(context);
    final c = HorizontTheme.of(context).colors;
    // The name speaks in the house voice, not in the game's: see
    // [SwTheme.wordmark].
    final name = SwDisplay.playfair.write(title ?? sw.game.name);
    final plate = SwPlate(
      radius: SwRadius.stage,
      padding: const EdgeInsets.all(HzSpace.s16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null) ...[header!, const SizedBox(height: HzSpace.s8)],
          for (final m in modes)
            SwCard(
              dense: true,
              icon: m.icon,
              title: m.label,
              subtitle: m.subtitle,
              trailingText: m.trailing,
              onTap: m.onTap,
            ),
          if (onMore != null)
            SwCard(
              dense: true,
              icon: Icons.apps_rounded,
              title: strings.moreModes,
              subtitle: moreSubtitle,
              onTap: onMore,
            ),
          if (actions.isNotEmpty) ...[
            const SizedBox(height: HzSpace.s4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final a in actions)
                  IconButton(
                    tooltip: a.label,
                    onPressed: a.onTap,
                    icon: a.badge == null
                        ? Icon(a.icon)
                        : Badge(
                            label: Text(a.badge!),
                            backgroundColor: c.accent,
                            textColor: c.onAccent,
                            child: Icon(a.icon),
                          ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          SwBackdrop(child: backdrop),
          SwScaled(
            builder: (context, form, size, margin) => Padding(
              padding: margin + const EdgeInsets.all(HzSpace.s12),
              child: LayoutBuilder(
                builder: (context, box) {
                  // The name stands over the world, so it is always light,
                  // whatever the theme: the backdrop is darkened under it.
                  final head = Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          name,
                          maxLines: 1,
                          style: sw.wordmark.copyWith(
                            color: sw.onWorld,
                            shadows: const [
                              Shadow(blurRadius: 12, color: Color(0x8A000000)),
                            ],
                          ),
                        ),
                      ),
                      if (subtitle case final s?)
                        Text(
                          s,
                          textAlign: TextAlign.center,
                          style: horizontTextStyle(
                            HzType.title3,
                            const Color(0xB3FFFFFF),
                          ),
                        ),
                    ],
                  );
                  final menu = ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: form.menuWidth),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (notice != null) ...[
                          notice!,
                          const SizedBox(height: HzSpace.s8),
                        ],
                        plate,
                        if (footer != null) ...[
                          const SizedBox(height: HzSpace.s8),
                          footer!,
                        ],
                      ],
                    ),
                  );
                  // Low and wide (a phone on its side): name
                  // beside the plate. Otherwise name on top, plate at the
                  // bottom, the world between them.
                  final beside =
                      box.maxWidth > box.maxHeight * 1.3 && box.maxHeight < 440;
                  if (beside) {
                    return Row(
                      children: [
                        Expanded(child: Center(child: head)),
                        const SizedBox(width: HzSpace.s24),
                        Flexible(
                          child: Center(
                            child: SingleChildScrollView(child: menu),
                          ),
                        ),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      const SizedBox(height: HzSpace.s24),
                      head,
                      const SizedBox(height: HzSpace.s16),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: SingleChildScrollView(child: menu),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The sheet with every way to play. With [onPin], each row carries a pin
/// that puts the mode on the start page; [pinned] is the one that is there.
Future<void> showSwModes(
  BuildContext context, {
  required List<SwMode> Function() modes,
  required SwStrings strings,
  Listenable? listenable,
  String? Function()? pinned,
  ValueChanged<String>? onPin,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (sheet) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        HzSpace.s16,
        0,
        HzSpace.s16,
        HzSpace.s16,
      ),
      child: ListenableBuilder(
        listenable: listenable ?? const _Never(),
        builder: (sheet, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(strings.moreModes, style: SwTheme.of(sheet).title),
            if (onPin != null)
              Padding(
                padding: const EdgeInsets.only(
                  top: HzSpace.s4,
                  bottom: HzSpace.s8,
                ),
                child: Text(
                  strings.pinHint,
                  style: horizontTextStyle(
                    HzType.callout,
                    HorizontTheme.of(sheet).colors.textMuted,
                  ),
                ),
              ),
            for (final m in modes())
              SwCard(
                icon: m.icon,
                title: m.label,
                subtitle: m.subtitle,
                trailingText: m.trailing,
                selected: pinned?.call() == m.id,
                onTap: () {
                  Navigator.of(sheet).pop();
                  m.onTap();
                },
                trailing: onPin == null
                    ? null
                    : IconButton(
                        tooltip: pinned?.call() == m.id
                            ? strings.unpin
                            : strings.pin,
                        isSelected: pinned?.call() == m.id,
                        icon: const Icon(Icons.push_pin_outlined),
                        selectedIcon: const Icon(Icons.push_pin_rounded),
                        onPressed: () => onPin(m.id),
                      ),
              ),
          ],
        ),
      ),
    ),
  ),
);

class _Never extends Listenable {
  const _Never();

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}
