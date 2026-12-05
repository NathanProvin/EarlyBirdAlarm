import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../birds.dart';
import '../cards.dart';
import '../l10n/app_localizations.dart';
import 'booster.dart';
import 'card.dart';
import 'collection.dart';

/// Several cards won at once (a duel, a trade; 2026-12-05, user: swiping a pager of
/// flipped cards wasn't found): a pile face down. The top card follows the finger;
/// pulled far enough and let go, it snaps back to the middle and flips with its
/// rarity's sparkles (CardFlip). Face up, a fling sends it away and the next one comes
/// up; a tap does the same as a swipe. After the last: all the cards, small, then Done.
class CardStack extends StatefulWidget {
  const CardStack({required this.cards, required this.onDone, super.key});
  final List<CardData> cards;
  final VoidCallback onDone;

  @override
  State<CardStack> createState() => _CardStackState();
}

class _CardStackState extends State<CardStack> with TickerProviderStateMixin {
  // A card of a bird this phone doesn't know yet can't be drawn (it is kept).
  late final _cards = [
    for (final c in widget.cards)
      if (birdById(c.birdId) != null) c,
  ];
  int _top = 0; // the card on top: the next to reveal, or the one face up
  bool _faceUp = false;
  bool _done = false; // all seen: the summary
  Offset _drag = Offset.zero;
  bool _held = false;
  bool _armed = false; // pulled past the threshold (felt once)
  late final _move = AnimationController(vsync: this);
  late final _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);
  Size _card = Size.zero;

  double get _threshold => _card.width * 0.38;

  /// 0 at rest, 1 once the top card is pulled to the threshold.
  double get _pull => (_drag.distance / max(1, _threshold)).clamp(0.0, 1.0);

  @override
  void dispose() {
    _move.dispose();
    _bob.dispose();
    super.dispose();
  }

  /// Moves the top card from where it is to [to], then [then].
  void _animate(
    Offset to, {
    required Duration duration,
    required Curve curve,
    VoidCallback? then,
  }) {
    final from = _drag;
    _move
      ..stop()
      ..duration = duration;
    final curved = CurvedAnimation(parent: _move, curve: curve);
    void tick() =>
        setState(() => _drag = Offset.lerp(from, to, curved.value) ?? to);
    _move.addListener(tick);
    final run = _move.forward(from: 0)
      ..whenCompleteOrCancel(() {
        _move.removeListener(tick);
        curved.dispose();
      });
    // Only once it got there: a finger catching the card cancels the rest.
    run.then((_) {
      if (mounted) then?.call();
    });
  }

  void _start(DragStartDetails _) {
    _move.stop();
    _held = true;
    _armed = false;
    HapticFeedback.selectionClick();
  }

  void _update(DragUpdateDetails d) {
    setState(() => _drag += d.delta);
    if (!_armed && _pull >= 1) {
      _armed = true;
      HapticFeedback.lightImpact(); // let go now: it turns / it goes
    } else if (_armed && _pull < 1) {
      _armed = false;
    }
  }

  void _end(DragEndDetails d) {
    _held = false;
    final v = d.velocity.pixelsPerSecond;
    final far = _pull >= 1 || v.distance > 900;
    if (!far) {
      _animate(
        Offset.zero,
        duration: const Duration(milliseconds: 380),
        curve: Curves.elasticOut,
      );
    } else if (!_faceUp) {
      _reveal();
    } else {
      _fling(v.distance > 900 ? v : _drag);
    }
  }

  /// The top card back to the middle, then over.
  void _reveal() => _animate(
    Offset.zero,
    duration: const Duration(milliseconds: 240),
    curve: Curves.easeOutBack,
    then: () => setState(() => _faceUp = true),
  );

  /// The card face up sent off screen towards [direction], then the next one.
  void _fling(Offset direction) {
    HapticFeedback.mediumImpact();
    final dir = direction.distance == 0
        ? const Offset(1, -0.2)
        : direction / direction.distance;
    final away = dir * (_card.longestSide * 2.4);
    _animate(
      away,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeIn,
      then: _next,
    );
  }

  void _next() => setState(() {
    _drag = Offset.zero;
    _faceUp = false;
    if (_top + 1 < _cards.length) {
      _top++;
    } else {
      _done = true;
    }
  });

  /// A tap: the same as a swipe.
  void _tap() {
    if (_move.isAnimating) return;
    _faceUp ? _fling(const Offset(1, -0.25)) : _reveal();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    if (_cards.isEmpty) return _Summary(cards: _cards, onDone: widget.onDone);
    if (_done) return _Summary(cards: _cards, onDone: widget.onDone);
    final text = Theme.of(context).textTheme;
    final left = _cards.length - _top;
    return Column(
      children: [
        // "2 / 5" and Skip (every card is already in the collection).
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text('${_top + 1} / ${_cards.length}', style: text.titleMedium),
              const Spacer(),
              if (left > 1 || !_faceUp)
                TextButton(
                  onPressed: () => setState(() => _done = true),
                  child: Text(l.skip),
                ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final h = min(box.maxHeight * 0.86, box.maxWidth * 0.8 / 0.68);
              _card = Size(h * 0.68, h);
              return Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  // The rest of the pile, deepest first; it rises a step as the top
                  // card is pulled away.
                  for (var k = min(3, left - 1); k >= 1; k--)
                    _layer(k - _pull, const CardBack()),
                  _topCard(),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Row(
              key: ValueKey(_faceUp),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _faceUp ? Icons.swipe : Icons.swipe_up,
                  size: 20,
                  color: text.bodyMedium?.color?.withValues(alpha: 0.7),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _faceUp
                        ? (left > 1 ? l.stackNext : l.stackAll)
                        : l.stackReveal,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(
                      color: text.bodyMedium?.color?.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// A card of the pile [depth] steps down (fractional while the top one moves): lower,
  /// smaller, a little askew, its edge showing below the one above.
  Widget _layer(double depth, Widget child) {
    final d = depth.clamp(0.0, 3.0);
    final askew = (d.round().isEven ? -1 : 1) * 0.035 * d;
    return Transform.translate(
      offset: Offset(0, 10 * d),
      child: Transform.rotate(
        angle: askew,
        child: Transform.scale(
          scale: 1 - 0.045 * d,
          child: SizedBox.fromSize(
            size: _card,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    blurRadius: 10,
                    offset: Offset(0, 4),
                    color: Colors.black26,
                  ),
                ],
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  /// The top card: face down (bobbing gently until touched) or face up, following the
  /// finger, turned a little by how far it is pulled sideways.
  Widget _topCard() {
    final card = _cards[_top];
    final bird = birdById(card.birdId)!;
    final rarity = card.rarity ?? bird.rarity;
    final face = _faceUp
        ? CardTilt(
            key: ValueKey('tilt$_top'),
            shine: cardTiers.indexOf(rarity) >= cardTiers.indexOf('epic'),
            shineAfter: const Duration(milliseconds: 1100),
            child: CardFlip(
              key: ValueKey(_top),
              rarity: rarity,
              kind: bird.photoOf(card.photo).kind,
              child: BirdCardView(bird: bird, card: card),
            ),
          )
        : const CardBack();
    return AnimatedBuilder(
      animation: _bob,
      builder: (context, child) {
        // Face down and untouched, it floats a little: something to pick up.
        final idle =
            !_faceUp && !_held && !_move.isAnimating && _drag == Offset.zero;
        final bob = idle ? -6 * Curves.easeInOut.transform(_bob.value) : 0.0;
        return Transform.translate(
          offset: _drag + Offset(0, bob),
          child: Transform.rotate(
            angle: (_drag.dx / max(1, _card.width)) * 0.35,
            child: Transform.scale(scale: _held ? 1.04 : 1, child: child),
          ),
        );
      },
      child: Semantics(
        button: true,
        label: _faceUp
            ? bird.nameIn(AppLocalizations.of(context).localeName)
            : AppLocalizations.of(context).stackReveal,
        child: GestureDetector(
          onTap: _tap,
          onPanStart: _start,
          onPanUpdate: _update,
          onPanEnd: _end,
          child: SizedBox.fromSize(
            size: _card,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    blurRadius: _held ? 22 : 12,
                    offset: Offset(0, _held ? 12 : 5),
                    color: Colors.black.withValues(alpha: _held ? 0.35 : 0.25),
                  ),
                ],
              ),
              child: face,
            ),
          ),
        ),
      ),
    );
  }
}

/// Every card of the reveal, small, rising in one after the other; a tap opens it.
class _Summary extends StatelessWidget {
  const _Summary({required this.cards, required this.onDone});
  final List<CardData> cards;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final entries = [
      for (final c in cards) (birdById(c.birdId)!, c as CardData?),
    ];
    return Column(
      children: [
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.68,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: entries.length,
            itemBuilder: (context, i) => TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: Duration(milliseconds: 350 + 60 * min(i, 12)),
              curve: Curves.easeOutBack,
              builder: (_, t, child) => Opacity(
                opacity: t.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, 24 * (1 - t)),
                  child: child,
                ),
              ),
              child: CardTile(
                bird: entries[i].$1,
                card: entries[i].$2,
                heard: false,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CardPager(entries: entries, initial: i),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: FilledButton(
            onPressed: onDone,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            child: Text(l.done),
          ),
        ),
      ],
    );
  }
}
