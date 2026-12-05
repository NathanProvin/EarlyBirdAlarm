import 'dart:math';

import 'birds.dart';
import 'cards.dart';
import 'trade.dart';

/// Challenges between friends (2026-12-04, user): the challenger picks a difficulty and a
/// minimum rarity; both bet cards (at least one of that rarity or better, any number of
/// lower ones, unequal bets allowed) and agree as in a trade; then the same songs ring on
/// both phones. 3 lives, no points: a wrong answer (or none within 3 s of the friend's)
/// costs one. Out of lives, or after [duelRounds] the most lives left, wins; a tie goes
/// to sudden death (the first round one gets right and the other wrong). The winner takes
/// both bets, held in escrow from the start (out of both collections), so leaving = loss.
/// One challenge per pair in Firestore (`challenges/{a}_{b}`, remote_challenge.dart).
const duelLives = 3, duelRounds = 20;

/// Rounds drawn by the challenger: the 20, then sudden death; past them, a draw.
const duelDrawn = 40;

/// Cards one side may bet.
const maxBetCards = 30;

/// The other player's time to answer once one has (the 3-2-1).
const duelCountdown = Duration(seconds: 3);

/// No answer this long after mine (the countdown, then the network's slack): the friend
/// left, the duel is mine.
const duelTimeout = Duration(seconds: 15);

/// A challenge not started within this is cancelled.
const challengeExpiry = Duration(days: 1);

/// Duels offer the difficulties with 4 photos: Expert's typed names list the region's
/// birds, and the friend may live elsewhere.
const duelLevels = [Difficulty.easy, Difficulty.medium, Difficulty.hard];

/// One question: the bird, its recording and the 4 photos, the same on both phones.
typedef DuelRound = ({String bird, String rec, List<String> choices});

/// Lives left after [answers] (right / wrong, in order), counting the first [duelRounds].
int livesLeft(List<bool> answers) =>
    max(0, duelLives - answers.take(duelRounds).where((r) => !r).length);

/// 'a', 'b', 'draw' or null (still on), from both sides' answers to the rounds both
/// answered. [drawn]: the rounds there are; all used up in sudden death is a draw.
String? duelWinner(List<bool> a, List<bool> b, [int drawn = duelDrawn]) {
  final n = min(a.length, b.length);
  var la = duelLives, lb = duelLives, sudden = false;
  for (var i = 0; i < n; i++) {
    if (sudden) {
      if (a[i] != b[i]) return a[i] ? 'a' : 'b';
      continue;
    }
    if (!a[i]) la--;
    if (!b[i]) lb--;
    if (la <= 0 || lb <= 0 || i == duelRounds - 1) {
      if (la != lb) return la > lb ? 'a' : 'b';
      sudden = true;
    }
  }
  return n >= drawn ? 'draw' : null;
}

/// Past the 20 rounds or both out of lives at once: one round decides.
bool suddenDeath(List<bool> a, List<bool> b) {
  final n = min(a.length, b.length);
  return n >= duelRounds ||
      (livesLeft(a.take(n).toList()) == 0 &&
          livesLeft(b.take(n).toList()) == 0);
}

/// A bet that may go in: at least one card of [tier] or better (Shiny counts as best).
bool validBet(
  List<CardData> bet,
  String tier,
  String Function(CardData) rarityOf,
) =>
    bet.length <= maxBetCards &&
    bet.any((c) => cardTiers.indexOf(rarityOf(c)) >= cardTiers.indexOf(tier));

