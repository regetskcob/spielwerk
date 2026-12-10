import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horizont/horizont.dart';
import 'package:spielwerk/spielwerk.dart';

const _game = SwGame(
  product: HorizontProduct.regetskcob,
  display: SwDisplay(family: HzFont.serif, package: HzFont.package),
  inkLight: Color(0xFF1C2541),
  inkMutedLight: Color(0xFF4A5372),
);

const _dark = SwGame(
  product: HorizontProduct.regetskcob,
  display: SwDisplay(
    family: HzFont.sansExpanded,
    package: HzFont.package,
    uppercase: true,
  ),
  brightness: Brightness.dark,
);

const _s = SwStrings.de;

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 844),
  bool tv = false,
  SwGame game = _game,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildSpielwerkTheme(game, Brightness.light),
      builder: (context, child) => SwScope(tv: tv, child: child!),
      home: child,
    ),
  );
}

void main() {
  group('theme', () {
    test('a tinted ink replaces Horizont\'s on the light ground only', () {
      final light = buildSpielwerkTheme(_game, Brightness.light);
      final dark = buildSpielwerkTheme(_game, Brightness.dark);
      expect(
        light.extension<HorizontTheme>()!.colors.text,
        const Color(0xFF1C2541),
      );
      expect(light.colorScheme.onSurface, const Color(0xFF1C2541));
      expect(
        dark.extension<HorizontTheme>()!.colors.text,
        HzColors.neutralDark.text,
      );
    });

    test('a game with one ground ignores the system brightness', () {
      final theme = buildSpielwerkTheme(_dark, Brightness.light);
      expect(theme.brightness, Brightness.dark);
      expect(theme.extension<SwTheme>()!.game, _dark);
    });

    test('the name on the start page speaks in the house voice, whatever '
        'the game writes its headlines in', () {
      for (final game in [_game, _dark]) {
        final sw = buildSpielwerkTheme(
          game,
          Brightness.dark,
        ).extension<SwTheme>()!;
        expect(sw.wordmark.fontFamily, contains(SwDisplay.playfair.family));
        expect(sw.headline.fontFamily, contains(game.display.family));
      }
    });

    test('the display voice writes capitals itself', () {
      expect(_dark.display.write('Runde vorbei'), 'RUNDE VORBEI');
      expect(_game.display.write('Runde vorbei'), 'Runde vorbei');
    });

    test('the form follows the space, the television is named', () {
      expect(SwForm.of(const Size(390, 844)), SwForm.phone);
      expect(SwForm.of(const Size(844, 390)), SwForm.phone);
      expect(SwForm.of(const Size(1024, 768)), SwForm.wide);
      expect(SwForm.of(const Size(1920, 1080), tv: true), SwForm.tv);
    });
  });

  group('start page', () {
    Widget page({VoidCallback? onMore}) => SwStartPage(
      strings: _s,
      backdrop: const ColoredBox(color: Color(0xFF446644)),
      subtitle: 'Untertitel',
      modes: [
        SwMode(
          id: 'a',
          icon: Icons.map_rounded,
          label: 'Karriere',
          subtitle: 'Kurze Aufgaben',
          trailing: '3 ★',
          onTap: () {},
        ),
      ],
      onMore: onMore,
      actions: [
        SwStartAction(
          icon: Icons.settings_rounded,
          label: _s.settings,
          onTap: () {},
        ),
      ],
    );

    testWidgets('shows name, modes, more and the actions', (tester) async {
      var more = 0;
      await _pump(tester, page(onMore: () => more++));
      expect(find.text('regetskcob'), findsOneWidget);
      expect(find.text('Karriere'), findsOneWidget);
      expect(find.text('3 ★'), findsOneWidget);
      await tester.tap(find.text(_s.moreModes));
      expect(more, 1);
      expect(find.byTooltip(_s.settings), findsOneWidget);
    });

    for (final (name, size, tv) in [
      ('phone', const Size(390, 844), false),
      ('small phone', const Size(320, 568), false),
      ('phone on its side', const Size(844, 390), false),
      ('tablet', const Size(1024, 768), false),
      ('television', const Size(1920, 1080), true),
    ]) {
      testWidgets('fits a $name', (tester) async {
        await _pump(
          tester,
          page(onMore: () {}),
          size: size,
          tv: tv,
        );
        expect(tester.takeException(), isNull);
        final plate = tester.getSize(find.byType(SwPlate).first);
        expect(plate.width, lessThanOrEqualTo(SwSize.menuWide));
      });
    }

    testWidgets('the sheet of all modes pins and opens', (tester) async {
      String? pinned;
      var opened = 0;
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showSwModes(
              context,
              strings: _s,
              modes: () => [
                SwMode(
                  id: 'a',
                  icon: Icons.map_rounded,
                  label: 'Karriere',
                  subtitle: 'Kurze Aufgaben',
                  onTap: () => opened++,
                ),
              ],
              pinned: () => pinned,
              onPin: (id) => pinned = id,
            ),
            child: const Text('auf'),
          ),
        ),
      );
      await tester.tap(find.text('auf'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(_s.pin));
      expect(pinned, 'a');
      await tester.tap(find.text('Karriere'));
      await tester.pumpAndSettle();
      expect(opened, 1);
      expect(find.text(_s.pinHint), findsNothing);
    });
  });

  group('onboarding', () {
    const kid = SwAudience(
      id: 'kid',
      title: 'Ein Kind',
      subtitle: 'Einfach',
      kids: true,
    );
    const adult = SwAudience(id: 'adult', title: 'Alle', subtitle: 'Alles');
    List<SwIntroPage> pages(SwAudience? a) => [
      SwIntroPage(title: a?.kids ?? false ? 'Hallo!' : 'Willkommen', text: 'x'),
      SwIntroPage(title: 'Zwei', text: 'Ein viel längerer Text. ' * 8),
    ];

    testWidgets('asks who plays, then leads through the pages', (tester) async {
      SwAudience? done;
      await _pump(
        tester,
        SwOnboarding(
          strings: _s,
          audiences: const [kid, adult],
          pages: pages,
          onDone: (a) => done = a,
        ),
      );
      expect(find.text(_s.whoPlays), findsOneWidget);
      await tester.tap(find.text('Ein Kind'));
      await tester.pumpAndSettle();
      expect(find.text('Hallo!'), findsOneWidget);
      final next = tester.getCenter(find.text(_s.next));
      await tester.tap(find.text(_s.next));
      await tester.pumpAndSettle();
      // The longer page does not move the button.
      expect(tester.getCenter(find.text(_s.done)), next);
      await tester.tap(find.text(_s.done));
      expect(done, kid);
    });

    testWidgets('a refused choice keeps the question up', (tester) async {
      var allow = false;
      await _pump(
        tester,
        SwOnboarding(
          strings: _s,
          audiences: const [kid, adult],
          pages: pages,
          onChoose: (a) async => allow,
          onDone: (_) {},
        ),
      );
      await tester.tap(find.text('Ein Kind'));
      await tester.pumpAndSettle();
      expect(find.text(_s.whoPlays), findsOneWidget);
      expect(find.text('Hallo!'), findsNothing);
      allow = true;
      await tester.tap(find.text('Ein Kind'));
      await tester.pumpAndSettle();
      expect(find.text('Hallo!'), findsOneWidget);
    });

    testWidgets('back from the first page returns to the question', (
      tester,
    ) async {
      await _pump(
        tester,
        SwOnboarding(
          strings: _s,
          audiences: const [kid, adult],
          audience: adult,
          pages: pages,
          onDone: (_) {},
        ),
      );
      expect(find.text('Willkommen'), findsOneWidget);
      await tester.tap(find.text(_s.back));
      await tester.pumpAndSettle();
      expect(find.text(_s.whoPlays), findsOneWidget);
    });

    testWidgets('without audiences there is no question and no way back', (
      tester,
    ) async {
      await _pump(
        tester,
        SwOnboarding(strings: _s, pages: pages, onDone: (_) {}),
      );
      expect(find.text(_s.whoPlays), findsNothing);
      expect(find.text(_s.back).hitTestable(), findsNothing);
    });
  });

  group('settings', () {
    testWidgets('shows only the rows a game wires up', (tester) async {
      bool? kids;
      await _pump(
        tester,
        Scaffold(
          body: SwSettingsList(
            strings: _s,
            settings: SwSettings(
              onSound: (_) {},
              kids: true,
              kidsHint: 'Einfache Sprache',
              onKids: (v) => kids = v,
            ),
          ),
        ),
      );
      expect(find.text(_s.sound), findsOneWidget);
      expect(find.text(_s.music), findsNothing);
      expect(find.text(_s.language), findsNothing);
      expect(find.text('Einfache Sprache'), findsOneWidget);
      await tester.tap(find.text(_s.kidsMode));
      expect(kids, isFalse);
    });

    testWidgets('the language is a choice of codes', (tester) async {
      String? lang;
      await _pump(
        tester,
        Scaffold(
          body: SwSettingsList(
            strings: _s,
            settings: SwSettings(language: 'de', onLanguage: (v) => lang = v),
          ),
        ),
      );
      await tester.tap(find.text('EN'));
      expect(lang, 'en');
    });
  });

  group('pairing', () {
    testWidgets('nearby keeps its place while empty and joins on a tap', (
      tester,
    ) async {
      SwPeer? joined;
      Widget list(List<SwPeer> peers) => Scaffold(
        body: SwNearby(strings: _s, peers: peers, onJoin: (p) => joined = p),
      );
      await _pump(tester, list(const []));
      expect(find.text(_s.nobodyNearby), findsOneWidget);
      final empty = tester.getSize(find.byType(SwNearby)).height;
      const peer = SwPeer(id: 'a', name: 'Annas iPad', detail: '2 von 4');
      await _pump(tester, list(const [peer]));
      expect(tester.getSize(find.byType(SwNearby)).height, empty);
      await tester.tap(find.text('Annas iPad'));
      expect(joined, peer);
    });

    testWidgets('a full room cannot be joined', (tester) async {
      SwPeer? joined;
      await _pump(
        tester,
        Scaffold(
          body: SwNearby(
            strings: _s,
            searching: false,
            peers: const [SwPeer(id: 'b', name: 'Voll', joinable: false)],
            onJoin: (p) => joined = p,
          ),
        ),
      );
      await tester.tap(find.text('Voll'));
      expect(joined, isNull);
      expect(find.text(_s.join), findsNothing);
    });

    testWidgets('the code field sends a complete code in capitals', (
      tester,
    ) async {
      String? code;
      await _pump(
        tester,
        Scaffold(
          body: SwCodeField(strings: _s, onSubmitted: (c) => code = c),
        ),
      );
      await tester.enterText(find.byType(TextField), 'unm3');
      expect(code, isNull);
      await tester.enterText(find.byType(TextField), 'unm3c');
      expect(code, 'UNM3C');
    });

    testWidgets('seats say free or taken in words', (tester) async {
      await _pump(
        tester,
        const Scaffold(
          body: SwSeats(
            strings: _s,
            seats: [
              SwSeat(label: 'Links', player: 'Anna', own: true),
              SwSeat(label: 'Rechts'),
            ],
          ),
        ),
      );
      expect(find.text('Anna'), findsOneWidget);
      expect(find.text(_s.seatFree), findsOneWidget);
      expect(find.text(_s.you), findsOneWidget);
    });

    testWidgets('the sheet closes before an option acts', (tester) async {
      var hosted = 0;
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => showSwPairing(
              context,
              strings: _s,
              options: [
                SwPairingOption(
                  icon: Icons.wifi_tethering_rounded,
                  title: 'Ich lade ein',
                  subtitle: 'x',
                  onTap: () => hosted++,
                ),
              ],
            ),
            child: const Text('auf'),
          ),
        ),
      );
      await tester.tap(find.text('auf'));
      await tester.pumpAndSettle();
      expect(find.text(_s.playTogether), findsOneWidget);
      await tester.tap(find.text('Ich lade ein'));
      await tester.pumpAndSettle();
      expect(hosted, 1);
      expect(find.text(_s.playTogether), findsNothing);
    });
  });

  group('hud', () {
    Widget hud() => const Scaffold(
      body: SwHud(
        topStart: SizedBox(key: Key('ts'), width: 44, height: 44),
        top: SizedBox(key: Key('t'), width: 200, height: 40),
        topEnd: SizedBox(key: Key('te'), width: 44, height: 44),
        bottom: SizedBox(key: Key('b'), width: 2000, height: 60),
      ),
    );

    testWidgets('on a phone the middle moves under the corners', (
      tester,
    ) async {
      await _pump(tester, hud());
      final corner = tester.getRect(find.byKey(const Key('ts')));
      final top = tester.getRect(find.byKey(const Key('t')));
      expect(top.top, greaterThanOrEqualTo(corner.bottom));
      expect(corner.left, SwSize.hudMargin);
    });

    testWidgets('on a tablet the middle sits between them, the bar is capped', (
      tester,
    ) async {
      await _pump(tester, hud(), size: const Size(1024, 768));
      final corner = tester.getRect(find.byKey(const Key('ts')));
      final top = tester.getRect(find.byKey(const Key('t')));
      expect(top.top, corner.top);
      final bar = tester.getRect(find.byKey(const Key('b')));
      expect(bar.width, closeTo(SwSize.hud * SwForm.wide.scale, 0.5));
      expect(bar.center.dx, closeTo(512, 0.5));
    });

    testWidgets('on a television plates keep the title-safe margin', (
      tester,
    ) async {
      await _pump(tester, hud(), size: const Size(1920, 1080), tv: true);
      final corner = tester.getRect(find.byKey(const Key('ts')));
      expect(corner.left, closeTo(HzTv.safeHorizontal, 0.5));
      expect(corner.top, closeTo(HzTv.safeVertical, 0.5));
      expect(corner.width, closeTo(44 * HzTv.typeScale, 0.5));
    });
  });

  testWidgets('a round button says what it is and whether it is on', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      Scaffold(
        body: SwRoundButton(
          icon: Icons.volume_up_rounded,
          label: 'Töne',
          selected: true,
          onTap: () {},
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Töne')),
      matchesSemantics(
        label: 'Töne',
        isButton: true,
        isSelected: true,
        hasSelectedState: true,
        isEnabled: true,
        hasEnabledState: true,
        hasTapAction: true,
        isFocusable: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });
}
