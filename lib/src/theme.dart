import 'package:flutter/material.dart';
import 'package:horizont/horizont.dart';

import 'game.dart';

/// The radii of Spielwerk. Rounder than Horizont's soft style on purpose: a
/// plate floats over a moving picture and has to read as one object, not as
/// a region of the page.
abstract final class SwRadius {
  /// A floating plate, a card inside a sheet, a mode card: the one card form.
  static const double plate = 20;

  /// The one big plate that carries a whole menu (start page, onboarding).
  static const double stage = 28;

  /// A tool in a tool bar and its selection.
  static const double tool = 22;
}

/// Sizes Spielwerk adds to Horizont's.
abstract final class SwSize {
  /// Widest a menu plate grows on a phone.
  static const double menu = 420;

  /// Widest a menu plate grows from a tablet up, before [SwForm.scale]:
  /// 600 on a tablet, 720 on a television.
  static const double menuWide = 480;

  /// Widest the centred parts of a HUD grow (tool bar, value row).
  static const double hud = 640;

  /// A round button on the HUD.
  static const double round = 44;

  /// Gap between HUD plates and the safe area.
  static const double hudMargin = 12;
}

/// What Spielwerk adds to Horizont's theme: the floating plate and the
/// game's display voice. Read it with [SwTheme.of].
@immutable
class SwTheme extends ThemeExtension<SwTheme> {
  /// Creates the extension. Prefer [buildSpielwerkTheme], which attaches it.
  const SwTheme({
    required this.game,
    required this.plate,
    required this.plateEdge,
    required this.shadow,
    required this.toast,
    required this.onToast,
    required this.toastSign,
    required this.onWorld,
    required this.wordmark,
    required this.display,
    required this.headline,
    required this.title,
  });

  /// The theme of [context]. Asserts when the app's theme was not built by
  /// [buildSpielwerkTheme].
  static SwTheme of(BuildContext context) {
    final ext = Theme.of(context).extension<SwTheme>();
    assert(
      ext != null,
      'SwTheme missing: build ThemeData with buildSpielwerkTheme().',
    );
    return ext!;
  }

  /// The game this theme belongs to.
  final SwGame game;

  /// Fill of a floating plate: the surface, a little see-through.
  final Color plate;

  /// The one quiet outline of a plate.
  final Color plateEdge;

  /// The shadow that lifts a plate off the world.
  final Color shadow;

  /// Fill of a toast: the inverse of the ground.
  final Color toast;

  /// Text on [toast].
  final Color onToast;

  /// A sign on [toast]: the accent of the other brightness, as the toast
  /// is the inverse of the ground.
  final Color toastSign;

  /// The game's name where it stands on the darkened world itself: the
  /// accent of the dark ground, whatever the theme.
  final Color onWorld;

  /// The name of the game on its start page, in the house voice (Playfair
  /// Display) whatever the game's own display voice is: the one line that
  /// ties the games of Kalkar IT together. Used for nothing else.
  final TextStyle wordmark;

  /// The largest headline in the game's own display voice.
  final TextStyle display;

  /// Headline of a screen (round over, waiting room, a chapter).
  final TextStyle headline;

  /// Title of a plate, a sheet or a dialog.
  final TextStyle title;

  /// The shadow of a plate as a list for a `BoxDecoration`.
  List<BoxShadow> get lift => [
    BoxShadow(color: shadow, blurRadius: 18, offset: const Offset(0, 6)),
  ];

  @override
  SwTheme copyWith({
    SwGame? game,
    Color? plate,
    Color? plateEdge,
    Color? shadow,
    Color? toast,
    Color? onToast,
    Color? toastSign,
    Color? onWorld,
    TextStyle? wordmark,
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
  }) => SwTheme(
    game: game ?? this.game,
    plate: plate ?? this.plate,
    plateEdge: plateEdge ?? this.plateEdge,
    shadow: shadow ?? this.shadow,
    toast: toast ?? this.toast,
    onToast: onToast ?? this.onToast,
    toastSign: toastSign ?? this.toastSign,
    onWorld: onWorld ?? this.onWorld,
    wordmark: wordmark ?? this.wordmark,
    display: display ?? this.display,
    headline: headline ?? this.headline,
    title: title ?? this.title,
  );