/// A challenge as this player sees it, from its Firestore document `d`: `a` / `b` the
/// uids, `by` the challenger, `level` (a Difficulty index), `tier`, `rounds`, then per
/// side x: `xCards` the bet, `xOk` the hash agreed, `xAns` the answers, `xEnd` 'quit' (gave
/// up) or 'claim' (the friend timed out), `xDone` the result applied on that phone.
/// `xAns` holds the photo tapped in each round (see [Challenge.myPicks]).
class Challenge {
  Challenge(this.id, Map<String, dynamic> d, String me)
    : _me = d['a'] == me ? 'a' : 'b',
      _them = d['a'] == me ? 'b' : 'a',
      friend = (d['a'] == me ? d['b'] : d['a']) as String,
      mine = d['by'] == me,
      created = d['created'] is DateTime ? d['created'] as DateTime : null,
      level = Difficulty.values[(d['level'] as num? ?? 0).toInt()],
      tier = d['tier'] as String? ?? 'common',
      rounds = [
        for (final r in d['rounds'] as List? ?? const [])
          if (r is Map)
            (
              bird: r['b'] as String,
              rec: r['r'] as String,
              choices: (r['c'] as List).cast<String>(),
            ),
      ],
      _d = d;
  final String id, friend, tier;
  final bool mine; // this player sent it
  final DateTime? created; // null until the server stamped it
  final Difficulty level;
  final List<DuelRound> rounds;
  final String _me, _them;
  final Map<String, dynamic> _d;

  List<CardData> _cards(String side, {bool check = false}) => [
    for (final j in _d['${side}Cards'] as List? ?? const [])
      ?(check
          ? checkCard(j)
          : CardData.fromJson((j as Map).cast<String, dynamic>())),
  ];
  // Each answer is the photo tapped (0-3, -1: none in time); the first duels wrote
  // right / wrong (true / false).
  List<Object?> _raw(String side) => _d['${side}Ans'] as List? ?? const [];
  List<bool> _ans(String side) => [
    for (final (i, v) in _raw(side).indexed)
      v is int
          ? v >= 0 &&
                i < rounds.length &&
                v < rounds[i].choices.length &&
                rounds[i].choices[v] == rounds[i].bird
          : v == true,
  ];
  List<int?> _picks(String side) => [
    for (final v in _raw(side)) v is int ? v : null,
  ];

  /// This player's bet, as they wrote it; the friend's, each card checked.
  List<CardData> get myBet => _cards(_me);
  List<CardData> get theirBet => _cards(_them, check: true);

  /// The friend's bet holds a card that can't be genuine: the challenge is cancelled.
  bool get forged =>
      theirBet.length != (_d['${_them}Cards'] as List? ?? const []).length;

  String get hash => offersHash(myBet, theirBet);
  String? get myOk => _d['${_me}Ok'] as String?;
  String? get theirOk => _d['${_them}Ok'] as String?;
  bool get iAgreed => myOk == hash;
  bool get theyAgreed => theirOk == hash;

  /// Both agreed these very bets: the duel is on, the bets in escrow.
  bool get started =>
      !forged && myOk != null && myOk == theirOk && myOk == hash;

  List<bool> get myAnswers => _ans(_me);
  List<bool> get theirAnswers => _ans(_them);

  /// The photo each side tapped in each round (-1: none in time; null: not known).
  List<int?> get myPicks => _picks(_me);
  List<int?> get theirPicks => _picks(_them);
  List<Object?> get myRawAnswers => _raw(_me);
  bool get myDone => _d['${_me}Done'] == true;
  bool get theirDone => _d['${_them}Done'] == true;

  /// The rounds both answered: the one being played is the next.
  int get resolved => min(myAnswers.length, theirAnswers.length);

  /// One side gave up or claimed the win.
  bool get gaveUp => _d['aEnd'] != null || _d['bEnd'] != null;

  /// 'me', 'them', 'draw', or null while it's on. Giving up or timing out comes first.
  String? get result {
    if (!started) return null;
    final (myEnd, theirEnd) = (_d['${_me}End'], _d['${_them}End']);
    if (myEnd == 'quit' || theirEnd == 'claim') return 'them';
    if (theirEnd == 'quit' || myEnd == 'claim') return 'me';
    return switch (duelWinner(myAnswers, theirAnswers, rounds.length)) {
      'a' => 'me',
      'b' => 'them',
      final w => w,
    };
  }

  /// Not started within [challengeExpiry].
  bool expired(DateTime now) =>
      !started && created != null && now.difference(created!) > challengeExpiry;

  /// Waiting for this player: a challenge received, bets to agree to, a result to apply.
  bool get needsMe =>
      (result != null && !myDone) ||
      (!started && !iAgreed && (theyAgreed || !mine));
}
