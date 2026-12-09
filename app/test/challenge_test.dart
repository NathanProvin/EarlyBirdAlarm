import 'package:early_bird/cards.dart';
import 'package:early_bird/challenge.dart';
import 'package:early_bird/invites.dart';
import 'package:early_bird/series.dart';
import 'package:early_bird/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<bool> _ans(String s) => [for (final c in s.split('')) c == '1'];

CardData _card(String rarity) => CardData.fromJson({
  'bird': 'robin',
  'stats': <String, dynamic>{},
  'quality': 50,
  'rarity': rarity,
  'earned': DateTime(2026).toIso8601String(),
});

Map<String, dynamic> _doc([Map<String, dynamic> more = const {}]) => {
  'a': 'me',
  'b': 'you',
  'by': 'me',
  'level': 0,
  'tier': 'common',
  'rounds': [
    for (var i = 0; i < duelDrawn; i++)
      {
        'b': 'robin',
        'r': 'r.mp3',
        'c': ['robin', 'wren'],
      },
  ],
  ...more,
};

void main() {
  test('duel: out of lives, most lives after 20, sudden death', () {
    expect(duelWinner(_ans('000'), _ans('111')), 'b'); // out of lives
    expect(duelWinner(_ans('00'), _ans('11')), isNull); // still on
    expect(
      duelWinner(_ans('0011'), _ans('110')),
      isNull,
    ); // round 4 not answered
    // Both out in the same round: sudden death decides.
    expect(duelWinner(_ans('000'), _ans('000')), isNull);
    expect(duelWinner(_ans('0001'), _ans('0000')), 'a');
    expect(duelWinner(_ans('00011'), _ans('00011')), isNull);
    // 20 rounds: more lives wins; equal: sudden death.
    final a = _ans('0${'1' * 19}'), b = _ans('00${'1' * 18}');
    expect(duelWinner(a, b), 'a');
    final even = _ans('0${'1' * 19}');
    expect(duelWinner(even, even), isNull);
    expect(suddenDeath(even, even), isTrue);
    expect(duelWinner([...even, false], [...even, true]), 'b');
    // Every round used up: a draw.
    expect(duelWinner(_ans('1' * 40), _ans('1' * 40)), 'draw');
    expect(livesLeft(_ans('0101')), 1);
    expect(livesLeft(_ans('0000')), 0);
  });

  test('a bet needs one card of the minimum rarity or better', () {
    CardData card(String rarity) => CardData.fromJson({
      'bird': 'robin',
      'stats': <String, dynamic>{},
      'quality': 50,
      'rarity': rarity,
      'earned': DateTime(2026).toIso8601String(),
    });
    String rarityOf(CardData c) => c.rarity!;
    expect(validBet([], 'common', rarityOf), isFalse);
    expect(validBet([card('common'), card('rare')], 'rare', rarityOf), isTrue);
    expect(
      validBet([card('common'), card('uncommon')], 'rare', rarityOf),
      isFalse,
    );
    expect(validBet([card('shiny')], 'legendary', rarityOf), isTrue);
  });

  test('challenge: started once both agree, giving up loses', () {
    Map<String, dynamic> doc([Map<String, dynamic> more = const {}]) => {
      'a': 'me',
      'b': 'you',
      'by': 'me',
      'level': 0,
      'tier': 'common',
      'rounds': [
        for (var i = 0; i < duelDrawn; i++)
          {
            'b': 'robin',
            'r': 'r.mp3',
            'c': ['robin'],
          },
      ],
      ...more,
    };
    final idle = Challenge('me_you', doc(), 'me');
    expect((idle.started, idle.result, idle.mine), (false, null, true));
    final h = idle.hash;
    final on = Challenge('me_you', doc({'aOk': h, 'bOk': h}), 'me');
    expect((on.started, on.result), (true, null));
    final quit = Challenge(
      'me_you',
      doc({'aOk': h, 'bOk': h, 'bEnd': 'quit'}),
      'me',
    );
    expect(quit.result, 'me');
    final lost = Challenge(
      'me_you',
      doc({
        'aOk': h,
        'bOk': h,
        'aAns': [false, false, false],
        'bAns': [true, true, true],
      }),
      'me',
    );
    expect(lost.result, 'them');
    expect(Challenge('me_you', doc(), 'you').mine, isFalse); // received
  });

  test('answers are the photo tapped: right when it is the bird', () {
    final h = Challenge('me_you', _doc(), 'me').hash;
    final c = Challenge(
      'me_you',
      _doc({
        'aOk': h,
        'bOk': h,
        'aAns': [0, 1, -1],
        'bAns': [true],
      }),
      'me',
    );
    expect(c.myAnswers, [true, false, false]);
    expect(c.myPicks, [0, 1, -1]);
    expect(c.theirAnswers, [true]); // the first duels' right / wrong
    expect(c.theirPicks, [null]);
  });

  test('invites: a challenge received, not one sent', () {
    final at = DateTime(2026, 12, 5);
    final got = Challenge('me_you', _doc({'by': 'you', 'created': at}), 'me');
    final sent = Challenge('me_you', _doc({'created': at}), 'me');
    expect(invitesIn(const [], [got]), [
      (key: 'c|me_you|${at.millisecondsSinceEpoch}', friend: 'you', duel: true),
    ]);
    expect(invitesIn(const [], [sent]), isEmpty);
  });

  test('a duel lost is not a trade; a duel won counts for 1v1', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final s = await Store.load();
    final c = _card('rare');
    await s.stake(const [], [c]);
    await s.stake([c], const [], [c]); // lost
    expect((s.cards.length, s.given.single.lost), (0, true));
    expect(CardData.fromJson(s.given.single.toJson()).lost, isTrue);
    int owned(String id) => s.seriesNow.firstWhere((x) => x.id == id).owned;
    expect(owned(trader), 0);
    await s.stake(const [], const [], const [], true);
    expect((s.duelsWon, owned(duelist)), (1, 1));
    // Card stealer counts the friend's cards won, kept in the backup.
    await s.stake(const [], [_card('epic'), _card('rare')], const [], true, 2);
    // (progress shows up to the current tier's goal: 1 card)
    expect((s.duelCards, owned(cardStealer), s.backup['duelCards']), (2, 1, 2));
  });
}
