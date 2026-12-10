import 'package:flutter/material.dart';
import 'package:horizont/horizont.dart';
import 'package:spielwerk/spielwerk.dart';

import 'games.dart';

void main() {
  registerHorizontLicenses();
  runApp(const ExampleApp());
}

/// The example page of Spielwerk: every flow and building block, for two
/// sample games, in German or English.
class ExampleApp extends StatefulWidget {
  /// Creates the app.
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  SwGame _game = rail;
  String _lang = 'de';
  bool _sound = true;
  bool _music = true;
  bool _kids = false;
  bool _tv = false;
  String? _pinned = 'career';

  /// Fires on every change, so the open sheet follows the page under it.
  final _changes = ValueNotifier(0);

  SwStrings get _s => SwStrings.of(_lang);

  bool get _de => _lang == 'de';

  void _set(VoidCallback change) {
    setState(change);
    _changes.value++;
  }

  @override
  void dispose() {
    _changes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spielwerk',
      debugShowCheckedModeBanner: false,
      theme: buildSpielwerkTheme(_game, Brightness.light),
      darkTheme: buildSpielwerkTheme(_game, Brightness.dark),
      builder: (context, child) => SwScope(tv: _tv, child: child!),
      home: Builder(builder: _start),
    );
  }

  List<SwMode> _modes(BuildContext context) => [
    SwMode(
      id: 'together',
      icon: Icons.people_rounded,
      label: _s.playTogether,
      subtitle: _de ? 'Mit einem Gerät in der Nähe' : 'With a device nearby',
      onTap: () => _pairing(context),
    ),
    SwMode(
      id: 'career',
      icon: Icons.map_rounded,
      label: _de ? 'Karriere' : 'Career',
      subtitle: _de ? 'Kurze Aufgaben mit Sternen' : 'Short tasks with stars',
      trailing: '12 ★',
      onTap: () => _round(context),
    ),
    SwMode(
      id: 'free',
      icon: Icons.construction_rounded,
      label: _de ? 'Freies Spiel' : 'Free play',
      subtitle: _de ? 'Ohne Ziel und Uhr' : 'No goal, no clock',
      onTap: () => _round(context),
    ),
  ];

  Widget _start(BuildContext context) {
    return SwStartPage(
      strings: _s,
      backdrop: SampleWorld(game: _game),
      subtitle: _de
          ? 'Die Beispielseite von Spielwerk'
          : 'The example page of Spielwerk',
      notice: _kids
          ? SwKidsNotice(strings: _s, onTap: () => _settings(context))
          : null,
      header: SegmentedButton<SwGame>(
        segments: [
          ButtonSegment(value: rail, label: Text(rail.name)),
          ButtonSegment(value: field, label: Text(field.name)),
        ],
        selected: {_game},
        showSelectedIcon: false,
        onSelectionChanged: (g) => _set(() => _game = g.first),
      ),
      modes: [
        for (final m in _modes(context))
          if (m.id == _pinned || m.id == 'free') m,
      ],
      moreSubtitle: _de ? 'Alle Spielarten' : 'Every way to play',
      onMore: () => showSwModes(
        context,
        strings: _s,
        listenable: _changes,
        modes: () => _modes(context).where((m) => m.id != 'free').toList(),
        pinned: () => _pinned,
        onPin: (id) => _set(() => _pinned = _pinned == id ? null : id),
      ),
      actions: [
        SwStartAction(
          icon: Icons.widgets_rounded,
          label: _de ? 'Bausteine' : 'Building blocks',
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => _Blocks(strings: _s))),
        ),
        SwStartAction(
          icon: Icons.help_outline_rounded,
          label: _s.intro,
          onTap: () => _intro(context),
        ),
        SwStartAction(
          icon: Icons.settings_rounded,
          label: _s.settings,
          onTap: () => _settings(context),
        ),
      ],
    );
  }

  void _settings(BuildContext context) => showSwSettings(
    context,
    listenable: _changes,
    strings: () => _s,
    settings: () => SwSettings(
      sound: _sound,
      onSound: (v) => _set(() => _sound = v),
      music: _music,
      onMusic: (v) => _set(() => _music = v),
      kids: _kids,
      kidsHint: _de
          ? 'Einfache Sprache, kein Zeitdruck'
          : 'Simple words, no time pressure',
      onKids: (v) => _set(() => _kids = v),
      language: _lang,
      onLanguage: (v) => _set(() => _lang = v),
      after: [
        SwitchListTile.adaptive(
          secondary: const Icon(Icons.tv_rounded),
          title: Text(_de ? 'Als Fernseher zeigen' : 'Show as a television'),
          value: _tv,
          onChanged: (v) => _set(() => _tv = v),
        ),
      ],
    ),
  );

  void _intro(BuildContext context) {
    final audiences = [
      SwAudience(
        id: 'kid',
        kids: true,
        icon: Icons.child_care_rounded,
        title: _de ? 'Ein Kind' : 'A child',
        subtitle: _de
            ? 'Einfache Sprache, kein Zeitdruck'
            : 'Simple words, no time pressure',
      ),
      SwAudience(
        id: 'adult',
        icon: Icons.person_rounded,
        title: _de ? 'Alle anderen' : 'Everybody else',
        subtitle: _de ? 'Das ganze Spiel' : 'The whole game',
      ),
    ];
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (route) => SwOnboarding(
          strings: _s,
          audiences: audiences,
          canSkip: true,
          backdrop: (_, stage) => SampleWorld(game: _game, stage: stage),
          pages: (a) => [
            SwIntroPage(
              icon: Icons.route_rounded,
              title: _de ? 'Ein Gedanke je Seite' : 'One thought a page',
              text: _de
                  ? 'Die Welt dahinter wächst mit jeder Seite mit.'
                  : 'The world behind grows with every page.',
            ),
            SwIntroPage(
              icon: Icons.touch_app_rounded,
              title: _de ? 'Nichts springt' : 'Nothing jumps',
              text: _de
                  ? 'Die Platte ist so hoch wie ihre längste Seite. Die '
                        'Knöpfe bleiben, wo der Daumen ist.'
                  : 'The plate is as tall as its longest page. The buttons '
                        'stay where the thumb is.',
            ),
            SwIntroPage(
              icon: Icons.flag_rounded,
              title: (a?.kids ?? false)
                  ? (_de ? 'Los geht’s!' : 'Off we go!')
                  : (_de ? 'Ans Werk' : 'To work'),
              text: _de ? 'Das war schon alles.' : 'That was all.',
            ),
          ],
          onDone: (a) {
            _set(() => _kids = a?.kids ?? _kids);
            Navigator.of(route).pop();
          },
        ),
      ),
    );
  }

  void _pairing(BuildContext context) {
    showSwPairing(
      context,
      strings: _s,
      options: [
        SwPairingOption(
          icon: Icons.wifi_tethering_rounded,
          title: _de ? 'Ich lade ein' : 'I invite',
          subtitle: _de
              ? 'Andere in der Nähe spielen bei dir mit.'
              : 'Others nearby join your game.',
          onTap: () => Navigator.of(
            context,
          ).push(MaterialPageRoute<void>(builder: (_) => _Host(strings: _s))),
        ),
        SwPairingOption(
          icon: Icons.tv_rounded,
          title: _de ? 'Am Fernseher spielen' : 'Play at the television',
          subtitle: _de
              ? 'Dein Handy wird zur Steuerung.'
              : 'Your phone becomes the controller.',
          onTap: () {},
        ),
      ],
      nearby: SwNearby(
        strings: _s,
        peers: [
          SwPeer(
            id: 'a',
            name: _de ? 'Annas iPad' : 'Anna’s iPad',
            detail: _de ? 'Freies Spiel · 2 von 4' : 'Free play · 2 of 4',
            icon: Icons.tablet_mac_rounded,
          ),
          SwPeer(
            id: 'b',
            name: _de ? 'Wohnzimmer' : 'Living room',
            detail: _de ? 'Fernseher · voll' : 'Television · full',
            icon: Icons.tv_rounded,
            joinable: false,
          ),
        ],
        onJoin: (_) {},
      ),
    );
  }

  void _round(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => _Round(game: _game, strings: _s),
    ),
  );
}

