import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';

import '../birds.dart';
import '../cards.dart';
import '../challenge.dart';
import '../invites.dart';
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
import 'series.dart';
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
  Challenge? _last; // the duel as it ended (the document may be gone since)
  List<CardData>? _won; // the result applied here

  @override
  void initState() {
    super.initState();
    openFriend = widget.friend.uid;
    // Cards in trades or in a bet with another friend can't go in this bet.
    Future.wait([myTrades(), betCards(except: widget.friend.uid)]).then((r) {
      if (!mounted) return;
      setState(
        () => _locked = {
          ...lockedCards(r[0] as List<RemoteTrade>),
          ...r[1] as Set<String>,
        },
      );
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    if (openFriend == widget.friend.uid) openFriend = null;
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
    if (_last != null) return;
    _last = c;
    final result = c.result;
    void show() {
      if (!mounted) return;
      setState(() => _result = result);
      if (result == 'me') {
        unawaited(HapticFeedback.heavyImpact());
        Future<void>.delayed(const Duration(milliseconds: 180), () {
          unawaited(HapticFeedback.heavyImpact());
        });
      } else {
        unawaited(HapticFeedback.mediumImpact());
      }
    }

    // The last answers shown first (and the heart breaking), then the result.
    if (_escrowed && !c.gaveUp) {
      Future<void>.delayed(_reveal, show);
    } else {
      Future(show);
    }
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
              ? _Result(
                  result: _result!,
                  c: _last!,
                  friend: widget.friend,
                  won: _won,
                )
              : StreamBuilder<Challenge?>(
                  stream: _challenge,
                  builder: (context, snap) {
                    if (_last case final last?) {
                      return _Duel(last, friend: widget.friend);
                    }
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
                      return _escrowed
                          ? _Duel(c, friend: widget.friend)
                          : const Center(child: CircularProgressIndicator());
                    }
                    if (c.started) {
                      if (!_escrowed) {
                        _escrowed = true;
                        unawaited(escrow(store, c));
                      }
                      return _Duel(c, friend: widget.friend);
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
}

/// Lives left as three small hearts; a heart lost pops, then breaks in two and falls.
class Hearts extends StatefulWidget {
  const Hearts(this.lives, {this.size = 18, super.key});
  final int lives;
  final double size;

  @override
  State<Hearts> createState() => _HeartsState();
}

class _HeartsState extends State<Hearts> with SingleTickerProviderStateMixin {
  late final _break = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  int? _breaking; // the heart breaking

  @override
  void didUpdateWidget(Hearts old) {
    super.didUpdateWidget(old);
    if (widget.lives < old.lives) {
      _breaking = widget.lives;
      _break.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _break.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    Widget heart(bool full) => Icon(
      full ? Icons.favorite : Icons.favorite_border,
      size: size,
      color: Colors.redAccent,
    );
    return Semantics(
      label: '${widget.lives}/$duelLives',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < duelLives; i++)
            if (i != _breaking)
              heart(i < widget.lives)
            else
              AnimatedBuilder(
                animation: _break,
                builder: (context, _) {
                  final t = _break.value;
                  if (t == 0 || t == 1) return heart(i < widget.lives);
                  // 0-0.3: the full heart swells; then its halves split apart and fall.
                  final pop = Curves.easeOut.transform((t / 0.3).clamp(0, 1));
                  final fall = Curves.easeIn.transform(
                    ((t - 0.3) / 0.7).clamp(0, 1),
                  );
                  Widget half(bool left) => ClipRect(
                    child: Align(
                      alignment: left
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      widthFactor: 0.5,
                      child: heart(true),
                    ),
                  );
                  return Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      heart(false),
                      Transform.scale(
                        scale: 1 + 0.9 * pop - 0.4 * fall,
                        child: Opacity(
                          opacity: 1 - fall,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final left in [true, false])
                                Transform.translate(
                                  offset: Offset(
                                    (left ? -1 : 1) * size * 0.5 * fall,
                                    size * 1.2 * fall,
                                  ),
                                  child: Transform.rotate(
                                    angle: (left ? -1 : 1) * 0.7 * fall,
                                    alignment: left
                                        ? Alignment.bottomRight
                                        : Alignment.bottomLeft,
                                    child: half(left),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
        ],
      ),
    );
  }
}

/// The duel: the quiz's 4 photos, both players' hearts, the 3-2-1 once the friend
/// answered, a wait (then a win by timeout) once this player did; once both answered,
/// both picks and the right bird, and a heart breaks for each wrong answer.
class _Duel extends StatefulWidget {
  const _Duel(this.c, {required this.friend});
  final Challenge c;
  final PlayerProfile friend;

  @override
  State<_Duel> createState() => _DuelState();
}

/// Both picks and the right answer stay this long, then the next song.
const _reveal = Duration(milliseconds: 2600);

class _DuelState extends State<_Duel> {
  final _player = AudioPlayer();
  int _round = -1; // the round on screen
  bool _advancing = false; // showing both answers before the next round
  int? _tapped; // the photo this player tapped this round
  bool _answered = false; // this round, by a tap or the countdown
  bool _hurt = false; // the red flash of a life lost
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
      if (!_answered) _send(_r.choices.indexOf(_r.bird));
    } else {
      unawaited(playRecording(_player, _r.rec));
    }
  }

  /// Follows the challenge: both answers shown once both are in, then the next round;
  /// the countdown, the timeout.
  void _sync() {
    final c = widget.c;
    final r = c.resolved;
    if (r >= c.rounds.length) return; // a draw: the screen above ends it
    if (_round == -1) {
      _start(r);
    } else if (r > _round && !_advancing) {
      _advancing = true;
      unawaited(_player.stop());
      _feel(c.myAnswers[_round]);
      Future<void>.delayed(_reveal, () {
        if (!mounted) return;
        setState(() {
          _advancing = false;
          _start(widget.c.resolved);
        });
        _sync();
      });
    }
    if (_advancing) {
      _stopTimers();
      return;
    }
    final mine = c.myAnswers.length > r, theirs = c.theirAnswers.length > r;
    if (theirs && !mine && !_answered && _tick == null) {
      _count = duelCountdown.inSeconds;
      _tick = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return t.cancel();
        setState(() => _count--);
        if (_count <= 0) {
          t.cancel();
          if (!_answered) _send(-1); // too late: a life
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

  void _stopTimers() {
    _tick?.cancel();
    _timeout?.cancel();
    _tick = _timeout = null;
    _count = 0;
  }

  /// The answers revealed: a life lost thumps twice and flashes red; right, a light tap.
  void _feel(bool right) {
    if (right) {
      unawaited(HapticFeedback.lightImpact());
      return;
    }
    unawaited(HapticFeedback.heavyImpact());
    Future<void>.delayed(const Duration(milliseconds: 140), () {
      unawaited(HapticFeedback.heavyImpact());
    });
    _hurt = true;
    Future<void>.delayed(const Duration(milliseconds: 80), () {
      if (mounted) setState(() => _hurt = false);
    });
  }

  void _send(int pick) {
    _answered = true;
    answer(widget.c, pick).catchError((Object e) {
      debugPrint('challenge: $e');
    });
  }

  void _guess(int i) {
    if (_answered || _advancing) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _tapped = i);
    _send(i);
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final c = widget.c;
    final r = c.resolved;
    // Lives after the rounds both answered: neither sees the other's answer early.
    final mine = c.myAnswers.take(r).toList();
    final theirs = c.theirAnswers.take(r).toList();
    final reveal = r > _round; // both answered the round on screen
    int? pick(List<int?> picks) => picks.length > _round ? picks[_round] : null;
    final myPick = reveal ? pick(c.myPicks) : _tapped;
    final theirPick = reveal ? pick(c.theirPicks) : null;
    final right = _r.choices.indexOf(_r.bird);
    QuizMark markOf(int i) {
      if (!reveal) return i == _tapped ? QuizMark.picked : QuizMark.none;
      if (i == right) return QuizMark.correct;
      if (i == myPick || i == theirPick) return QuizMark.wrong;
      return QuizMark.faded;
    }

    final waiting = _answered && !reveal;
    final late = [
      if (reveal && myPick == -1) '${l.duelYou} : ${l.duelTooLate}',
      if (reveal && theirPick == -1)
        '@${widget.friend.name} : ${l.duelTooLate}',
    ];
    Widget badge(String label, Color color) => TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.elasticOut,
      builder: (_, t, child) => Transform.scale(scale: t, child: child),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(blurRadius: 6, color: Colors.black38)],
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.labelLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
    Widget tile(int i) {
      final b = birdById(_r.choices[i]);
      if (b == null) return const SizedBox.shrink();
      return Stack(
        fit: StackFit.expand,
        children: [
          QuizChoice(
            bird: b,
            name: b.nameIn(l.localeName),
            mark: markOf(i),
            onTap: () => _guess(i),
          ),
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                if (myPick == i) badge(l.duelYou, scheme.primary),
                if (theirPick == i)
                  badge('@${widget.friend.name}', Colors.deepOrange),
              ],
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Column(
            children: [
              Row(
                children: [
                  Avatar(store.avatar, size: 32),
                  const SizedBox(width: 6),
                  Hearts(livesLeft(mine), size: 22),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: Text(
                        suddenDeath(mine, theirs)
                            ? l.duelSuddenDeath
                            : l.duelRound(_round + 1, duelRounds),
                        key: ValueKey(_round),
                        textAlign: TextAlign.center,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: suddenDeath(mine, theirs)
                              ? Colors.redAccent
                              : null,
                        ),
                      ),
                    ),
                  ),
                  Hearts(livesLeft(theirs), size: 22),
                  const SizedBox(width: 6),
                  Avatar(widget.friend.avatar, size: 32),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Stack(
                  children: [
                    Column(
                      children: [
                        for (final row in [
                          [0, 1],
                          [2, 3],
                        ])
                          Expanded(
                            child: Row(
                              children: [
                                for (final i in row)
                                  if (i < _r.choices.length)
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(6),
                                        child: tile(i),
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
                          child: TweenAnimationBuilder<double>(
                            key: ValueKey(_count),
                            tween: Tween(begin: 1.6, end: 1),
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeOutBack,
                            builder: (_, s, child) =>
                                Transform.scale(scale: s, child: child),
                            child: Container(
                              width: 120,
                              height: 120,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: scheme.surface.withValues(alpha: 0.85),
                                border: Border.all(
                                  color: scheme.primary,
                                  width: 3,
                                ),
                              ),
                              child: Text(
                                '$_count',
                                style: text.displayMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: scheme.primary,
                                ),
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
                child: Text(
                  late.isNotEmpty
                      ? late.join('  ·  ')
                      : waiting
                      ? l.duelWaiting('@${widget.friend.name}')
                      : '',
                  style: text.bodySmall,
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: _giveUp,
                child: Text(l.duelGiveUp),
              ),
            ],
          ),
        ),
        // A life lost: the edges flash red.
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: _hurt ? 1 : 0,
            duration: Duration(milliseconds: _hurt ? 80 : 700),
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 1.1,
                  colors: [
                    Colors.transparent,
                    Colors.red.withValues(alpha: 0.45),
                  ],
                  stops: const [0.55, 1],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The end of a duel: a trophy (or a broken heart), both players and their hearts left;
/// won, the cards as small cards and Reveal, which flips them in one by one on the
/// series' reveal screen (2026-12-05, user: full screen, on a tap); lost, the bet greyed.
class _Result extends StatefulWidget {
  const _Result({
    required this.result,
    required this.c,
    required this.friend,
    required this.won,
  });
  final String result; // 'me', 'them', 'draw'
  final Challenge c;
  final PlayerProfile friend;
  final List<CardData>? won; // null while it is applied

  @override
  State<_Result> createState() => _ResultState();
}

class _ResultState extends State<_Result> {
  /// The cards won: as applied here, or (already applied by an earlier look, which
  /// returns none) the friend's bet, already in the collection.
  List<CardData> get _cards => switch (widget.won) {
    final w? when w.isNotEmpty => w,
    _ => widget.c.theirBet,
  };

  Future<void> _reveal() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => RewardScreen.all(
        title: AppLocalizations.of(context)
            .duelSpoils('@${widget.friend.name}'),
        cards: _cards,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final _Result(:result, :c, :friend, :won) = widget;
    final (icon, color, title) = switch (result) {
      'me' => (Icons.emoji_events, const Color(0xFFFFB300), l.duelVictory),
      'them' => (Icons.heart_broken, Colors.redAccent, l.duelDefeat),
      _ => (Icons.handshake, scheme.primary, l.duelTie),
    };
    Widget player(Map<String, dynamic>? avatar, String name, int lives) =>
        Expanded(
          child: Column(
            children: [
              Avatar(avatar, size: 56),
              const SizedBox(height: 6),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall,
              ),
              const SizedBox(height: 4),
              Hearts(lives, size: 20),
            ],
          ),
        );
    return Column(
      children: [
        const Spacer(),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1100),
          curve: Curves.elasticOut,
          builder: (_, t, child) => Transform.scale(scale: t, child: child),
          child: Container(
            width: 128,
            height: 128,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [color.withValues(alpha: 0.35), Colors.transparent],
              ),
            ),
            child: Icon(icon, size: 80, color: color),
          ),
        ),
        Text(
          title,
          style: text.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              player(store.avatar, l.duelYou, livesLeft(c.myAnswers)),
              Text('vs', style: text.titleMedium),
              player(
                friend.avatar,
                '@${friend.name}',
                livesLeft(c.theirAnswers),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(switch (result) {
          'me' => l.duelCardsWon(_cards.length),
          'them' => l.duelBetLost('@${friend.name}'),
          _ => l.duelDraw,
        }, style: text.titleMedium),
        const SizedBox(height: 12),
        // The cards won, or the bet lost (greyed), as small cards.
        if (result != 'draw')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Opacity(
              opacity: result == 'me' ? 1 : 0.6,
              child: ColorFiltered(
                colorFilter: result == 'me'
                    ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                    : const ColorFilter.mode(Colors.grey, BlendMode.saturation),
                child: OfferRow(
                  cards: result == 'me' ? _cards : c.myBet,
                  empty: '',
                ),
              ),
            ),
          ),
        const Spacer(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            children: [
              if (result == 'me')
                FilledButton.icon(
                  icon: const Icon(Icons.style),
                  label: Text(l.duelReveal(_cards.length)),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: won == null ? null : _reveal,
                ),
              const SizedBox(height: 8),
              (result == 'me' ? OutlinedButton.new : FilledButton.new)(
                onPressed: () => Navigator.of(context).pop(),
                style: ButtonStyle(
                  minimumSize: WidgetStatePropertyAll(
                    const Size.fromHeight(56),
                  ),
                ),
                child: Text(l.done),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
