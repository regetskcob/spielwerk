import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horizont/testing.dart';
import 'package:spielwerk/spielwerk.dart';
import 'package:spielwerk_example/games.dart';
import 'package:spielwerk_example/main.dart';

/// Pictures of the example page for both sample games and every form. They
/// are the visual reference of the system: a change here is a change of
/// every game.
void main() {
  setUpAll(() async {
    await loadHorizontFonts();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
  });

  Future<void> open(
    WidgetTester tester,
    Size size, {
    bool second = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ExampleApp());
    if (second) {
      await tester.tap(find.text(field.name));
      await tester.pumpAndSettle();
    }
  }

  Future<void> shot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );

  const phone = Size(390, 844);
  const tablet = Size(1024, 768);
  const s = SwStrings.de;

  for (final second in [false, true]) {
    final g = second ? 'gelaende' : 'bahn';
    testWidgets('start, $g', (tester) async {
      await open(tester, phone, second: second);
      await shot('start_phone_$g');
    });

    testWidgets('start on a tablet, $g', (tester) async {
      await open(tester, tablet, second: second);
      await shot('start_tablet_$g');
    });

    testWidgets('round, $g', (tester) async {
      await open(tester, phone, second: second);
      await tester.tap(find.text('Freies Spiel'));
      await tester.pumpAndSettle();
      await shot('round_phone_$g');
    });

    testWidgets('round on a tablet, $g', (tester) async {
      await open(tester, tablet, second: second);
      await tester.tap(find.text('Freies Spiel'));
      await tester.pumpAndSettle();
      await shot('round_tablet_$g');
    });

    testWidgets('introduction, $g', (tester) async {
      await open(tester, phone, second: second);
      await tester.tap(find.byTooltip(s.intro));
      await tester.pumpAndSettle();
      await shot('intro_who_$g');
      await tester.tap(find.text('Ein Kind'));
      await tester.pumpAndSettle();
      await shot('intro_page_$g');
    });

    testWidgets('settings, $g', (tester) async {
      await open(tester, phone, second: second);
      await tester.tap(find.byTooltip(s.settings));
      await tester.pumpAndSettle();
      await shot('settings_$g');
    });

    testWidgets('pairing, $g', (tester) async {
      await open(tester, phone, second: second);
      await tester.tap(find.byTooltip(s.settings));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.text(s.moreModes));
      await tester.pumpAndSettle();
      await shot('modes_$g');
      await tester.tap(find.text(s.playTogether));
      // The search spins for ever; settle would not return.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await shot('pairing_$g');
      await tester.tap(find.text('Ich lade ein'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await shot('host_$g');
    });

    testWidgets('building blocks, $g', (tester) async {
      await open(tester, const Size(430, 1000), second: second);
      await tester.tap(find.byTooltip('Bausteine'));
      await tester.pumpAndSettle();
      await shot('blocks_$g');
    });
  }

  testWidgets('television', (tester) async {
    await open(tester, const Size(1920, 1080), second: true);
    await tester.tap(find.byTooltip(s.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Als Fernseher zeigen'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await shot('start_tv');
    await tester.tap(find.text('Freies Spiel'));
    await tester.pumpAndSettle();
    await shot('round_tv');
  });
}