  @override
  SwTheme lerp(covariant SwTheme? other, double t) {
    if (other == null) return this;
    return SwTheme(
      game: t < 0.5 ? game : other.game,
      plate: Color.lerp(plate, other.plate, t)!,
      plateEdge: Color.lerp(plateEdge, other.plateEdge, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      toast: Color.lerp(toast, other.toast, t)!,
      onToast: Color.lerp(onToast, other.onToast, t)!,
      toastSign: Color.lerp(toastSign, other.toastSign, t)!,
      onWorld: Color.lerp(onWorld, other.onWorld, t)!,
      wordmark: TextStyle.lerp(wordmark, other.wordmark, t)!,
      display: TextStyle.lerp(display, other.display, t)!,
      headline: TextStyle.lerp(headline, other.headline, t)!,
      title: TextStyle.lerp(title, other.title, t)!,
    );
  }
}

TextStyle _voice(SwDisplay d, double size, double line, Color color) =>
    TextStyle(
      // Not inherited: merged into a style of another package, a family
      // without a package of its own would be looked up in that package
      // and not be found.
      inherit: false,
      textBaseline: TextBaseline.alphabetic,
      decoration: TextDecoration.none,
      fontFamily: d.family,
      package: d.package,
      fontSize: size,
      height: line / size,
      fontWeight: d.weight,
      fontVariations: d.variable
          ? [FontVariation('wght', d.weight.value.toDouble())]
          : null,
      // Figures as tall as the capitals: a headline counts waves and
      // steps, and old-style figures sink between capitals.
      fontFeatures: const [FontFeature.liningFigures()],
      letterSpacing: d.tracking * size,
      color: color,
      leadingDistribution: TextLeadingDistribution.even,
    );

/// Horizont's theme for [game] in [brightness], with what a game needs on
/// top: the floating plate, the display voice, rounder sheets and dialogs,
/// and touch density everywhere (menus of a game are played with a thumb, a
/// pad or a remote as often as with a mouse).
ThemeData buildSpielwerkTheme(
  SwGame game,
  Brightness brightness, {
  TargetPlatform? platform,
}) {
  final b = game.brightness ?? brightness;
  final base = buildHorizontTheme(
    game.product,
    b,
    density: HorizontDensity.touch,
    platform: platform,
  );
  final hz = base.extension<HorizontTheme>()!;
  final light = b == Brightness.light;
  final ink = light ? game.inkLight : null;
  final muted = light ? game.inkMutedLight : null;
  final c0 = hz.colors;
  final c = ink == null && muted == null
      ? c0
      : HorizontColors(
          bg: c0.bg,
          surface: c0.surface,
          sunken: c0.sunken,
          line: c0.line,
          lineStrong: c0.lineStrong,
          text: ink ?? c0.text,
          textMuted: muted ?? c0.textMuted,
          textFaint: c0.textFaint,
          accent: c0.accent,
          onAccent: c0.onAccent,
          accentTint: c0.accentTint,
          accentText: c0.accentText,
          positive: c0.positive,
          positiveTint: c0.positiveTint,
          warning: c0.warning,
          warningTint: c0.warningTint,
          critical: c0.critical,
          criticalTint: c0.criticalTint,
          onCritical: c0.onCritical,
          info: c0.info,
          infoTint: c0.infoTint,
          dataRamp: c0.dataRamp,
        );
  final sw = SwTheme(
    game: game,
    plate: c.surface.withValues(alpha: 0.94),
    // On a light ground a pale rim catches the light; on a dark one the
    // hairline of the ground does.
    plateEdge: light ? const Color(0x80FFFFFF) : c.line,
    shadow: light ? const Color(0x33000000) : const Color(0x66000000),
    toast: c.text,
    onToast: c.bg,
    toastSign: light ? game.product.dark.accent : game.product.light.accent,
    onWorld: game.product.dark.accent,
    wordmark: _voice(SwDisplay.playfair, 40, 44, c.text),
    display: _voice(game.display, 40, 44, c.text),
    headline: _voice(game.display, 28, 34, c.text),
    title: _voice(
      game.display,
      20,
      26,
      c.text,
    ).copyWith(fontWeight: FontWeight.w700),
  );
  final sheet = RoundedRectangleBorder(
    borderRadius: const BorderRadius.vertical(
      top: Radius.circular(SwRadius.stage),
    ),
    side: BorderSide(color: c.line),
  );
  final dialog = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(SwRadius.stage),
    side: BorderSide(color: c.line),
  );
  var text = base.textTheme.copyWith(
    displayLarge: sw.display,
    displayMedium: sw.display,
    displaySmall: sw.display,
    headlineLarge: sw.headline,
    headlineMedium: sw.headline,
    headlineSmall: sw.title,
  );
  var scheme = base.colorScheme;
  if (ink != null) {
    text = text.apply(bodyColor: ink, displayColor: ink);
    scheme = scheme.copyWith(onSurface: ink, onSurfaceVariant: muted ?? ink);
  }
  return base.copyWith(
    colorScheme: scheme,
    textTheme: text,
    // A control in focus (keyboard, remote, controller) takes the tint of
    // the selection instead of Material's grey.
    focusColor: c.accentTint,
    // A line under a name in a list is prose in a game's menus, not a
    // measured value.
    listTileTheme: base.listTileTheme.copyWith(
      subtitleTextStyle: horizontTextStyle(HzType.caption, c.textMuted),
    ),
    bottomSheetTheme: base.bottomSheetTheme.copyWith(
      shape: sheet,
      showDragHandle: true,
      backgroundColor: c.surface,
    ),
    dialogTheme: base.dialogTheme.copyWith(
      shape: dialog,
      backgroundColor: c.surface,
      titleTextStyle: sw.title,
    ),
    extensions: [
      ...base.extensions.values.where((e) => e is! HorizontTheme),
      hz.copyWith(colors: c),
      sw,
    ],
  );
}

