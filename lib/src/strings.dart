import 'package:flutter/widgets.dart';

/// The words of the shared flows. They are the same in every game, so they
/// live here, in German and English; a game passes [SwStrings.de] or
/// [SwStrings.en] after its own language switch, or its own set.
@immutable
class SwStrings {
  /// Creates a set of words.
  const SwStrings({
    required this.back,
    required this.next,
    required this.done,
    required this.skip,
    required this.close,
    required this.moreModes,
    required this.pinHint,
    required this.pin,
    required this.unpin,
    required this.whoPlays,
    required this.whoPlaysHint,
    required this.settings,
    required this.sound,
    required this.music,
    required this.language,
    required this.kidsMode,
    required this.kidsModeOn,
    required this.intro,
    required this.playTogether,
    required this.nearby,
    required this.searching,
    required this.nobodyNearby,
    required this.join,
    required this.enterCode,
    required this.code,
    required this.scan,
    required this.seatFree,
    required this.seatTaken,
    required this.you,
    required this.connected,
  });

  /// German.
  static const de = SwStrings(
    back: 'Zurück',
    next: 'Weiter',
    done: 'Los geht’s',
    skip: 'Überspringen',
    close: 'Schließen',
    moreModes: 'Weitere Spielarten',
    pinHint: 'Mit der Nadel heftest du eine Spielart auf die Startseite.',
    pin: 'Auf die Startseite heften',
    unpin: 'Von der Startseite lösen',
    whoPlays: 'Wer spielt?',
    whoPlaysHint: 'Du kannst das später in den Einstellungen ändern.',
    settings: 'Einstellungen',
    sound: 'Töne',
    music: 'Musik',
    language: 'Sprache',
    kidsMode: 'Kindermodus',
    kidsModeOn: 'Kindermodus ist an',
    intro: 'Einführung',
    playTogether: 'Zusammen spielen',
    nearby: 'In der Nähe',
    searching: 'Suche in der Nähe …',
    nobodyNearby: 'Noch niemand in der Nähe.',
    join: 'Beitreten',
    enterCode: 'Code eingeben',
    code: 'Code',
    scan: 'Code scannen',
    seatFree: 'frei',
    seatTaken: 'verbunden',
    you: 'du',
    connected: 'Verbunden',
  );

  /// English.
  static const en = SwStrings(
    back: 'Back',
    next: 'Next',
    done: 'Let’s go',
    skip: 'Skip',
    close: 'Close',
    moreModes: 'More ways to play',
    pinHint: 'The pin puts a mode on the start page.',
    pin: 'Pin to the start page',
    unpin: 'Remove from the start page',
    whoPlays: 'Who is playing?',
    whoPlaysHint: 'You can change this later in the settings.',
    settings: 'Settings',
    sound: 'Sounds',
    music: 'Music',
    language: 'Language',
    kidsMode: 'Kids’ mode',
    kidsModeOn: 'Kids’ mode is on',
    intro: 'Introduction',
    playTogether: 'Play together',
    nearby: 'Nearby',
    searching: 'Searching nearby …',
    nobodyNearby: 'Nobody nearby yet.',
    join: 'Join',
    enterCode: 'Enter a code',
    code: 'Code',
    scan: 'Scan a code',
    seatFree: 'free',
    seatTaken: 'connected',
    you: 'you',
    connected: 'Connected',
  );

  /// The set for a language code; everything but German reads English.
  static SwStrings of(String languageCode) => languageCode == 'de' ? de : en;

  // The fields are the words themselves; their names say where they stand.
  // ignore_for_file: public_member_api_docs
  final String back, next, done, skip, close;
  final String moreModes, pinHint, pin, unpin;
  final String whoPlays, whoPlaysHint;
  final String settings, sound, music, language, kidsMode, kidsModeOn, intro;
  final String playTogether, nearby, searching, nobodyNearby, join;
  final String enterCode, code, scan, seatFree, seatTaken, you, connected;
}
