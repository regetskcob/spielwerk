/// Test helpers of Spielwerk. Import only from tests.
library;

import 'package:flutter/services.dart';
import 'package:horizont/testing.dart';

/// Loads the fonts of Horizont, Playfair and the Material icons into the
/// test engine, so goldens show the real type. Call it in `setUpAll`.
Future<void> loadSpielwerkFonts() async {
  await loadHorizontFonts();
  final playfair = FontLoader('packages/spielwerk/Playfair')
    ..addFont(rootBundle.load('packages/spielwerk/fonts/PlayfairDisplay.ttf'));
  await playfair.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}
