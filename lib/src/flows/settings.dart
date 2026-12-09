import 'package:flutter/material.dart';
import 'package:horizont/horizont.dart';

import '../strings.dart';
import '../theme.dart';
import '../widgets/plate.dart';

/// The settings every game shares, as values and what to do when the
/// player changes one. A row is left out when its callback is `null`.
@immutable
class SwSettings {
  /// Creates the settings.
  const SwSettings({
    this.sound = true,
    this.onSound,
    this.music = true,
    this.onMusic,
    this.kids = false,
    this.onKids,
    this.kidsHint,
    this.language,
    this.languages = const ['de', 'en'],
    this.onLanguage,
    this.before = const [],
    this.after = const [],
  });

  /// Whether sound effects play.
  final bool sound;

  /// Switches sound effects.
  final ValueChanged<bool>? onSound;

  /// Whether music plays.
  final bool music;

  /// Switches the music.
  final ValueChanged<bool>? onMusic;

  /// Whether the kids' mode is on.
  final bool kids;

  /// Switches the kids' mode. The game decides what stands behind it, and
  /// whether switching it off asks a parent first; the switch only follows
  /// [kids].
  final ValueChanged<bool>? onKids;

  /// What the kids' mode changes in this game, in one line.
  final String? kidsHint;

  /// The current language code.
  final String? language;

  /// The language codes to choose from.
  final List<String> languages;

  /// Changes the language.
  final ValueChanged<String>? onLanguage;

  /// The game's own rows above the shared ones (an account, a purchase).
  final List<Widget> before;

  /// The game's own rows below the shared ones (legal, licences).
  final List<Widget> after;
}

/// The settings as a list of labelled rows: sound, music, kids' mode,
/// language, in this order in every game. Put it in a sheet with
/// [showSwSettings] or on a page of its own.
class SwSettingsList extends StatelessWidget {
  /// Creates the list.
  const SwSettingsList({
    required this.settings,
    required this.strings,
    super.key,
  });

  /// The values and callbacks.
  final SwSettings settings;

  /// The shared words.
  final SwStrings strings;

  @override
  Widget build(BuildContext context) {
    final s = settings;
    return ListView(
      shrinkWrap: true,
      children: [
        ...s.before,
        if (s.onSound != null)
          SwitchListTile.adaptive(
            secondary: const Icon(Icons.volume_up_rounded),
            title: Text(strings.sound),
            value: s.sound,
            onChanged: s.onSound,
          ),
        if (s.onMusic != null)
          SwitchListTile.adaptive(
            secondary: const Icon(Icons.music_note_rounded),
            title: Text(strings.music),
            value: s.music,
            onChanged: s.onMusic,
          ),
        if (s.onKids != null)
          SwitchListTile.adaptive(
            secondary: const Icon(Icons.child_care_rounded),
            title: Text(strings.kidsMode),
            subtitle: s.kidsHint == null
                ? null
                : Text(
                    s.kidsHint!,
                    style: horizontTextStyle(
                      HzType.caption,
                      HorizontTheme.of(context).colors.textMuted,
                    ),
                  ),
            value: s.kids,
            onChanged: s.onKids,
          ),
        if (s.onLanguage != null && s.language != null)
          ListTile(
            leading: const Icon(Icons.translate_rounded),
            title: Text(strings.language),
            trailing: SegmentedButton<String>(
              segments: [
                for (final l in s.languages)
                  ButtonSegment(value: l, label: Text(l.toUpperCase())),
              ],
              selected: {s.language!},
              showSelectedIcon: false,
              onSelectionChanged: (l) => s.onLanguage!(l.first),
            ),
          ),
        ...s.after,
      ],
    );
  }
}

/// Opens the settings as a sheet. [settings] is called again whenever
/// [listenable] fires, so the switches follow the game's state.
Future<void> showSwSettings(
  BuildContext context, {
  required SwSettings Function() settings,
  required SwStrings Function() strings,
  Listenable? listenable,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (sheet) => SafeArea(
    child: ListenableBuilder(
      listenable: listenable ?? Listenable.merge(const []),
      builder: (sheet, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HzSpace.s16),
            child: Text(strings().settings, style: SwTheme.of(sheet).title),
          ),
          Flexible(
            child: SwSettingsList(settings: settings(), strings: strings()),
          ),
        ],
      ),
    ),
  ),
);

/// The quiet line that says the kids' mode is on, for the start page: a
/// parent has to see it without opening the settings, and a child must not
/// read it as something missing.
class SwKidsNotice extends StatelessWidget {
  /// Creates the line.
  const SwKidsNotice({required this.strings, this.onTap, super.key});

  /// The shared words.
  final SwStrings strings;

  /// Opens the settings.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = HorizontTheme.of(context).colors;
    return SwPlate(
      radius: 999,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: HzSpace.s12, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.child_care_rounded, size: 18, color: c.textMuted),
          const SizedBox(width: 6),
          Text(
            strings.kidsModeOn,
            style: horizontTextStyle(HzType.caption, c.textMuted),
          ),
        ],
      ),
    );
  }
}
