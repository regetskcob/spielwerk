import 'package:flutter/material.dart';
import 'package:horizont/horizont.dart';

import '../strings.dart';
import '../theme.dart';
import '../widgets/cards.dart';
import '../widgets/plate.dart';
import '../widgets/scaled.dart';

/// One answer to "who is playing?": a child, an adult, or whatever
/// audiences a game tells apart.
@immutable
class SwAudience {
  /// Creates an audience.
  const SwAudience({
    required this.id,
    required this.title,
    required this.subtitle,
    this.kids = false,
    this.face,
    this.icon,
  });

  /// Stable name the game stores.
  final String id;

  /// "A child", "An adult".
  final String title;

  /// What changes with this answer, in one line.
  final String subtitle;

  /// Whether this answer switches the kids' mode on.
  final bool kids;

  /// The figure that leads this audience through the game.
  final Widget? face;

  /// A sign instead of a [face].
  final IconData? icon;
}

/// One page of the introduction.
@immutable
class SwIntroPage {
  /// Creates a page.
  const SwIntroPage({required this.title, required this.text, this.icon});

  /// The headline, a few words.
  final String title;

  /// One or two sentences.
  final String text;

  /// The sign of the page, when no figure speaks.
  final IconData? icon;
}

/// The introduction of a game: first "who is playing?", then a handful of
/// pages, each one thought, while the world behind grows along.
///
/// The plate keeps the height of its tallest page, so the buttons stay
/// where the thumb is. The first step can be left out ([audiences] empty),
/// and the whole introduction can be skipped from the second visit on
/// ([canSkip]).
class SwOnboarding extends StatefulWidget {
  /// Creates the introduction.
  const SwOnboarding({
    required this.pages,
    required this.onDone,
    required this.strings,
    this.audiences = const [],
    this.audience,
    this.backdrop,
    this.canSkip = false,
    this.onPage,
    this.onChoose,
    this.extra,
    super.key,
  });

  /// The answers to "who is playing?"; empty skips the question.
  final List<SwAudience> audiences;

  /// The audience chosen earlier: with it the question is skipped unless
  /// the player goes back to it.
  final SwAudience? audience;

  /// The pages for an audience (`null` when the game asks nothing).
  final List<SwIntroPage> Function(SwAudience? audience) pages;

  /// The world behind page [stage] (0 is the question), growing with it.
  final Widget Function(BuildContext context, int stage)? backdrop;

  /// Called at the end, or when skipped, with the chosen audience.
  final ValueChanged<SwAudience?> onDone;

  /// Whether a skip button is shown.
  final bool canSkip;

  /// Called when a page comes up (0 is the first after the question), for
  /// a game that reads its pages aloud. `page` is -1 on the question.
  final void Function(SwAudience? audience, int page)? onPage;

  /// Asked when an answer to "who is playing?" is tapped, before the pages
  /// open; `false` keeps the question up. For a game that lets only a
  /// grown-up leave its kids mode: it asks right here, at the choice, not
  /// after the last page.
  final Future<bool> Function(SwAudience audience)? onChoose;

  /// A control beside "skip" on the pages (hear it again).
  final Widget Function(BuildContext context, SwAudience? audience, int page)?
  extra;

  /// The shared words.
  final SwStrings strings;

  @override
  State<SwOnboarding> createState() => _SwOnboardingState();
}

