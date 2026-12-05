import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import '../birds.dart';
import '../cards.dart';
import '../challenge.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../profile.dart';
import '../remote_challenge.dart';
import '../remote_trade.dart';
import '../trade.dart';
import 'card.dart';
import 'collection.dart';
import 'profile.dart';
import 'ring.dart';
import 'theme.dart';
import 'trade.dart';

/// Challenging a friend (2026-12-04; rules in challenge.dart): the setup (difficulty,
/// minimum rarity), both bets agreed as in a trade, the duel, then its result.
class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen(this.friend, {super.key});
  final PlayerProfile friend;

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  late final Stream<Challenge?> _challenge = watchChallenge(widget.friend.uid);
  Difficulty _level = Difficulty.easy;
  String _tier = 'common';
  Set<String> _locked = const {}; // cards offered in trades
  bool _seen = false; // the challenge existed (so its end means cancelled)
  bool _escrowed = false;
  String? _result; // the duel ended: 'me', 'them' or 'draw'
  List<CardData>? _won; // the result applied here

  @override
  void initState() {
    super.initState();
    myTrades().then((all) {
      if (mounted) setState(() => _locked = lockedCards(all));
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    unawaited(sweepTrades(store)); // the profile dot, up to date
    super.dispose();
  }

  Future<void> _run(Future<void> Function() job) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await job();
    } catch (e) {
      debugPrint('challenge: $e');
      messenger.showSnackBar(SnackBar(content: Text(l.accountError)));
    }
  }

  Future<void> _pick(Challenge c) async {
    final picked = await showModalBottomSheet<List<CardData>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          CardPicker(initial: c.myBet, locked: _locked, max: maxBetCards),
    );
    if (picked != null) await _run(() => setBet(c, picked));
  }

  /// The duel ended: the result is applied once, and stays on screen after the
  /// challenge is deleted.
  void _end(Challenge c) {
    if (_result != null) return;
    _result = c.result;
    unawaited(HapticFeedback.mediumImpact());
    Future(() async {
      await escrow(store, c);
      final won = await settle(store, c);
      if (mounted) setState(() => _won = won);
    }).catchError((Object e) => debugPrint('challenge: $e'));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
      // Mid-duel, only Give up leaves (a slip of the back gesture would lose it).
      canPop: !(_seen && _result == null && _escrowed),
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Avatar(widget.friend.avatar, size: 36),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  '@${widget.friend.name}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: _result != null
              ? _done(l)
              : StreamBuilder<Challenge?>(
                  stream: _challenge,
                  builder: (context, snap) {
                    if (snap.hasError) {
                      return _message(
                        _seen ? l.challengeCancelled : l.accountError,
                      );
                    }
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final c = snap.data;
                    if (c == null) {
                      return _seen ? _message(l.challengeCancelled) : _setup(l);
                    }
                    _seen = true;
                    if (c.forged) {
                      unawaited(cancelChallenge(c));
                      return _message(l.tradeInvalid);
                    }
                    if (c.result != null) {
                      _end(c);
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (c.started) {
                      if (!_escrowed) {
                        _escrowed = true;
                        unawaited(escrow(store, c));
                      }
                      return _Duel(c, name: widget.friend.name);
                    }
                    return _bets(l, c);
                  },
                ),
        ),
      ),
    );
  }

  Widget _message(String m) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(m, textAlign: TextAlign.center),
    ),
  );

  String _levelName(AppLocalizations l, Difficulty d) => switch (d) {
    Difficulty.easy => l.easy,
    Difficulty.medium => l.medium,
    _ => l.hard,
  };

  /// The challenger's choices: the difficulty and the bets' minimum rarity.
  Widget _setup(AppLocalizations l) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.difficulty, style: text.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<Difficulty>(
            segments: [
              for (final d in duelLevels)
                ButtonSegment(value: d, label: Text(_levelName(l, d))),
            ],
            selected: {_level},
            onSelectionChanged: (s) => setState(() => _level = s.first),
          ),
          const SizedBox(height: 24),
          Text(l.challengeMinRarity, style: text.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in tiers)
                ChoiceChip(
                  label: Text(rarityName(l, t)),
                  selected: _tier == t,
                  avatar: CircleAvatar(backgroundColor: rarityColor[t]),
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _tier = t),
                ),
            ],
          ),
          const Spacer(),
          FilledButton.icon(
            icon: const Icon(Icons.sports_esports_outlined),
            label: Text(l.challengeSend),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: () => _run(
              () => sendChallenge(store, widget.friend.uid, _level, _tier),
            ),
          ),
        ],
      ),
    );
  }

  /// Both bets, agreed as in a trade.
  Widget _bets(AppLocalizations l, Challenge c) {
    final text = Theme.of(context).textTheme;
    final ok =
        validBet(c.myBet, c.tier, cardRarity) &&
        validBet(c.theirBet, c.tier, cardRarity);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${_levelName(l, c.level)} · '
            '${l.challengeBetRule(rarityName(l, c.tier))}',
            style: text.bodyMedium?.copyWith(color: rarityColor[c.tier]),
          ),
          const SizedBox(height: 16),
          Text(l.challengeYourBet, style: text.titleMedium),
          const SizedBox(height: 8),
          OfferRow(
            cards: c.myBet,
            empty: l.nothingYet,
            onAdd: () => _pick(c),
            addLabel: l.addCards,
          ),
          const SizedBox(height: 24),
          Text(l.challengeTheirBet, style: text.titleMedium),
          const SizedBox(height: 8),
          OfferRow(cards: c.theirBet, empty: l.nothingYet),
          const Spacer(),
          Center(
            child: Chip(
              avatar: Icon(
                c.theyAgreed ? Icons.check : Icons.hourglass_empty,
                size: 18,
              ),
              label: Text(c.theyAgreed ? l.theyValidated : l.waitingForThem),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: ok && !c.iAgreed ? () => _run(() => agree(c)) : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
            child: Text(c.iAgreed ? l.youValidated : l.validate),
          ),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: () => _run(() => cancelChallenge(c)),
            child: Text(l.cancelTrade),
          ),
        ],
      ),
    );
  }

  /// The result; the cards won flip in one by one.
  Widget _done(AppLocalizations l) {
    final text = Theme.of(context).textTheme;
    final won = _won;
    return Column(
      children: [
        const SizedBox(height: 8),
        Text(switch (_result) {
          'me' => l.duelWon,
          'them' => l.duelLost,
          _ => l.duelDraw,
        }, style: text.headlineSmall),
        Expanded(
          child: won == null
              ? const Center(child: CircularProgressIndicator())
              : PageView(
                  children: [
                    for (final c in won)
                      if (birdById(c.birdId) case final b?)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: CardDetail(bird: b, card: c, flipIn: true),
                        ),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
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

/// Lives left as three small hearts.
class Hearts extends StatelessWidget {
  const Hearts(this.lives, {super.key});
  final int lives;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$lives/$duelLives',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < duelLives; i++)
          Icon(
            i < lives ? Icons.favorite : Icons.favorite_border,
            size: 18,
            color: Colors.redAccent,
          ),
      ],
    ),
  );
}

/// The duel: the quiz's 4 photos, both players' hearts, the 3-2-1 once the friend
/// answered, a wait (then a win by timeout) once this player did.
class _Duel extends StatefulWidget {
  const _Duel(this.c, {required this.name});
  final Challenge c;
  final String name;

  @override
  State<_Duel> createState() => _DuelState();
}

class _DuelState extends State<_Duel> {
  final _player = AudioPlayer();
  int _round = -1; // the round on screen
  bool _advancing = false; // showing the last answer before the next round
  Bird? _tapped;
  bool _answered = false; // this round, by a tap or the countdown
  Timer? _tick, _timeout;
  int _count = 0; // the 3-2-1 on screen; 0: none

  @override
  void initState() {
    super.initState();
    _player.setLoopMode(LoopMode.one);
    _sync();
  }

  @override
  void didUpdateWidget(_Duel old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _tick?.cancel();
    _timeout?.cancel();
    _player.dispose();
    super.dispose();
  }

  DuelRound get _r => widget.c.rounds[_round];

  void _start(int round) {
    _round = round;
    _tapped = null;
    _answered = widget.c.myAnswers.length > round; // back to a duel mid-round
    final bird = birdById(_r.bird);
    // A bird this phone's catalog doesn't know yet: the round counts as right.
    if (bird == null) {
      if (!_answered) _send(true);
    } else {
      unawaited(playRecording(_player, _r.rec));
    }
  }

  /// Follows the challenge: next round once both answered, the countdown, the timeout.
  void _sync() {
    final c = widget.c;
    final r = c.resolved;
    if (r >= c.rounds.length) return; // a draw: the screen above ends it
    if (_round == -1) {
      _start(r);
    } else if (r > _round && !_advancing) {
      // Both answered: the answer stays 1.5 s, then the next song.
      _advancing = true;
      Future<void>.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        setState(() {
          _advancing = false;
          _start(widget.c.resolved);
        });
        _sync();
      });
      return;
    }
    if (_advancing) return;
    final mine = c.myAnswers.length > r, theirs = c.theirAnswers.length > r;
    if (theirs && !mine && !_answered && _tick == null) {
      _count = duelCountdown.inSeconds;
      _tick = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return t.cancel();
        setState(() => _count--);
        if (_count <= 0) {
          t.cancel();
          if (!_answered) _send(false); // too late: a life
        }
      });
    }
    if (!(theirs && !mine)) {
      _tick?.cancel();
      _tick = null;
      _count = 0;
    }
    if (mine && !theirs) {
      _timeout ??= Timer(duelTimeout, () => end(widget.c, 'claim'));
    } else {
      _timeout?.cancel();
      _timeout = null;
    }
  }

  void _send(bool right) {
    _answered = true;
    unawaited(_player.stop());
    answer(widget.c, right).catchError((Object e) {
      debugPrint('challenge: $e');
    });
  }

  void _guess(Bird b) {
    if (_answered || _advancing) return;
    final right = b.id == _r.bird;
    right ? HapticFeedback.mediumImpact() : HapticFeedback.vibrate();
    setState(() => _tapped = b);
    _send(right);
  }

  Future<void> _giveUp() async {
    final l = AppLocalizations.of(context);
    final m = MaterialLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.duelGiveUp),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(m.cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(m.okButtonLabel),
          ),
        ],
      ),
    );
    if (sure == true) await end(widget.c, 'quit');
  }

  QuizMark _markOf(Bird b) => switch (_tapped) {
    null => QuizMark.none,
    _ when b.id == _r.bird => QuizMark.correct,
    final t when b == t => QuizMark.wrong,
    _ => QuizMark.faded,
  };

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final c = widget.c;
    final r = c.resolved;
    // Lives after the rounds both answered: neither sees the other's answer early.
    final mine = c.myAnswers.take(r).toList();
    final theirs = c.theirAnswers.take(r).toList();
    final choices = [for (final id in _r.choices) ?birdById(id)];
    final waiting = _answered && c.theirAnswers.length <= r && !_advancing;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Column(
        children: [
          Row(
            children: [
              Hearts(livesLeft(mine)),
              Expanded(
                child: Text(
                  suddenDeath(mine, theirs)
                      ? l.duelSuddenDeath
                      : l.duelRound(_round + 1, duelRounds),
                  textAlign: TextAlign.center,
                  style: text.titleSmall,
                ),
              ),
              Hearts(livesLeft(theirs)),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Stack(
              children: [
                Column(
                  children: [
                    for (final row in [choices.take(2), choices.skip(2)])
                      Expanded(
                        child: Row(
                          children: [
                            for (final b in row)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: QuizChoice(
                                    bird: b,
                                    name: b.nameIn(l.localeName),
                                    mark: _markOf(b),
                                    onTap: () => _guess(b),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
                // The friend answered: 3, 2, 1.
                if (_count > 0)
                  IgnorePointer(
                    child: Center(
                      child: Container(
                        width: 120,
                        height: 120,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).colorScheme.surface
                              .withValues(alpha: 0.85),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 3,
                          ),
                        ),
                        child: Text(
                          '$_count',
                          style: text.displayMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 24,
            child: waiting
                ? Text(l.duelWaiting('@${widget.name}'), style: text.bodySmall)
                : null,
          ),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
            onPressed: _giveUp,
            child: Text(l.duelGiveUp),
          ),
        ],
      ),
    );
  }
}
