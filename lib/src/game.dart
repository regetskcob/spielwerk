import 'package:flutter/widgets.dart';
import 'package:horizont/horizont.dart';

/// The voice of a game's headlines: the one place where two games on
/// Spielwerk are meant to look different. The name of a game on its start
/// page is not the game's to set: it always speaks in [playfair], the house
/// voice (see `SwTheme.wordmark`).
@immutable
class SwDisplay {
  /// Creates a display voice.
  const SwDisplay({
    required this.family,
    this.package,
    this.weight = FontWeight.w900,
    this.uppercase = false,
    this.tracking = 0,
    this.variable = false,
  });

  /// Playfair Display in black, the voice Bahnbaron brought along and the
  /// house voice of the games of Kalkar IT: every game's name on its start
  /// page is set in it, and little else. Also the default display voice of
  /// a game. Bundled with this package.
  static const playfair = SwDisplay(
    family: 'Playfair',
    package: 'spielwerk',
    variable: true,
    tracking: 0.03,
  );

  /// Mona Sans in extra bold, Horizont's own face: for a game whose
  /// headlines should carry no serif (Panzergefecht). Its name on the
  /// start page stays in [playfair].
  static const sans = SwDisplay(
    family: HzFont.sans,
    package: 'horizont',
    weight: FontWeight.w800,
  );

  /// Font family as declared by the game (or by [package]).
  final String family;

  /// The package that bundles the family, if not the game itself.
  final String? package;

  /// Weight of the name and the headlines.
  final FontWeight weight;

  /// Whether headlines are set in capitals. Widgets of Spielwerk uppercase
  /// the text themselves; the game's strings stay in normal case.
  final bool uppercase;

  /// Letter spacing in em.
  final double tracking;

  /// Whether the family is a variable font that needs a `wght` variation
  /// to reach [weight].
  final bool variable;

  /// [text] as this voice writes it.
  String write(String text) => uppercase ? text.toUpperCase() : text;
}

/// A game on Spielwerk: its Horizont product (accent, neutrals, mark), its
/// display voice and the few decisions the system leaves to it.
@immutable
class SwGame {
  /// Creates a game.
  const SwGame({
    required this.product,
    this.display = SwDisplay.playfair,
    this.brightness,
    this.inkLight,
    this.inkMutedLight,
  });

  /// Accent, neutrals and mark, as for every product on Horizont.
  final HorizontProduct product;

  /// The voice of the name and the headlines; Playfair unless the game
  /// has a reason for another.
  final SwDisplay display;

  /// A fixed brightness for a game that is played on one ground only
  /// (Panzergefecht: dark). `null` follows the system.
  final Brightness? brightness;

  /// Ink on the light ground, where the game wants a tinted one instead of
  /// Horizont's near-black (Bahnbaron: Nachtblau on cream).
  final Color? inkLight;

  /// Secondary ink on the light ground; needs 4.5:1 on the light surface.
  final Color? inkMutedLight;

  /// The game's name.
  String get name => product.displayName;
}