class _SwOnboardingState extends State<SwOnboarding> {
  late SwAudience? _audience = widget.audience;
  late bool _asking = widget.audiences.isNotEmpty && widget.audience == null;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    if (!_asking) widget.onPage?.call(_audience, 0);
  }

  void _go(VoidCallback change) {
    setState(change);
    widget.onPage?.call(_audience, _asking ? -1 : _page);
  }

  Future<void> _choose(SwAudience a) async {
    final allowed = await widget.onChoose?.call(a) ?? true;
    if (!allowed || !mounted) return;
    _go(() {
      _audience = a;
      _asking = false;
      _page = 0;
    });
  }

  void _back() => _go(() {
    if (_page > 0) {
      _page--;
    } else if (widget.audiences.isNotEmpty) {
      _asking = true;
    }
  });

  @override
  Widget build(BuildContext context) {
    final sw = SwTheme.of(context);
    final hz = HorizontTheme.of(context);
    final s = widget.strings;
    final pages = widget.pages(_audience);
    final last = _page >= pages.length - 1;
    final stage = _asking ? 0 : _page + 1;

    final Widget body;
    if (_asking) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.whoPlays, style: sw.title, textAlign: TextAlign.center),
          const SizedBox(height: HzSpace.s8),
          for (final a in widget.audiences)
            SwCard(
              leading: a.face,
              icon: a.face == null ? (a.icon ?? Icons.person_rounded) : null,
              title: a.title,
              subtitle: a.subtitle,
              selected: a.id == _audience?.id,
              onTap: () => _choose(a),
            ),
          const SizedBox(height: HzSpace.s4),
          Text(
            s.whoPlaysHint,
            textAlign: TextAlign.center,
            style: horizontTextStyle(HzType.caption, hz.colors.textMuted),
          ),
        ],
      );
    } else {
      Widget page(SwIntroPage p) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_audience?.face case final face?)
            face
          else if (p.icon != null)
            Icon(p.icon, size: 40, color: hz.colors.accentText),
          const SizedBox(height: HzSpace.s12),
          Text(p.title, style: sw.title, textAlign: TextAlign.center),
          const SizedBox(height: HzSpace.s8),
          Text(
            p.text,
            textAlign: TextAlign.center,
            style: horizontTextStyle(HzType.body, hz.colors.text),
          ),
        ],
      );
      body = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Every page is laid out, one is shown: the plate is as tall as
          // the tallest and does not move between pages.
          IndexedStack(
            index: _page,
            alignment: Alignment.center,
            children: [for (final p in pages) page(p)],
          ),
          const SizedBox(height: HzSpace.s16),
          Semantics(
            label: '${_page + 1} / ${pages.length}',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < pages.length; i++)
                  AnimatedContainer(
                    duration: resolveMotion(context, HzMotion.base),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _page ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? hz.colors.accent
                          : hz.colors.lineStrong,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: HzSpace.s16),
          Row(
            children: [
              // The place of "back" stays when there is nothing to go back
              // to, so "next" does not jump.
              Expanded(
                child: Visibility(
                  visible: _page > 0 || widget.audiences.isNotEmpty,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: OutlinedButton(onPressed: _back, child: Text(s.back)),
                ),
              ),
              const SizedBox(width: HzSpace.s12),
              Expanded(
                child: FilledButton(
                  autofocus: true,
                  onPressed: last
                      ? () => widget.onDone(_audience)
                      : () => _go(() => _page++),
                  child: Text(last ? s.done : s.next),
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.backdrop case final b?)
            SwBackdrop(child: b(context, stage))
          else
            ColoredBox(color: hz.colors.bg),
          SwScaled(
            builder: (context, form, size, margin) => Padding(
              padding: margin + const EdgeInsets.all(HzSpace.s12),
              child: Stack(
                children: [
                  Align(
                    alignment: form == SwForm.phone
                        ? Alignment.bottomCenter
                        : Alignment.center,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: form.menuWidth),
                      child: SingleChildScrollView(
                        child: SwPlate(
                          radius: SwRadius.stage,
                          padding: const EdgeInsets.all(HzSpace.s24),
                          child: body,
                        ),
                      ),
                    ),
                  ),
                  if (!_asking && (widget.canSkip || widget.extra != null))
                    Align(
                      alignment: AlignmentDirectional.topEnd,
                      child: SwPlate(
                        radius: 999,
                        padding: EdgeInsets.zero,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.extra case final extra?)
                              extra(context, _audience, _page),
                            if (widget.canSkip)
                              TextButton(
                                onPressed: () => widget.onDone(_audience),
                                child: Text(s.skip),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