/// The form of the screen Spielwerk lays out for: decided by the space, not
/// the device, except the television, which the app has to name.
enum SwForm {
  /// A phone, upright or not.
  phone,

  /// A tablet, a window, a desktop.
  wide,

  /// A television: ten feet away, with a safe margin and a focus.
  tv;

  /// The form for [size]; pass [tv] from the app's own platform check.
  static SwForm of(Size size, {bool tv = false}) => tv
      ? SwForm.tv
      : size.shortestSide >= HzBreakpoint.medium
      ? SwForm.wide
      : SwForm.phone;

  /// How much menus and HUD grow over their phone size.
  double get scale => switch (this) {
    SwForm.phone => 1,
    SwForm.wide => 1.25,
    SwForm.tv => HzTv.typeScale,
  };

  /// The margin plates keep to the edge of the picture, on top of the safe
  /// area: on a television the title-safe area of Horizont.
  EdgeInsets get margin => switch (this) {
    SwForm.tv => const EdgeInsets.symmetric(
      horizontal: HzTv.safeHorizontal,
      vertical: HzTv.safeVertical,
    ),
    SwForm.wide => const EdgeInsets.all(HzSpace.s16),
    SwForm.phone => const EdgeInsets.all(SwSize.hudMargin),
  };

  /// Widest a menu plate grows in this form.
  double get menuWidth => this == SwForm.phone ? SwSize.menu : SwSize.menuWide;
}

/// Tells the widgets below that they are shown on a television. Put it once
/// above the app's navigator; without it Spielwerk assumes none.
class SwScope extends InheritedWidget {
  /// Creates the scope.
  const SwScope({required this.tv, required super.child, super.key});

  /// Whether the app runs on a television.
  final bool tv;

  /// The form of the screen at [context].
  static SwForm formOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SwScope>();
    return SwForm.of(MediaQuery.sizeOf(context), tv: scope?.tv ?? false);
  }

  @override
  bool updateShouldNotify(SwScope oldWidget) => tv != oldWidget.tv;
}