/// The screen that waits for players: code, picture, seats.
class _Host extends StatelessWidget {
  const _Host({required this.strings});

  final SwStrings strings;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(strings.playTogether)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SwSize.menuWide),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(HzSpace.s16),
            children: [
              SwCodeCard(
                code: 'UNM3C',
                strings: strings,
                qr: const Placeholder(),
                hint: 'spielwerk.example/UNM3C',
                onCopy: () {},
              ),
              const SizedBox(height: HzSpace.s16),
              SwSeats(
                strings: strings,
                seats: const [
                  SwSeat(label: '1', player: 'Daniel', own: true),
                  SwSeat(label: '2', player: 'Anna'),
                  SwSeat(label: '3'),
                  SwSeat(label: '4'),
                ],
              ),
              const SizedBox(height: HzSpace.s24),
              SwCodeField(strings: strings, onSubmitted: (_) {}, onScan: () {}),
            ],
          ),
        ),
      ),
    );
  }
}

/// A sample HUD in the frame: leave, values, speed, tools, a message.
class _Round extends StatefulWidget {
  const _Round({required this.game, required this.strings});

  final SwGame game;
  final SwStrings strings;

  @override
  State<_Round> createState() => _RoundState();
}

class _RoundState extends State<_Round> {
  int _tool = 0;
  bool _fast = false;

