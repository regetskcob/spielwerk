import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:horizont/horizont.dart';
import 'package:spielwerk/spielwerk.dart';

/// Two sample games, so the page shows what a game decides for itself
/// (accent, ground, display voice, one brightness or two) and what stays
/// the same. They are no products; the real games keep their own values.
const rail = SwGame(
  product: HorizontProduct(
    id: 'beispiel-bahn',
    displayName: 'Beispiel Bahn',
    accentName: 'Messing',
    light: HzAccent(
      accent: Color(0xFF1C2541),
      onAccent: Color(0xFFF4E7C5),
      accentTint: Color(0xFFF1E2BC),
      accentText: Color(0xFF1C2541),
    ),
    dark: HzAccent(
      accent: Color(0xFFD4A73A),
      onAccent: Color(0xFF1C2541),
      accentTint: Color(0xFF2E3B63),
      accentText: Color(0xFFE2BC5C),
    ),
    softLight: HzSoftColors(bg: Color(0xFFF4ECD8), surface: Color(0xFFFBF6EA)),
    neutralDark: HzNeutrals(
      bg: Color(0xFF141B31),
      surface: Color(0xFF1C2541),
      sunken: Color(0xFF161D35),
      line: Color(0xFF2E3B63),
      lineStrong: Color(0xFF7480A8),
      text: Color(0xFFF4E7C5),
      textMuted: Color(0xFFBFC6DD),
      textFaint: Color(0xFF7F88A8),
    ),
  ),
  display: SwDisplay(
    family: HzFont.serif,
    package: HzFont.package,
    weight: FontWeight.w600,
    tracking: 0.02,
  ),
  inkLight: Color(0xFF1C2541),
  inkMutedLight: Color(0xFF4A5372),
);

/// The second sample: always dark, capitals.
const field = SwGame(
  product: HorizontProduct(
    id: 'beispiel-gelaende',
    displayName: 'Beispiel Gelände',
    accentName: 'Signalgelb',
    light: HzAccent(
      accent: Color(0xFF8F6400),
      onAccent: Color(0xFFFFFFFF),
      accentTint: Color(0xFFF5ECD6),
      accentText: Color(0xFF7F5900),
    ),
    dark: HzAccent(
      accent: Color(0xFFFFB300),
      onAccent: Color(0xFF1A1405),
      accentTint: Color(0xFF2E2810),
      accentText: Color(0xFFFFC233),
    ),
    neutralDark: HzNeutrals(
      bg: Color(0xFF141A0E),
      surface: Color(0xFF1E2616),
      sunken: Color(0xFF0E120A),
      line: Color(0xFF2F3A24),
      lineStrong: Color(0xFF667154),
      text: Color(0xFFE6E2D3),
      textMuted: Color(0xFFB4BA9E),
      textFaint: Color(0xFF7D8466),
    ),
  ),
  display: SwDisplay(
    family: HzFont.sansExpanded,
    package: HzFont.package,
    uppercase: true,
    tracking: 0.02,
  ),
  brightness: Brightness.dark,
);

/// A stand-in for the world of a game: fields, a track, a few houses.
/// [stage] adds more of it, as an introduction does page by page.
class SampleWorld extends StatelessWidget {
  /// Creates the world.
  const SampleWorld({required this.game, this.stage = 5, super.key});

  /// Whose colours to paint in.
  final SwGame game;

  /// How much of the world is there, 0 to 5.
  final int stage;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _World(dark: game.brightness == Brightness.dark, stage: stage),
    size: Size.infinite,
  );
}

class _World extends CustomPainter {
  _World({required this.dark, required this.stage});

  final bool dark;
  final int stage;

  @override
  void paint(Canvas canvas, Size size) {
    final ground = dark ? const Color(0xFF3B4A2A) : const Color(0xFF7FB069);
    final other = dark ? const Color(0xFF445433) : const Color(0xFF8ABB73);
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    const cell = 48.0;
    final rnd = math.Random(7);
    for (var y = 0.0; y < size.height; y += cell) {
      for (var x = 0.0; x < size.width; x += cell) {
        if (rnd.nextInt(3) == 0) {
          canvas.drawRect(
            Rect.fromLTWH(x, y, cell, cell),
            Paint()..color = other,
          );
        }
      }
    }
    final track = Paint()
      ..color = dark ? const Color(0xFF8C7A52) : const Color(0xFF6B5B45)
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke;
    if (stage >= 1) {
      final y = size.height * .55;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), track);
    }
    final house = Paint()
      ..color = dark ? const Color(0xFF6E6A58) : const Color(0xFFE9D8A6);
    final roof = Paint()
      ..color = dark ? const Color(0xFF4E3B2E) : const Color(0xFFB5523B);
    for (var i = 0; i < (stage - 1).clamp(0, 4) * 3; i++) {
      final x = 40.0 + rnd.nextDouble() * (size.width - 80);
      final y = size.height * (.2 + rnd.nextDouble() * .6);
      canvas.drawRect(Rect.fromLTWH(x, y, 28, 22), house);
      canvas.drawRect(Rect.fromLTWH(x - 2, y - 8, 32, 10), roof);
    }
  }

  @override
  bool shouldRepaint(_World old) => old.dark != dark || old.stage != stage;
}
