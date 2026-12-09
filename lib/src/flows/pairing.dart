import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horizont/horizont.dart';

import '../strings.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/plate.dart';

/// One way to get together: invite, join, build at the television.
@immutable
class SwPairingOption {
  /// Creates an option.
  const SwPairingOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  /// The sign.
  final IconData icon;

  /// "Share my town", "Join", "Play at the television".
  final String title;

  /// What happens, in one line.
  final String subtitle;

  /// Starts it; the sheet is closed first.
  final VoidCallback onTap;
}

/// The sheet behind "play together": the roles a player can take, and under
/// them whatever is already [nearby], so joining is one tap when somebody
/// in the room has started.
Future<void> showSwPairing(
  BuildContext context, {
  required List<SwPairingOption> options,
  required SwStrings strings,
  String? title,
  Widget? nearby,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (sheet) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        HzSpace.s16,
        0,
        HzSpace.s16,
        HzSpace.s16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title ?? strings.playTogether, style: SwTheme.of(sheet).title),
          const SizedBox(height: HzSpace.s8),
          for (final o in options)
            SwCard(
              icon: o.icon,
              title: o.title,
              subtitle: o.subtitle,
              onTap: () {
                Navigator.of(sheet).pop();
                o.onTap();
              },
            ),
          if (nearby != null) ...[const SizedBox(height: HzSpace.s12), nearby],
        ],
      ),
    ),
  ),
);

/// A device, a room or a player found nearby.
@immutable
class SwPeer {
  /// Creates a peer.
  const SwPeer({
    required this.id,
    required this.name,
    this.detail,
    this.icon = Icons.devices_rounded,
    this.joinable = true,
  });

  /// Stable name of the peer.
  final String id;

  /// What the player calls it: a device name, a room, a call sign.
  final String name;

  /// One line more: the mode, "2 of 4", "full".
  final String? detail;

  /// A sign for the kind of device or room.
  final IconData icon;

  /// Whether it can be joined now.
  final bool joinable;
}

/// What is nearby: a head with a quiet sign of the search, then one card
/// per peer. The list keeps one row of height while it is empty, so a peer
/// that turns up does not push the page.
class SwNearby extends StatelessWidget {
  /// Creates the list.
  const SwNearby({
    required this.peers,
    required this.onJoin,
    required this.strings,
    this.searching = true,
    this.title,
    this.emptyHint,
    super.key,
  });

  /// What was found, nearest or newest first.
  final List<SwPeer> peers;

  /// Joins a peer.
  final ValueChanged<SwPeer> onJoin;

  /// Whether the search is running.
  final bool searching;

  /// The head; "Nearby" by default.
  final String? title;

  /// The line shown while nothing was found; says how the other side
  /// becomes visible.
  final String? emptyHint;

  /// The shared words.
  final SwStrings strings;

  @override
  Widget build(BuildContext context) {
    final c = HorizontTheme.of(context).colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _Mark(title ?? strings.nearby)),
            if (searching)
              Semantics(
                label: strings.searching,
                child: SizedBox.square(
                  dimension: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: c.textMuted,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: HzSpace.s4),
        if (peers.isEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 76),
            child: Center(
              child: Text(
                emptyHint ?? strings.nobodyNearby,
                textAlign: TextAlign.center,
                style: horizontTextStyle(HzType.callout, c.textMuted),
              ),
            ),
          )
        else
          for (final p in peers)
            SwCard(
              icon: p.icon,
              title: p.name,
              subtitle: p.detail,
              onTap: p.joinable ? () => onJoin(p) : null,
              trailing: p.joinable
                  ? Padding(
                      padding: const EdgeInsets.only(right: HzSpace.s4),
                      child: Text(
                        strings.join,
                        style: horizontTextStyle(
                          HzType.label,
                          c.accentText,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    )
                  : null,
            ),
      ],
    );
  }
}

/// The code of a screen that waits for players: large, in the measured
/// voice, with the picture to scan beside it and one line that says what
/// to do with it.
///
/// [qr] is the game's own widget (the package draws none, so a game
/// without a camera flow carries no QR dependency).
class SwCodeCard extends StatelessWidget {
  /// Creates the card.
  const SwCodeCard({
    required this.code,
    required this.strings,
    this.qr,
    this.hint,
    this.onCopy,
    super.key,
  });

  /// The code, as typed.
  final String code;

  /// The picture to scan.
  final Widget? qr;

  /// What to do with the code, in one line.
  final String? hint;

  /// Called after the code was copied (tap on the code).
  final VoidCallback? onCopy;

  /// The shared words.
  final SwStrings strings;