  @override
  Widget build(BuildContext context) {
    final c = HorizontTheme.of(context).colors;
    const tools = [
      (Icons.pan_tool_alt_rounded, 'Ansehen'),
      (Icons.route_rounded, 'Gleis'),
      (Icons.house_rounded, 'Bauen'),
      (Icons.delete_outline_rounded, 'Abriss'),
    ];
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          SampleWorld(game: widget.game),
          SwHud(
            topStart: SwRoundButton(
              icon: Icons.arrow_back_rounded,
              label: widget.strings.back,
              onTap: () => Navigator.of(context).pop(),
            ),
            top: SwPillRow(
              children: [
                SwValue(
                  icon: Icons.paid_rounded,
                  text: '1 240',
                  semanticLabel: '1240 Taler',
                  color: c.accentText,
                ),
                const SwValue(
                  icon: Icons.groups_rounded,
                  text: '86',
                  semanticLabel: '86 Bewohner',
                ),
                SwValue(
                  icon: Icons.favorite_rounded,
                  text: '72 %',
                  semanticLabel: 'Stimmung 72 Prozent',
                  color: c.positive,
                ),
              ],
            ),
            topEnd: SwRoundButton(
              icon: Icons.fast_forward_rounded,
              label: 'Tempo',
              selected: _fast,
              onTap: () => setState(() => _fast = !_fast),
            ),
            toast: const SwToast(
              icon: Icons.lightbulb_rounded,
              text: 'Ein Hinweis steht über der Leiste.',
            ),
            bottom: SwToolBar(
              tools: [
                for (final (i, t) in tools.indexed)
                  SwTool(
                    icon: t.$1,
                    label: t.$2,
                    selected: i == _tool,
                    onTap: () => setState(() => _tool = i),
                    badge: i == 2 ? '3' : null,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The building blocks on their own.
class _Blocks extends StatelessWidget {
  const _Blocks({required this.strings});

  final SwStrings strings;

  @override
  Widget build(BuildContext context) {
    final sw = SwTheme.of(context);
    final c = HorizontTheme.of(context).colors;
    Widget head(String text) => Padding(
      padding: const EdgeInsets.only(top: HzSpace.s24, bottom: HzSpace.s8),
      child: Kennung(text),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Bausteine')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: SwSize.menuWide),
          child: ListView(
            padding: const EdgeInsets.all(HzSpace.s16),
            children: [
              // The house voice, kept for the name on the start page.
              Text(sw.game.name, style: sw.wordmark),
              Text(sw.game.display.write('Überschrift'), style: sw.headline),
              Text('Titel einer Platte', style: sw.title),
              head('Platte'),
              const SwPlate(child: Text('Eine Platte schwebt über der Welt.')),
              head('Pille und Werte'),
              Wrap(
                spacing: HzSpace.s8,
                runSpacing: HzSpace.s8,
                children: [
                  SwPill(
                    icon: Icons.paid_rounded,
                    text: '1 240',
                    semanticLabel: '1240 Taler',
                    color: c.accentText,
                  ),
                  const SwPill(
                    icon: Icons.schedule_rounded,
                    text: '02:41',
                    semanticLabel: 'Zeit 2 Minuten 41',
                  ),
                  SwRoundButton(
                    icon: Icons.pause_rounded,
                    label: 'Pause',
                    onTap: () {},
                  ),
                  SwRoundButton(
                    icon: Icons.volume_up_rounded,
                    label: strings.sound,
                    selected: true,
                    onTap: () {},
                  ),
                ],
              ),
              head('Karte'),
              SwCard(
                icon: Icons.map_rounded,
                title: 'Eine Karte',
                subtitle: 'Zeichen, Name, eine Zeile, ein Wert',
                trailingText: '12 ★',
                onTap: () {},
              ),
              SwCard(
                icon: Icons.push_pin_rounded,
                title: 'Die Auswahl',
                subtitle: 'Tönung und Akzentlinie',
                selected: true,
                onTap: () {},
              ),
              head('Hinweis'),
              const Align(
                alignment: Alignment.centerLeft,
                child: SwToast(
                  icon: Icons.lightbulb_rounded,
                  text: 'Geht von selbst wieder weg.',
                ),
              ),
              head('Werkzeugleiste'),
              SwToolBar(
                tools: [
                  SwTool(
                    icon: Icons.pan_tool_alt_rounded,
                    label: 'Ansehen',
                    selected: true,
                    onTap: () {},
                  ),
                  SwTool(
                    icon: Icons.route_rounded,
                    label: 'Gleis',
                    onTap: () {},
                  ),
                  SwTool(
                    icon: Icons.undo_rounded,
                    label: 'Zurück',
                    enabled: false,
                    onTap: () {},
                  ),
                ],
              ),
              head('Kindermodus'),
              Align(
                alignment: Alignment.centerLeft,
                child: SwKidsNotice(strings: strings),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
