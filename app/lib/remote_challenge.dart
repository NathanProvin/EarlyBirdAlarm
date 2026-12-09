import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'birds.dart';
import 'cards.dart';
import 'challenge.dart';
import 'store.dart';
import 'trade.dart';

/// Challenges' Firestore side (2026-12-04): `challenges/{a}_{b}`, see challenge.dart for
/// the rules of the duel and firestore.rules for what each side may write.

DocumentReference<Map<String, dynamic>> _doc(String id) =>
    FirebaseFirestore.instance.collection('challenges').doc(id);

String? get _uid => FirebaseAuth.instance.currentUser?.uid;

Challenge? readChallenge(DocumentSnapshot<Map<String, dynamic>> s, String me) {
  final d = s.data();
  if (d == null) return null;
  return Challenge(s.id, {
    ...d,
    'created': (d['created'] as Timestamp?)?.toDate(),
  }, me);
}

/// The challenge with [friend], live (null while there is none).
Stream<Challenge?> watchChallenge(String friend) {
  final me = _uid!;
  return _doc(tradeId(me, friend)).snapshots().map((s) => readChallenge(s, me));
}

/// Sends [friend] a challenge: the rounds are drawn here, from this player's region, and
/// every song and photo streams on the friend's phone if it isn't there.
Future<void> sendChallenge(
  Store store,
  String friend,
  Difficulty level,
  String tier,
) {
  final me = _uid!;
  final (a, b) = me.compareTo(friend) < 0 ? (me, friend) : (friend, me);
  final random = Random();
  final month = store.monthFor(DateTime.now());
  final drawn = <String>[];
  final rounds = <Map<String, Object>>[];
  while (rounds.length < duelDrawn) {
    final (bird, rec) = pickBird(drawn, month, level, (_) => true, random)!;
    drawn.add(bird.id);
    rounds.add({
      'b': bird.id,
      'r': rec.file,
      'c': [for (final c in choicesFor(bird, month, level, random)) c.id],
    });
  }
  return _doc('${a}_$b').set({
    'a': a,
    'b': b,
    'by': me,
    'level': level.index,
    'tier': tier,
    'rounds': rounds,
    'aCards': <Object>[],
    'bCards': <Object>[],
    'aOk': null,
    'bOk': null,
    'aAns': <bool>[],
    'bAns': <bool>[],
    'aEnd': null,
    'bEnd': null,
    'aDone': false,
    'bDone': false,
    'created': FieldValue.serverTimestamp(),
  });
}

String _side(Challenge c) => c.id.startsWith('${_uid!}_') ? 'a' : 'b';

/// This player's new bet; their previous agreement no longer matches it.
Future<void> setBet(Challenge c, List<CardData> cards) => _doc(c.id).update({
  '${_side(c)}Cards': [for (final x in cards.take(maxBetCards)) x.toJson()],
  '${_side(c)}Ok': null,
});

/// "I agree with both bets as they are."
Future<void> agree(Challenge c) => _doc(c.id).update({'${_side(c)}Ok': c.hash});

/// Declined or cancelled before the duel.
Future<void> cancelChallenge(Challenge c) => _doc(c.id).delete();

/// This player's answer to the round being played: the photo tapped (-1: none in time).
Future<void> answer(Challenge c, int pick) => _doc(c.id).update({
  '${_side(c)}Ans': [...c.myRawAnswers.take(c.resolved), pick],
});

/// Gave up ('quit') or the friend timed out ('claim').
Future<void> end(Challenge c, String how) =>
    _doc(c.id).update({'${_side(c)}End': how});

String _key(Challenge c, String step) =>
    '$step|${c.id}|${c.created?.millisecondsSinceEpoch}';

/// The duel started: this player's bet leaves the collection (once), held by the duel.
Future<void> escrow(Store store, Challenge c) async {
  final key = _key(c, 'stake');
  if (!c.started || store.tradesApplied.contains(key)) return;
  await store.stake(c.myBet, const []);
  store.tradesApplied = {...store.tradesApplied, key};
}

/// Applies the result on this phone, once: the winner gets both bets, a draw gives each
/// bet back, the loser's stays gone (kept in [Store.given], like a trade, so progress
/// stays). Then marks it done; the last phone deletes the challenge. Returns the cards
/// won (empty for a draw, a loss, or if it was already applied).
Future<List<CardData>> settle(Store store, Challenge c) async {
  final result = c.result;
  if (result == null) return const [];
  final key = _key(c, 'settle');
  var won = const <CardData>[];
  if (!store.tradesApplied.contains(key)) {
    final staked = store.tradesApplied.contains(_key(c, 'stake'));
    // The bet back, minus any card still here or traded away meanwhile (bets weren't
    // locked from trades before 2026-12-05): a card never comes back twice.
    final since = c.created ?? DateTime.now();
    final here = {
      for (final x in store.cards) x.key,
      for (final x in store.given)
        if (x.traded?.isAfter(since) ?? false) x.key,
    };
    final back = [
      if (staked)
        for (final x in c.myBet)
          if (!here.contains(x.key)) x,
    ];
    switch (result) {
      case 'me':
        won = c.theirBet;
        await store.stake(
          const [],
          [...back, ...won],
          const [],
          true,
          won.length,
        );
      case 'draw':
        if (back.isNotEmpty) await store.stake(const [], back);
      default: // lost: the bet goes, if this phone never held it out
        await store.stake(staked ? const [] : c.myBet, const [], c.myBet);
    }
    store.tradesApplied = {...store.tradesApplied, key};
  }
  try {
    if (!c.myDone) await _doc(c.id).update({'${_side(c)}Done': true});
    if (c.theirDone) await _doc(c.id).delete();
  } on FirebaseException catch (e) {
    debugPrint('challenge: $e'); // done again at the next look
  }
  return won;
}

/// The cards this player bet in challenges not started yet (but [except]'s): locked out
/// of trades and other bets, as trades' cards are (a card in both came back twice).
Future<Set<String>> betCards({String? except}) async => {
  for (final c in await myChallenges())
    if (!c.started && c.friend != except)
      for (final x in c.myBet) x.key,
};

/// This player's challenges.
Future<List<Challenge>> myChallenges() async {
  final me = _uid;
  if (me == null) return const [];
  final col = FirebaseFirestore.instance.collection('challenges');
  final both = await Future.wait([
    col.where('a', isEqualTo: me).get(),
    col.where('b', isEqualTo: me).get(),
  ]);
  return [
    for (final q in both)
      for (final s in q.docs) ?readChallenge(s, me),
  ];
}

/// At launch and back from a challenge: holds bets out, applies results, cancels expired
/// or forged challenges. True when one waits for this player (the profile icon's dot).
Future<bool> sweepChallenges(Store store) async {
  var waiting = false;
  for (final c in await myChallenges()) {
    if (c.result != null) {
      await escrow(store, c);
      await settle(store, c);
    } else if (c.started) {
      await escrow(store, c);
      waiting = true; // a duel on: back to it
    } else if (c.expired(DateTime.now()) || c.forged) {
      await cancelChallenge(c);
    } else if (c.needsMe) {
      waiting = true;
    }
  }
  return waiting;
}