  @override
  Widget build(BuildContext context) {
    final hz = HorizontTheme.of(context);
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Mark(strings.code),
        Semantics(
          label: '${strings.code} ${code.split('').join(' ')}',
          button: onCopy != null ? true : null,
          child: ExcludeSemantics(
            child: InkWell(
              onTap: onCopy == null
                  ? null
                  : () async {
                      await Clipboard.setData(ClipboardData(text: code));
                      onCopy!();
                    },
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  code,
                  maxLines: 1,
                  style: hz.data.copyWith(
                    fontSize: 34,
                    height: 40 / 34,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 4,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (hint case final h?)
          Text(
            h,
            style: horizontTextStyle(HzType.callout, hz.colors.textMuted),
          ),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: hz.colors.sunken,
        borderRadius: BorderRadius.circular(SwRadius.plate),
        border: Border.all(color: hz.colors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(HzSpace.s16),
        child: Row(
          children: [
            Expanded(child: text),
            if (qr != null) ...[
              const SizedBox(width: HzSpace.s16),
              // A code to scan is always dark on white, whatever the theme.
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFFFF),
                  borderRadius: BorderRadius.circular(HzSoft.control),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(HzSpace.s8),
                  child: SizedBox.square(dimension: 112, child: qr),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The field for a code somebody reads out, with the camera beside it.
class SwCodeField extends StatefulWidget {
  /// Creates the field.
  const SwCodeField({
    required this.onSubmitted,
    required this.strings,
    this.length = 5,
    this.onScan,
    this.error,
    super.key,
  });

  /// Number of characters in a code.
  final int length;

  /// Called with the code in capitals once it is complete or sent.
  final ValueChanged<String> onSubmitted;

  /// Opens the camera; without it no camera button is shown.
  final VoidCallback? onScan;

  /// Why the last code did not work.
  final String? error;

  /// The shared words.
  final SwStrings strings;

  @override
  State<SwCodeField> createState() => _SwCodeFieldState();
}

class _SwCodeFieldState extends State<SwCodeField> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final code = _text.text.trim().toUpperCase();
    if (code.length == widget.length) widget.onSubmitted(code);
  }

  @override
  Widget build(BuildContext context) {
    final hz = HorizontTheme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: _text,
            style: hz.data.copyWith(letterSpacing: 3),
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: widget.length,
            textInputAction: TextInputAction.go,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
            ],
            decoration: InputDecoration(
              labelText: widget.strings.enterCode,
              errorText: widget.error,
              counterText: '',
            ),
            onChanged: (v) {
              if (v.length == widget.length) _send();
            },
            onSubmitted: (_) => _send(),
          ),
        ),
        if (widget.onScan != null) ...[
          const SizedBox(width: HzSpace.s8),
          IconButton.outlined(
            tooltip: widget.strings.scan,
            onPressed: widget.onScan,
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
        ],
      ],
    );
  }
}

/// A place at a shared screen: a half of the television, a pad, a pilot.
@immutable
class SwSeat {
  /// Creates a seat.
  const SwSeat({
    required this.label,
    this.player,
    this.color,
    this.own = false,
  });

  /// The name of the place: "left", "pilot 2".
  final String label;

  /// Who sits there; `null` while it is free.
  final String? player;

  /// The colour of the place in the game (a team, a half).
  final Color? color;

  /// Whether this is the place of the device showing the row.
  final bool own;
}

/// The places at a shared screen as a row of pills: which are taken, by
/// whom, and which is one's own. Free and taken differ in word and sign,
/// not only in colour.
class SwSeats extends StatelessWidget {
  /// Creates the row.
  const SwSeats({required this.seats, required this.strings, super.key});

  /// The places from start to end.
  final List<SwSeat> seats;

  /// The shared words.
  final SwStrings strings;

  @override
  Widget build(BuildContext context) {
    final hz = HorizontTheme.of(context);
    final c = hz.colors;
    return Wrap(
      spacing: HzSpace.s8,
      runSpacing: HzSpace.s8,
      alignment: WrapAlignment.center,
      children: [
        for (final seat in seats)
          Semantics(
            label:
                '${seat.label}: ${seat.player ?? strings.seatFree}'
                '${seat.own ? ', ${strings.you}' : ''}',
            child: ExcludeSemantics(
              child: SwPlate(
                radius: 999,
                padding: const EdgeInsets.symmetric(
                  horizontal: HzSpace.s12,
                  vertical: HzSpace.s8,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      seat.player == null
                          ? Icons.radio_button_unchecked_rounded
                          : Icons.check_circle_rounded,
                      size: 18,
                      color: seat.player == null
                          ? c.textMuted
                          : (seat.color ?? c.positive),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      seat.label,
                      style: horizontTextStyle(
                        HzType.label,
                        c.text,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      seat.player ?? strings.seatFree,
                      style: horizontTextStyle(
                        HzType.label,
                        seat.player == null ? c.textMuted : c.text,
                      ),
                    ),
                    if (seat.own) ...[
                      const SizedBox(width: 6),
                      Text(
                        strings.you,
                        style: horizontTextStyle(
                          HzType.caption,
                          c.accentText,
                        ).copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A small heading inside a pairing block, written as it stands. Not
/// Horizont's `Kennung`: Spielwerk sets nothing in capitals.
class _Mark extends StatelessWidget {
  const _Mark(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = HorizontTheme.of(context).colors;
    return Text(
      text,
      style: horizontTextStyle(
        HzType.caption,
        c.textMuted,
      ).copyWith(fontWeight: FontWeight.w600),
    );
  }
}
