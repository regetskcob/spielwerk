/// Spielwerk, the design system for the games of Kalkar IT.
///
/// Built on Horizont: spacing, the type scale, status colours, focus and
/// the television rules come from there. Spielwerk adds what a game needs
/// and Horizont rules out on purpose: plates that float over a living
/// world, a display voice per game, and the flows two games should share
/// (start page, introduction, settings with the kids' mode, pairing).
///
/// Build the theme with [buildSpielwerkTheme], read it with [SwTheme.of].
/// Rules and reasons: README.md and docs/ in the repository.
library;

export 'src/flows/onboarding.dart';
export 'src/flows/pairing.dart';
export 'src/flows/settings.dart';
export 'src/flows/start_page.dart';
export 'src/game.dart';
export 'src/strings.dart';
export 'src/theme.dart';
export 'src/widgets/cards.dart';
export 'src/widgets/hud.dart';
export 'src/widgets/plate.dart';
export 'src/widgets/scaled.dart';
export 'src/widgets/tools.dart';
