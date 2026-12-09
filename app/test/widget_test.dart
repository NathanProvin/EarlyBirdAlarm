import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:early_bird/ui/family_icon.dart';
import 'package:early_bird/birds.dart';
import 'package:early_bird/cards.dart';
import 'package:early_bird/content.dart';
import 'package:early_bird/l10n/app_localizations.dart';
import 'package:early_bird/main.dart';
import 'package:early_bird/reminders.dart';
import 'package:early_bird/series.dart';
import 'package:early_bird/store.dart';
import 'package:early_bird/trade.dart';
import 'package:early_bird/ui/booster.dart';
import 'package:early_bird/ui/card.dart';
import 'package:early_bird/ui/collection.dart';
import 'package:early_bird/ui/gyro.dart';
import 'package:early_bird/ui/onboarding.dart';
import 'package:early_bird/ui/region.dart';
import 'package:early_bird/ui/ring.dart';
import 'package:early_bird/ui/settings.dart';
import 'package:early_bird/ui/stack_reveal.dart';
import 'package:early_bird/ui/tips.dart';
import 'package:early_bird/ui/twitch.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// id, order, family, months, recording kinds
const _fake = [
  (
    'robin',
    'Passeriformes',
    'Muscicapidae',
    {5: 'common', 10: 'common'},
    ['song', 'call', 'alarm'],
  ),
  ('redstart', 'Passeriformes', 'Muscicapidae', {5: 'uncommon'}, ['song']),
  ('flycatcher', 'Passeriformes', 'Muscicapidae', {5: 'epic'}, ['call']),
  ('chaffinch', 'Passeriformes', 'Fringillidae', {5: 'common'}, ['song']),
  ('tit', 'Passeriformes', 'Paridae', {5: 'common'}, ['song', 'call']),
  ('pigeon', 'Columbiformes', 'Columbidae', {5: 'common'}, ['song']),
  ('dove', 'Columbiformes', 'Columbidae', {5: 'common'}, ['song']),
  ('woodpecker', 'Piciformes', 'Picidae', {5: 'common'}, ['song']),
  ('heron', 'Pelecaniformes', 'Ardeidae', {5: 'uncommon'}, ['call']),
  ('warbler', 'Passeriformes', 'Phylloscopidae', {10: 'rare'}, ['call']),
];

Bird _b(String id) => birdById(id)!;
bool _all(Recording r) => true;

void main() {
  setUp(() {
    gyroOn = () => false; // no sensor plugin in tests
    birds = [
      for (final (i, (id, order, family, months, kinds)) in _fake.indexed)
        Bird.fromJson({
          'id': id, 'latin': id, 'en': id, 'fr': id, //
          'order': order, 'family': family,
          'photo': 'photos/$id.jpg', 'photoCredit': 'p', 'number': i + 1,
          'recordings': [
            for (final (n, k) in kinds.indexed)
              {
                'file': 'audio/$id-${n + 1}.m4a',
                'kind': k,
                'credit': 'c',
                if (id == 'heron') 'nc': true,
              },
          ],
          'stats': {
            'weight': [20, 2],
            'wingspan': [22, 1],
            'length': null,
            'distance': [0, 50],
          },
        }, months),
    ];
  });

  test('variants go to the top rarities, Shiny cards get a Shiny photo', () {
    final json = <String, Object>{
      'id': 'crow', 'latin': 'c', 'en': 'c', 'fr': 'c', //
      'order': 'o', 'family': 'f', 'photo': 'p.jpg', 'photoCredit': 'base',
      'number': 1, 'recordings': <Object>[], 'stats': <String, Object>{},
      'variants': [
        {'photo': 'v1.jpg', 'credit': 'one'},
        {'photo': 'v2.jpg', 'credit': 'two'},
      ],
      'shiny': [
        {'photo': 's1.jpg', 'credit': 'white', 'kind': 'leucistic'},
      ],
    };
    final bird = Bird.fromJson(json);
    // Any rarity: the catalog photo (null) or a variant, at random (1 in 1250 is Shiny).
    final seen = {
      for (var i = 0; i < 300; i++) rollCard(bird, null, rarity: 'rare').photo,
    }..remove('s1.jpg');
    expect(seen, {null, 'v1.jpg', 'v2.jpg'});
    // A photo picked when the bird was drawn (downloaded during the quiz) is the card's.
    String? drawn(String? path) =>
        rollCard(bird, null, rarity: 'rare', drawnPhoto: (path: path)).photo;
    expect(drawn('v2.jpg'), anyOf('v2.jpg', 's1.jpg'));
    expect(drawn(null), anyOf(isNull, 's1.jpg'));
    final shiny = rollCard(bird, null, rarity: 'shiny');
    expect((shiny.rarity, shiny.photo), ('shiny', 's1.jpg'));
    expect(bird.photoOf(shiny.photo).kind, 'leucistic');
    // Saved and read back; an unknown or missing photo falls back to the catalog's.
    final back = CardData.fromJson(jsonDecode(jsonEncode(shiny.toJson())));
    expect(back.photo, 's1.jpg');
    expect(bird.photoOf(null).credit, 'base');
    expect(bird.photoOf('gone.jpg').photo, 'p.jpg');
    // About 1 card in 1250 turns Shiny.
    final r = Random(1);
    final n = [
      for (var i = 0; i < 20000; i++)
        rollCard(bird, null, rarity: 'common', random: r),
    ].where((c) => c.rarity == 'shiny').length;
    expect(n, inInclusiveRange(6, 30));
    // A bird without a Shiny photo never gives one, even when asked (dev preview).
    final plain = Bird.fromJson({...json}..remove('shiny'));
    expect(rollCard(plain, null, rarity: 'shiny').rarity, 'legendary');
  });

  test('a card keeps the rarity stars of the region where it was won', () {
    Bird inRegion(int? level) => Bird.fromJson(
      {
        'id': 'vulture', 'latin': 'v', 'en': 'v', 'fr': 'v', //
        'order': 'o', 'family': 'f', 'photo': 'p', 'photoCredit': 'p',
        'number': 1, 'recordings': <Object>[], 'stats': <String, Object>{},
      },
      const {},
      level,
    );
    final card = rollCard(inRegion(8), 'NO', rarity: 'epic');
    expect(card.level, 8);
    // Saved and read back; the bird's level elsewhere doesn't change it.
    final back = CardData.fromJson(jsonDecode(jsonEncode(card.toJson())));
    expect(back.level, 8);
    expect(back.level ?? inRegion(4).level, 8);
    // Cards from before 2026-11-03 have none: the current region's stars show.
    expect(
      CardData.fromJson({...card.toJson()}..remove('level')).level,
      isNull,
    );
  });

  test('catalog parsing', () {
    expect(birds.length, _fake.length);
    expect(_b('robin').recordings.map((r) => r.kind), [
      'song',
      'call',
      'alarm',
    ]);
    expect(_b('robin').months, {5: 'common', 10: 'common'});
    expect(_b('robin').rarity, 'common');
    expect(_b('redstart').tierIn(null), 'uncommon');
    expect(_b('warbler').tierIn(5), isNull);
    expect(_b('heron').recordings.single.nc, isTrue);
    expect(_b('robin').recordings.first.nc, isFalse);
  });

  test('every AVONET habitat and diet has a badge icon', () {
    for (final h in [
      'Forest', 'Woodland', 'Shrubland', 'Grassland', 'Wetland', 'Riverine', //
      'Coastal', 'Marine', 'Desert', 'Rock', 'Human Modified',
    ]) {
      expect(habitatIcon(h), isNotNull, reason: h);
    }
    for (final d in [
      'Frugivore', 'Granivore', 'Nectarivore', 'Herbivore aquatic', //
      'Herbivore terrestrial', 'Invertivore', 'Vertivore', 'Aquatic predator',
      'Scavenger', 'Omnivore',
    ]) {
      expect(dietIcon(d), isNotNull, reason: d);
    }
    expect(habitatIcon(null), isNull);
  });

  test('pool follows season and difficulty', () {
    Set<String> ids(int? m, Difficulty d) =>
        pool(m, d).keys.map((b) => b.id).toSet();
    expect(ids(10, Difficulty.easy), {'robin'});
    expect(ids(10, Difficulty.hard), {'robin', 'warbler'});
    expect(ids(5, Difficulty.medium), containsAll(['redstart', 'heron']));
    expect(ids(5, Difficulty.medium), isNot(contains('flycatcher')));
    expect(ids(null, Difficulty.hard).length, _fake.length); // "All birds"
    expect(ids(5, Difficulty.expert), ids(5, Difficulty.hard)); // every tier
    expect(
      pool(1, Difficulty.easy).length,
      _fake.length,
    ); // empty month falls back
    expect(pool(5, Difficulty.hard)[_b('flycatcher')], 3); // Epic this month
    expect(pool(5, Difficulty.hard)[_b('robin')], 16); // Common this month
  });

  test('card rarity: drawn from the odds of the difficulty', () {
    final r = Random(7);
    for (final (d, odds) in [
      // 2026-11-03: tiers above Common × 0.8 (Easy Uncommon / Rare × 0.95, Expert × 1);
      // 2026-11-11: Legendary × 0.8 again on Medium; Hard and Expert fitted to targets.
      (Difficulty.easy, [74.4, 17.8, 4.5, 0.9, 2.3]),
      (Difficulty.medium, [72.4, 18.3, 6.4, 2.2, 0.6]),
      (Difficulty.hard, [72.0, 20.6, 6.0, 1.1, 0.25]),
      // Hard's curve with Epic and Legendary × 1.2, its own scales.
      (Difficulty.expert, [64.7, 25.3, 7.4, 2.0, 0.63]),
    ]) {
      final seen = <String, int>{};
      for (var i = 0; i < 20000; i++) {
        final t = drawRarity(d, random: r);
        seen[t] = (seen[t] ?? 0) + 1;
      }
      for (final (i, t) in tiers.indexed) {
        expect(
          (seen[t] ?? 0) / 20000,
          closeTo(odds[i] / 100, 0.012),
          reason: '$d $t',
        );
      }
    }
  });

  test('card rarity leans toward the bird: scarce birds, rare cards', () {
    Map<String, double> shares(String birdTier) {
      final r = Random(3);
      final seen = <String, int>{};
      for (var i = 0; i < 20000; i++) {
        final t = drawRarity(Difficulty.hard, birdTier: birdTier, random: r);
        seen[t] = (seen[t] ?? 0) + 1;
      }
      return {for (final t in tiers) t: (seen[t] ?? 0) / 20000};
    }

    // Hard (each step ×½, fitted scales, lean ×3): a common bird 90/8.7/0.8/0/0 %, a
    // legendary one 30/26/23/12.5/8.5 %: far more rare cards than a common bird gives.
    final common = shares('common'), legendary = shares('legendary');
    expect(common['common'], closeTo(0.905, 0.015));
    expect(common['legendary'], lessThan(0.01));
    expect(legendary['common'], closeTo(0.302, 0.015));
    expect(legendary['legendary'], closeTo(0.085, 0.01));
    // A species already owned as Legendary: half the Legendary odds (8.5 → ~4.4 %).
    final r = Random(4);
    var again = 0;
    for (var i = 0; i < 20000; i++) {
      final t = drawRarity(
        Difficulty.hard,
        birdTier: 'legendary',
        ownsLegendary: true,
        random: r,
      );
      if (t == 'legendary') again++;
    }
    expect(again / 20000, closeTo(0.044, 0.008));
    // Easy: a Legendary card is a rare event (it only rings Common and Uncommon birds).
    final e = Random(5);
    var easy = 0;
    for (var i = 0; i < 100000; i++) {
      if (drawRarity(Difficulty.easy, birdTier: 'uncommon', random: e) ==
          'legendary') {
        easy++;
      }
    }
    expect(easy, inInclusiveRange(15, 65)); // ~0.035 % for an Uncommon bird (~1 in 6,000 overall: Common birds give ~none)
  });

  test(
    'vocalizations follow difficulty; no song falls back to the best recording',
    () {
      List<String> kinds(String id, Difficulty d) =>
          _b(id).playable(d).map((r) => r.kind).toList();
      expect(kinds('robin', Difficulty.easy), ['song']);
      expect(kinds('robin', Difficulty.medium), ['song', 'call']);
      expect(kinds('robin', Difficulty.hard), ['song', 'call', 'alarm']);
      expect(kinds('heron', Difficulty.easy), ['call']);
    },
  );

  test('pickBird: only recordings on the phone, avoids recent birds', () {
    for (var seed = 0; seed < 50; seed++) {
      final (bird, rec) = pickBird(
        ['tit'],
        10,
        Difficulty.hard,
        _all,
        Random(seed),
      )!;
      expect(bird.id, isNot('tit'));
      expect(bird.recordings, contains(rec));
      // Easy rings a song when the bird has one.
      final (b2, r2) = pickBird([], 5, Difficulty.easy, _all, Random(seed))!;
      if (b2.recordings.any((r) => r.kind == 'song')) expect(r2.kind, 'song');
    }
    // The only bird of October at Easy was heard recently: it can still ring.
    expect(pickBird(['robin'], 10, Difficulty.easy, _all)!.$1.id, 'robin');
    // Only the warbler's call is on the phone: it's the only bird that can ring.
    final onlyWarbler = pickBird(
      [],
      10,
      Difficulty.hard,
      (r) => r.file == 'audio/warbler-1.m4a',
    )!;
    expect(onlyWarbler.$1.id, 'warbler');
    expect(pickBird([], 5, Difficulty.easy, (r) => false), isNull);
  });

  test('choices: 4 distinct birds from the right groups', () {
    for (var seed = 0; seed < 50; seed++) {
      final r = Random(seed);
      for (final d in Difficulty.values) {
        final c = choicesFor(_b('robin'), 5, d, r);
        expect(c.length, 4);
        expect(c.toSet().length, 4);
        expect(c, contains(_b('robin')));
      }
      final easy = choicesFor(_b('robin'), 5, Difficulty.easy, r)
        ..remove(_b('robin'));
      expect(easy.every((b) => b.order != 'Passeriformes'), isTrue);
      final hard = choicesFor(_b('robin'), 5, Difficulty.hard, r)
        ..remove(_b('robin'));
      expect(hard.where((b) => b.family == 'Muscicapidae').length, 2);
      expect(hard.every((b) => b.order == 'Passeriformes'), isTrue);
    }
  });

  test('cards: rolls stay within ±3 sd, keep rarity and region', () {
    expect(_b('robin').stats.keys, ['weight', 'wingspan', 'distance']);
    for (var seed = 0; seed < 200; seed++) {
      final c = rollCard(
        _b('robin'),
        'FR',
        rarity: 'epic', // a card's rarity is its own, not the species'
        recording: 'audio/robin-2.m4a',
        random: Random(seed),
      );
      expect(c.stats['weight'], inInclusiveRange(14, 26));
      expect(c.stats['wingspan'], inInclusiveRange(19, 25));
      expect(c.stats['distance'], inInclusiveRange(0, 150)); // never negative
      expect(c.stats.containsKey('length'), isFalse);
      expect(c.quality, inInclusiveRange(0, 100));
      expect((c.rarity, c.region), ('epic', 'FR'));
      final back = CardData.fromJson(c.toJson());
      expect(
        back.stats,
        c.stats,
      ); // maps compare by content only outside records
      expect((back.rarity, back.region), ('epic', 'FR'));
      expect(back.recording, 'audio/robin-2.m4a');
    }
    // A card from before 3c has no rarity or region.
    final old = CardData.fromJson({
      'bird': 'robin',
      'stats': <String, dynamic>{},
      'quality': 50,
      'earned': '2026-10-27T07:00:00',
    });
    expect((old.rarity, old.region), (null, null));
    expect(old.toJson().containsKey('rarity'), isFalse);
    expect(percentileOf(_b('robin'), 'weight', 20), closeTo(0.5, 1e-6));
    expect(percentileOf(_b('robin'), 'weight', 24), closeTo(0.977, 1e-3));
  });

  test('nextRing', () {
    final mon8 = DateTime(2026, 10, 26, 8); // a Monday
    AlarmData at(int h, [Set<int> days = const {}]) =>
        AlarmData(id: 1, hour: h, minute: 0, days: days);
    expect(nextRing(at(9), mon8), DateTime(2026, 10, 26, 9));
    expect(nextRing(at(7), mon8), DateTime(2026, 10, 27, 7));
    expect(nextRing(at(8), mon8), DateTime(2026, 10, 27, 8));
    expect(nextRing(at(7, {DateTime.monday}), mon8), DateTime(2026, 11, 2, 7));
    expect(
      nextRing(at(7, {DateTime.saturday}), mon8),
      DateTime(2026, 10, 31, 7),
    );
  });

  test('backup alarm: saved with the alarm, on by default, its own id', () {
    final a = AlarmData(id: 7, hour: 7, minute: 0, backupMinutes: 5);
    expect(AlarmData.fromJson(a.toJson()).backupMinutes, 5);
    // An alarm saved before the backup existed gets it, 3 min after.
    final old = a.toJson()..remove('backupMinutes');
    expect(AlarmData.fromJson(old).backupMinutes, 3);
    expect(AlarmData(id: 1, hour: 7, minute: 0).backupMinutes, 3);
    expect(backupId(7), isNot(7));
    expect(mainIdOf(backupId(7)), 7);
    expect(mainIdOf(7), 7);
  });

  test('ringsIn and stat formats', () {
    final l = lookupAppLocalizations(const Locale('en'));
    final mon8 = DateTime(2026, 10, 26, 8, 0, 30); // a Monday
    AlarmData at(int h, int m, [Set<int> days = const {}]) =>
        AlarmData(id: 1, hour: h, minute: m, days: days);
    expect(ringsIn(l, at(8, 5), mon8), 'Rings in 5 min'); // 4.5 min, rounded up
    expect(ringsIn(l, at(15, 7), mon8), 'Rings in 7 h 07');
    expect(
      ringsIn(l, at(7, 0, {DateTime.wednesday}), mon8),
      'Rings in 1 d 23 h',
    );
    expect(formatStat('weight', 1080, l), '1.1 kg');
    expect(formatStat('weight', 12400, l), '12 kg');
    expect(formatStat('weight', 8.5, l), '8.5 g');
    expect(formatStat('distance', 292, l), '292 km');
    expect(formatStat('distance', 0.02, l), 'Resident');
  });

  // twitchEvery: 15 min; 1 min only in a --dart-define=DEV_TOOLS=true build.
  test('Twitch quizzes: 5 max, one more every twitchEvery', () {
    final t0 = DateTime(2026, 10, 29, 8);
    expect(
      twitchEvery,
      const Duration(minutes: 15),
    ); // no dev tools in normal builds
    final fresh = DateTime.fromMillisecondsSinceEpoch(0);
    expect(twitchCharges(fresh, t0), 5); // a new player starts full
    var start = twitchUse(fresh, t0);
    expect(twitchCharges(start, t0), 4);
    expect(twitchNextIn(start, t0), twitchEvery);
    final later = t0.add(twitchEvery * 0.25);
    expect(twitchCharges(start, later), 4);
    expect(twitchNextIn(start, later), twitchEvery * 0.75);
    expect(twitchCharges(start, t0.add(twitchEvery)), 5);
    expect(twitchCharges(start, t0.add(const Duration(hours: 5))), 5); // capped
    for (var i = 0; i < 4; i++) {
      start = twitchUse(start, t0);
    }
    expect(twitchCharges(start, t0), 0);
    // Using one when full long after: the excess is dropped, 4 left.
    final much = t0.add(const Duration(days: 1));
    expect(twitchCharges(twitchUse(start, much), much), 4);
  });

  test('Twitch Plus: one more every minute, and buying it fills the pile', () async {
    final t0 = DateTime(2026, 11, 3, 8);
    var start = twitchUse(
      DateTime.fromMillisecondsSinceEpoch(0),
      t0,
      twitchPlusEvery,
    );
    expect(twitchCharges(start, t0, twitchPlusEvery), 4);
    expect(
      twitchNextIn(start, t0, twitchPlusEvery),
      const Duration(minutes: 1),
    );
    expect(twitchCharges(start, t0.add(twitchPlusEvery), twitchPlusEvery), 5);
    for (var i = 0; i < 4; i++) {
      start = twitchUse(start, t0, twitchPlusEvery);
    }
    expect(
      twitchCharges(start, t0.add(const Duration(minutes: 3)), twitchPlusEvery),
      3,
    );

    // Empty pile, 5 minutes into a 15-minute wait: Plus makes it full at once.
    SharedPreferences.setMockInitialValues({
      'twitchStart': DateTime.now()
          .subtract(const Duration(minutes: 5))
          .millisecondsSinceEpoch,
    });
    final s = await Store.load();
    expect(s.twitchReady(DateTime.now()), 0);
    s.twitchPlus = true;
    await Future<void>.delayed(Duration.zero);
    expect(s.twitchPeriod, twitchPlusEvery);
    expect(s.twitchReady(DateTime.now()), 5);
  });

  test(
    'Plus passes: days add up from the running end, an order counts once',
    () async {
      final expired = DateTime.now().subtract(const Duration(days: 1));
      SharedPreferences.setMockInitialValues({
        'plusUntil': expired.millisecondsSinceEpoch,
      });
      final s = await Store.load();
      expect(s.twitchPlus, isFalse); // an expired pass
      await s.addPlus('GPA.1', 30);
      final end = s.plusUntil;
      expect(s.twitchPlus, isTrue);
      expect(end.difference(DateTime.now()).inDays, inInclusiveRange(29, 30));
      await s.addPlus('GPA.1', 30); // delivered again by Play
      expect(s.plusUntil, end);
      await s.addPlus('GPA.2', 365); // a year on top of the month
      expect(s.plusUntil, end.add(const Duration(days: 365)));
      expect(s.backup['plusUntil'], s.plusUntil.millisecondsSinceEpoch);
    },
  );

  test('a Training answer wins a card and counts in the streak', () async {
    SharedPreferences.setMockInitialValues({'streak': 3});
    final s = await Store.load();
    final card = await s.answered(null, _b('robin'), null, true, '');
    expect(card, isNotNull);
    expect(s.cards.length, 1);
    expect(s.streak, 4);
    expect(s.alarmStreak, 3); // achievements: alarms only, seeded from 1.0.0+3
    await s.answered(null, _b('robin'), null, false, '');
    expect(s.streak, 0);
    expect(s.bestStreak, 4);
    expect((s.alarmStreak, s.bestAlarmStreak), (3, 3));
    expect(s.heard, {'robin'});
  });

  test(
    'a song that rang leaves the deck (played), newest first, no repeats',
    () async {
      SharedPreferences.setMockInitialValues({});
      final s = await Store.load();
      final song = _b('robin').recordings.first,
          other = _b('tit').recordings.first;
      await s.answered(null, _b('robin'), song, true, '');
      await s.answered(null, _b('tit'), other, false, '');
      await s.answered(null, _b('robin'), song, true, '');
      expect(s.played, [song.file, other.file]);
    },
  );

  testWidgets('card stack: pull to reveal, swipe for the next, then all', (
    tester,
  ) async {
    debugContentDir(Directory.systemTemp.createTempSync('eb_stack'));
    var done = 0;
    final cards = [
      for (final (i, id) in ['robin', 'tit'].indexed)
        CardData.fromJson({
          'bird': id,
          'stats': <String, dynamic>{},
          'quality': 50,
          'rarity': 'common',
          'earned': DateTime(2026, 1, i + 1).toIso8601String(),
        }),
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CardStack(cards: cards, onDone: () => done++),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.byType(CardFlip), findsNothing);
    // A short pull springs back, face down.
    await tester.timedDrag(
      find.byType(CardBack).last,
      const Offset(0, -20),
      const Duration(milliseconds: 400),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(CardFlip), findsNothing);
    // Pulled far: it flips.
    await tester.drag(find.byType(CardBack).last, const Offset(0, -300));
    await tester.pump(); // the animation's first frame
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.byType(CardFlip), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    // Swiped away: the next card, face down.
    await tester.drag(find.byType(CardFlip), const Offset(400, 0));
    await tester.pump(); // the animation's first frame
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.byType(CardFlip), findsNothing);
    // A tap reveals, another sends it away: then every card, and Done.
    await tester.tap(find.byType(CardBack).last);
    await tester.pump(); // the animation's first frame
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byType(CardFlip));
    await tester.pump(); // the animation's first frame
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.byType(CardTile), findsNWidgets(2));
    await tester.tap(find.text('Done'));
    expect(done, 1);
  });

  testWidgets('booster: a tap opens it, a drag only tilts the pile', (
    tester,
  ) async {
    var torn = 0;
    Future<void> pileOf(int n) => tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: BoosterPile(count: n, onTorn: () => torn++, label: 'Open'),
        ),
      ),
    );
    await pileOf(3);
    final pile = find.byType(BoosterPile);
    await tester.drag(pile, const Offset(120, 0));
    await tester.pump(); // the float never settles: pump frames by hand
    await tester.pump(const Duration(milliseconds: 500));
    expect(torn, 0);
    await tester.tap(pile);
    await tester.pump(); // the strip starts flying off…
    await tester.pump(const Duration(milliseconds: 500)); // …and is gone
    expect(torn, 1);
    await pileOf(0); // nothing to open
    await tester.tap(pile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(torn, 1);
  });

  testWidgets('card flip: the back first, the face from mid-flip on', (
    tester,
  ) async {
    // Common: the burst only; Legendary: every effect layer gets painted.
    for (final rarity in ['common', 'legendary']) {
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey(rarity),
          home: Center(
            child: SizedBox(
              width: 200,
              child: CardFlip(rarity: rarity, child: const Text('face')),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(CardBack), findsOneWidget);
      expect(find.text('face'), findsNothing);
      await tester.pump(const Duration(milliseconds: 400)); // past mid-flip
      expect(find.text('face'), findsOneWidget);
      for (var i = 0; i < 25; i++) {
        await tester.pump(
          const Duration(milliseconds: 100),
        ); // sparkles run out
      }
      expect(find.byType(CardBack), findsNothing);
    }
  });

  test('series: region filter, progress, groups, a card collected once per completion', () async {
    allSeries = [
      Series.fromJson({
        'id': 'small', 'en': 'Small', 'fr': 'Petits', 'signature': 'gone', //
        'group': 'habitats', 'reward': 'epic',
        'birds': ['tit', 'robin', 'chaffinch', 'redstart', 'gone'],
      }),
      Series.fromJson({
        'id': 'doves',
        'en': 'Doves',
        'fr': 'Colombes',
        'signature': 'dove', // no group / reward: an older series.json
        'birds': ['pigeon', 'dove', 'gone'], // only 2 in the region: hidden
      }),
    ];
    expect((allSeries[1].group, allSeries[1].reward), ('families', 'rare'));
    SharedPreferences.setMockInitialValues({'streak': 8, 'twitchBonus': 1});
    final s = await Store.load();
    final small = s.seriesNow;
    expect(small.map((x) => x.id), ['small', ...achievementGoals.keys]);
    expect(small[0].total, 4);
    expect(small[0].group, 'habitats');
    expect(small.last.group, 'achievements4');
    expect(
      small[0].face!.id,
      'robin',
    ); // signature not in the region: first by number
    // An 8-day streak: Wake-up streak I (3 days) then II (7) collected in turn.
    SeriesState streak() => s.seriesNow.firstWhere((x) => x.id == wakeUpStreak);
    expect((streak().tier, streak().total, streak().reward), (0, 3, 'common'));
    expect(s.claimable(streak()), isTrue);
    expect((await s.claim(streak()))!.rarity, 'common');
    expect((streak().tier, streak().total), (1, 7));
    expect((await s.claim(streak()))!.rarity, 'uncommon');
    expect((streak().tier, streak().total, streak().owned), (2, 20, 8));
    // Grand Chelem counts the achievement cards won: the two tiers just collected.
    expect(
      s.seriesNow.firstWhere((x) => x.id == grandChelem).owned,
      1,
    ); // goal 1
    expect(s.claimable(streak()), isFalse);
    for (final id in ['robin', 'redstart', 'tit', 'chaffinch']) {
      await s.answered(null, _b(id), null, true, '');
    }
    final done = s.seriesNow.first;
    expect(s.claimable(done), isTrue);
    final [card, again] = await Future.wait([s.claim(done), s.claim(done)]);
    expect(again, isNull); // a double tap collects once
    expect(card!.rarity, 'epic'); // the series' guaranteed reward
    expect(done.birds.map((b) => b.id), contains(card.birdId));
    expect(s.cards.length, 7); // 2 tier cards, 4 answers, the series card
    expect(s.claimable(done), isFalse); // collected once
    s.region = 'elsewhere';
    expect(s.claimable(done), isFalse); // not again in another region
    // A booster earned the old way is still used first.
    final start = s.twitchStart;
    await s.useTwitch();
    expect(s.twitchBonus, 0);
    expect(s.twitchStart, start);
    // Forge tapped twice at once: the cards are forged only once.
    final pair = s.cards.take(2).toList();
    expect(await Future.wait([s.craft(pair, null), s.craft(pair, null)]), [
      true,
      false,
    ]);
    expect((s.cards.length, s.twitchBonus), (5, 2));
  });

  test('achievements collected before the tiers count as their tiers', () {
    expect(tiersDone(wakeUpStreak, {'perfect-week'}), 2);
    expect(tiersDone(wakeUpStreak, {'perfect-week', 'iron-streak'}), 3);
    expect(tiersDone(collector, {'collector', 'collector#4'}), 4);
    expect(tiersDone(collector, {'collector#1', 'collector#2'}), 2);
    expect(tiersDone(twitcher, {}), 0);
    for (final (_, goals) in achievementGoals.values) {
      expect(goals.length, 5);
      for (var i = 1; i < 5; i++) {
        expect(goals[i], greaterThan(goals[i - 1]));
      }
    }
    // Grand Chelem: 1 / 5 / 20 / 50 / 99 % of the other achievements' tiers.
    final others = (achievementGoals.length - 1) * 5;
    expect(achievementGoals[grandChelem]!.$2, [
      for (final p in [1, 5, 20, 50, 99]) max(1, (others * p / 100).round()),
    ]);
  });

  test('a theme from an older version falls back to Phone', () async {
    SharedPreferences.setMockInitialValues({'theme': 'dusk'});
    final s = await Store.load();
    expect(s.theme, 'system');
    s.theme = 'gull';
    await Future<void>.delayed(Duration.zero);
    expect(s.theme, 'gull');
  });

  test('card quality: a fat upward tail, few poor cards', () {
    // The fake robin has 3 stats (weight, wingspan, distance).
    final r = Random(11);
    final q = [
      for (var i = 0; i < 20000; i++)
        rollCard(_b('robin'), null, rarity: 'common', random: r).quality,
    ];
    double share(bool Function(int) f) => q.where(f).length / q.length;
    expect(share((x) => x >= 80), inInclusiveRange(0.06, 0.13));
    expect(share((x) => x >= 95), inInclusiveRange(0.008, 0.04));
    expect(share((x) => x <= 20), lessThan(0.03));
  });

  testWidgets('card tilt: flat at rest, follows a held finger, shine moves', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: SizedBox(
            width: 200,
            height: 300,
            child: CardTilt(
              shine: true,
              // A card has its own size (the tilt stacks the shine over it).
              child: SizedBox(
                width: 200,
                height: 300,
                child: ColoredBox(color: Colors.red),
              ),
            ),
          ),
        ),
      ),
    );
    Matrix4 now() => tester
        .widget<Transform>(
          find.descendant(
            of: find.byType(CardTilt),
            matching: find.byType(Transform),
          ),
        )
        .transform;
    double shine() =>
        (tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byType(CardTilt),
                        matching: find.byWidgetPredicate(
                          (w) => w is CustomPaint && w.painter is CardShine,
                        ),
                      ),
                    )
                    .painter!
                as CardShine)
            .s;
    await tester.pump(const Duration(milliseconds: 900));
    expect(now().entry(0, 2), 0); // no sway: flat until touched
    final resting = shine();
    // Held at the right edge: turned toward the right, the reflection slides along.
    final g = await tester.startGesture(
      tester.getCenter(find.byType(CardTilt)) + const Offset(95, 0),
    );
    await tester.pump(const Duration(milliseconds: 600)); // long press
    await g.moveBy(const Offset(1, 0));
    await tester.pump(); // the tween starts…
    await tester.pump(const Duration(milliseconds: 300)); // …and settles
    expect(now().entry(0, 2), greaterThan(0.2)); // rotateY toward the finger
    expect(shine(), greaterThan(resting + 1));
    await g.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(now().entry(0, 2), closeTo(0, 1e-6)); // back to flat
  });

  test('continent of a region, or of the phone before any region', () {
    expect(continentOf('US-NE', null), 'na');
    expect(continentOf('CA-ON', 'FR'), 'na'); // the region wins over the phone
    expect(continentOf('N42W072', null), 'na'); // a 2° cell in America
    expect(continentOf('N48E002', 'US'), 'eu');
    expect(continentOf('FR', null), 'eu');
    expect(continentOf(null, 'US'), 'na');
    expect(continentOf(null, 'FR'), 'eu');
    expect(continentOf(null, null), 'eu');
    expect(continentOf('N52W010', null), 'eu'); // Ireland: west, but Europe
    expect(continentOf('S34E150', null), 'oc');
    expect(continentOf('AU-NSW', null), 'oc');
    expect(continentOf('NZ', null), 'oc');
    expect(continentOf('NI', null), 'na'); // Nicaragua, not a cell
    expect(continentOf('SV', null), 'na');
    expect(continentOf('SE', null), 'eu');
    expect(continentOf('N08W080', null), 'na');
    expect(continentOf('N24E046', null), 'eu'); // Arabia
    expect(continentOf(null, 'AU'), 'oc');
  });

  test('missing-species map: collected and total species of a cell', () {
    expect(cellProgress([1, 5, 9, 12], {5, 12, 40}), (2, 4));
    expect(cellProgress([], {1}), (0, 0));
  });

  test('ordinals for "nth species collected"', () {
    expect(
      [1, 2, 3, 4, 11, 12, 13, 21, 22, 101, 112].map((n) => ordinal(n, 'en')),
      [
        '1st',
        '2nd',
        '3rd',
        '4th',
        '11th',
        '12th',
        '13th',
        '21st',
        '22nd',
        '101st',
        '112th',
      ],
    );
    expect([1, 2, 12].map((n) => ordinal(n, 'fr')), ['1re', '2e', '12e']);
    expect(ordinal(3, 'de'), '3.');
    expect(ordinal(3, 'es'), '3.ª');
  });

  test('region map: cell under a tap, projection round trip', () {
    expect(cellAt(48.85, 2.35), 'N48E002'); // Paris
    expect(cellAt(42.36, -71.06), 'N42W072'); // Boston
    expect(cellAt(-33.9, 18.4), 'S34E018'); // Cape Town
    for (final (lat, lon) in [(48.85, 2.35), (64.1, -21.9), (25.8, -80.2)]) {
      final (la, lo) = unproject(project(lat, lon));
      expect(la, closeTo(lat, 1e-6));
      expect(lo, closeTo(lon, 1e-6));
    }
  });

  group('trade', () {
    CardData card(String bird, {int quality = 50, double weight = 20}) =>
        CardData(
          birdId: bird,
          stats: {'weight': weight},
          quality: quality,
          earned: DateTime(2026, 10, 1, quality),
          rarity: 'rare',
        );

    // A trade document between u1 (side a) and u2, as Firestore holds it.
    Map<String, dynamic> doc({
      List<CardData> a = const [],
      List<CardData> b = const [],
      String? aOk,
      String? bOk,
      bool aDone = false,
      DateTime? created,
    }) => {
      'a': 'u1',
      'b': 'u2',
      'aCards': [for (final c in a) c.toJson()],
      'bCards': [for (final c in b) c.toJson()],
      'aOk': aOk,
      'bOk': bOk,
      'aDone': aDone,
      'bDone': false,
      'created': created ?? DateTime.now(),
    };

    test('a remote trade swaps only once both validated the same offers', () {
      final robin = card('robin'), heron = card('heron');
      var t = RemoteTrade('u1_u2', doc(a: [robin]), 'u1');
      expect(t.canValidate, isFalse); // each side must offer a card
      expect(t.mine.single.birdId, 'robin');
      t = RemoteTrade('u1_u2', doc(a: [robin], b: [heron]), 'u1');
      expect(t.canValidate, isTrue);
      final h = t.hash;
      // u1 validated: u2 sees the trade waiting for them.
      final friend = RemoteTrade(
        'u1_u2',
        doc(a: [robin], b: [heron], aOk: h),
        'u2',
      );
      expect(friend.hash, h); // the same on both phones
      expect(friend.theyValidated && friend.needsMe, isTrue);
      expect(friend.swapping, isFalse);
      t = RemoteTrade(
        'u1_u2',
        doc(a: [robin], b: [heron], aOk: h, bOk: h),
        'u1',
      );
      expect(t.swapping, isTrue);
      expect(t.needsMe, isTrue); // to apply here
      // u2 changed its offer after validating: the old hash no longer matches.
      t = RemoteTrade(
        'u1_u2',
        doc(a: [robin], b: [heron, card('dove')], aOk: h, bOk: h),
        'u1',
      );
      expect(t.swapping || t.iValidated, isFalse);
    });

    test('forged cards are refused and block the trade', () {
      expect(checkCard(card('robin').toJson()), isNotNull);
      expect(checkCard(card('nobody').toJson()), isNull); // unknown bird
      expect(checkCard(card('robin', quality: 150).toJson()), isNull);
      // Catalog drift (another build or copy) isn't forgery: out-of-band stats are
      // clamped (20 ± 3×2), unknown stats dropped, unknown clips and photos kept.
      expect(
        checkCard(card('robin', weight: 99).toJson())!.stats['weight'],
        26,
      );
      final drifted = card('robin').toJson()
        ..['stats'] = {'weight': 20, 'gone': 5}
        ..['recording'] = 'audio/old-clip.m4a'
        ..['photo'] = 'photos/dropped.jpg';
      final kept = checkCard(drifted)!;
      expect(kept.stats.keys, ['weight']);
      expect(kept.recording, 'audio/old-clip.m4a');
      expect(
        checkCard(card('robin').toJson()..['stats'] = {'weight': double.nan}),
        isNull,
      );
      expect(checkCard({'bird': 'robin'}), isNull); // malformed
      final bad = card('robin', quality: 150);
      final t = RemoteTrade(
        'u1_u2',
        doc(a: [card('heron')], b: [bad], aOk: 'x', bOk: 'x'),
        'u1',
      );
      expect(t.forged, isTrue);
      expect(t.swapping || t.canValidate, isFalse);
    });

    test(
      'trades expire after 7 days, never during a swap; offered cards lock',
      () {
        final robin = card('robin'), heron = card('heron');
        final old = DateTime.now().subtract(const Duration(days: 8));
        final t = RemoteTrade('u1_u2', doc(a: [robin], created: old), 'u1');
        expect(t.expired(DateTime.now()), isTrue);
        final h = offersHash([robin], [heron]);
        final s = RemoteTrade(
          'u1_u2',
          doc(a: [robin], b: [heron], aOk: h, bOk: h, created: old),
          'u1',
        );
        expect(s.expired(DateTime.now()), isFalse);
        expect(lockedCards([t]), {robin.key});
        expect(lockedCards([t], except: 'u1_u2'), isEmpty);
        final done = RemoteTrade('u1_u2', doc(a: [robin], aDone: true), 'u1');
        expect(lockedCards([done]), isEmpty);
        expect(tradeId('u2', 'u1'), tradeId('u1', 'u2'));
        expect(offersHash([robin], [heron]), offersHash([heron], [robin]));
      },
    );

    test('given cards leave the collection but still count', () async {
      SharedPreferences.setMockInitialValues({});
      final s = await Store.load();
      await s.answered(null, _b('robin'), null, true, '');
      final mine = s.cards.single;
      await s.trade([mine], [card('heron')]);
      expect(s.cards.single.birdId, 'heron');
      expect(s.cards.single.traded, isNotNull);
      expect(s.given.single.birdId, 'robin');
      expect(s.achievementCards.map((c) => c.birdId).toSet(), {
        'robin',
        'heron',
      });
    });
  });

  test('names: the language of the phone, else English', () {
    final j = {'en': 'Blackbird', 'fr': 'Merle noir', 'de': 'Amsel'};
    expect(localName(j, 'de'), 'Amsel');
    expect(localName(j, 'de_AT'), 'Amsel');
    expect(localName(j, 'fr'), 'Merle noir');
    expect(localName(j, 'es'), 'Blackbird'); // no Spanish name yet
    expect(_b('robin').nameIn('es'), 'robin');
  });

  test('covered area outline: outer cell sides only', () {
    expect(outlineEdges({'N48E002'}).length, 4);
    expect(
      outlineEdges({'N48E002', 'N48E004'}).length,
      6,
    ); // the shared side goes
    expect(outlineEdges({'N48E002', 'N50E002'}).length, 6);
  });

  test('covered area outline: enclaves filled, loops smoothed', () {
    final ring = {
      for (final la in [46, 48, 50])
        for (final lo in [2, 4, 6])
          if (!(la == 48 && lo == 4)) cellAt(la + 1.0, lo + 1.0),
    };
    expect(withEnclaves(ring), contains('N48E004'));
    expect(withEnclaves({'N48E002'}), {'N48E002'});
    final b = smoothOutline(outlineEdges({'N48E002'})).getBounds();
    expect(b.isEmpty, isFalse);
    expect(_cellRectForTest('N48E002').contains(b.center), isTrue);
  });

  test('missing-species scale: log, blue none missing, red the most', () {
    expect(heatPosition(0, 40, 900), 0); // none missing
    expect(heatPosition(40, 40, 900), 0); // the fewest
    expect(heatPosition(900, 40, 900), 1); // the most
    // One far cell (900) doesn't squash the rest: 200 sits half way, not at 0.19.
    expect(heatPosition(200, 40, 900), closeTo(0.52, 0.02));
    expect(heatPosition(90, 90, 90), 1); // all alike, some missing
    expect(HSVColor.fromColor(heatAt(0)).hue, closeTo(212, 1));
    expect(HSVColor.fromColor(heatAt(1)).hue, closeTo(0, 1));
    expect(missingAt(0, 40, 900), 40);
    expect(missingAt(1, 40, 900), 900);
    expect(missingRange({'a': (10, 50), 'b': (0, 30), 'c': (0, 0)}), (30, 40));
  });

  test('collection search ignores case and accents', () {
    expect(plainText('Eider à duvet'), 'eider a duvet');
    expect(plainText('Ánsar común'), 'ansar comun');
    expect(plainText('Großtrappe'), 'grostrappe');
    expect(plainText('Bécasseau'), 'becasseau');
  });

  test('name search matches the start of a word', () {
    final sandpiper = Bird.fromJson({
      'id': 'actitis_hypoleucos', 'latin': 'Actitis hypoleucos', //
      'en': 'Common Sandpiper', 'fr': 'Chevalier guignette',
      'order': 'o', 'family': 'f', 'photo': 'p', 'photoCredit': 'c',
      'number': 1, 'recordings': [], 'stats': <String, dynamic>{},
    });
    expect(nameMatches(sandpiper, 'tit', 'en'), isFalse); // inside "Actitis"
    expect(nameMatches(sandpiper, 'sand', 'en'), isTrue);
    expect(nameMatches(sandpiper, 'guig', 'fr'), isTrue);
    expect(nameMatches(sandpiper, 'common s', 'en'), isTrue);
    expect(nameMatches(sandpiper, 'hypo', 'en'), isTrue); // Latin
  });

  testWidgets('rarity stars: 4 and 5 stars glint, without errors', (
    tester,
  ) async {
    debugContentDir(Directory.systemTemp.createTempSync('eb_stars'));
    for (final level in [8, 10]) {
      final bird = Bird.fromJson(
        {
          'id': 'wallcreeper', 'latin': 'Tichodroma muraria', //
          'en': 'Wallcreeper', 'fr': 'Tichodrome',
          'order': 'o', 'family': 'f', 'photo': 'p', 'photoCredit': 'c',
          'number': 1, 'recordings': [], 'stats': <String, dynamic>{},
        },
        {6: 'legendary'},
        level,
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Center(
            child: SizedBox(
              width: 340,
              child: BirdCardView(
                bird: bird,
                card: rollCard(bird, null, rarity: 'rare'),
              ),
            ),
          ),
        ),
      );
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.star), findsNWidgets(level ~/ 2));
    }
  });

  testWidgets('card frames: each rarity\'s material paints, without errors', (
    tester,
  ) async {
    debugContentDir(Directory.systemTemp.createTempSync('eb_frames'));
    final bird = Bird.fromJson(
      {
        'id': 'wallcreeper', 'latin': 'Tichodroma muraria', //
        'en': 'Wallcreeper', 'fr': 'Tichodrome',
        'order': 'o', 'family': 'f', 'photo': 'p', 'photoCredit': 'c',
        'number': 1, 'recordings': [], 'stats': <String, dynamic>{},
      },
      {6: 'legendary'},
      8,
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: GridView.count(
          crossAxisCount: 2,
          childAspectRatio: 0.68,
          children: [
            for (final tier in tiers)
              BirdCardView(
                bird: bird,
                card: rollCard(bird, null, rarity: tier),
              ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'onboarding: Skip leads to the region and permissions, then ends',
    (tester) async {
      // The permission rows read Android: the full-screen permission is missing here.
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        const MethodChannel('early_bird/wake'),
        (call) async => call.method == 'fullScreen' ? false : true,
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('flutter.baseflow.com/permissions/methods'),
        (call) async => 1, // granted
      );
      SharedPreferences.setMockInitialValues({});
      store = await Store.load();
      expect(store.onboarded, isFalse);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const OnboardingScreen(),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Early Bird'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(store.onboarded, isFalse); // Skip doesn't skip the permissions
      expect(find.text('Choose a region'), findsOneWidget);
      expect(find.text('Alarm permissions'), findsOneWidget);
      expect(find.text('Fix'), findsOneWidget); // only the full-screen row
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(store.onboarded, isTrue);
      expect(find.text('open'), findsOneWidget); // back where it started
    },
  );

  testWidgets('settings: a difficulty tap shows at once', (tester) async {
    // The store set by the onboarding test above (it can be set only once).
    store.difficulty = Difficulty.easy;
    await tester.pump();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SettingsScreen(),
      ),
    );
    Set<Difficulty> shown() => tester
        .widget<SegmentedButton<Difficulty>>(
          find.byType(SegmentedButton<Difficulty>),
        )
        .selected;
    expect(shown(), {Difficulty.easy});
    for (final (label, d) in [
      ('Expert', Difficulty.expert),
      ('Medium', Difficulty.medium),
    ]) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(shown(), {d});
    }
  });

  testWidgets(
    'training: Plus offered on a full pile, countdown centered when empty',
    (tester) async {
      // The store set by the onboarding test above (it can be set only once).
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: TwitchScreen()),
        ),
      );
      await tester.pump();
      expect(find.textContaining('Streak:'), findsOneWidget); // the header
      expect(find.text('Early Bird Plus'), findsOneWidget);
      expect(find.byIcon(Icons.hourglass_empty), findsNothing);
      while (store.twitchReady(DateTime.now()) > 0) {
        await store.useTwitch();
      }
      await tester.pump(
        const Duration(seconds: 1),
      ); // the screen redraws each second
      expect(find.byIcon(Icons.hourglass_empty), findsOneWidget);
      expect(
        find.textContaining(RegExp(r'^\d\d:\d\d$')),
        findsOneWidget,
      ); // the countdown, once
      await tester.pumpWidget(const SizedBox()); // stops the pile's animations
    },
  );

  testWidgets(
    'reveal: review asked once from 15 cards, support line once from 30',
    (tester) async {
      final asked = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('dev.britannio.in_app_review'),
        (call) async => asked.add(call.method),
      );
      // The store set by the onboarding test above (it can be set only once).
      while (store.cards.length < 30) {
        await store.answered(null, _b('robin'), null, true, '');
      }
      Future<void> reveal() async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        RevealScreen(bird: _b('robin'), card: store.cards.last),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
      }

      await reveal();
      expect(find.text('Enjoying Early Bird? Buy me a coffee'), findsOneWidget);
      await tester.tap(find.byTooltip('Done'));
      await tester.pumpAndSettle();
      expect(asked, ['requestReview']);
      await reveal();
      expect(find.text('Enjoying Early Bird? Buy me a coffee'), findsNothing);
      await tester.tap(find.byTooltip('Done'));
      await tester.pumpAndSettle();
      expect(asked, ['requestReview']); // not again
    },
  );

  testWidgets('collection: Collected first, region view, sort by name, world', (
    tester,
  ) async {
    // The store set by the onboarding test above (it can be set only once).
    debugContentDir(Directory.systemTemp.createTempSync('eb_views'));
    species = {for (final b in birds) b.id: b};
    store.region = 'N48E002';
    tester.view.physicalSize = const Size(
      1080,
      6000,
    ); // every tile built at once
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: CollectionScreen()),
      ),
    );
    await tester.pump();
    List<String> ids() => [
      for (final t in tester.widgetList<CardTile>(find.byType(CardTile)))
        t.bird.id,
    ];
    // The default view: every copy collected (user, 2026-11-13).
    expect(find.text('Collected'), findsOneWidget);
    // The region's birds, picked in the drop-down, which closes the sheet.
    await tester.tap(find.byTooltip('Choose the view'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('°N').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('°N'), findsOneWidget); // the pill
    // One sheet for view, sort and filter: sort by name.
    await tester.tap(find.byTooltip('Choose the view'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Name'));
    await tester.pumpAndSettle();
    expect(ids(), [for (final b in birds) b.id]..sort());
    // Every bird of the world: picked in the drop-down, which closes the sheet.
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('World (').last);
    await tester.pumpAndSettle();
    expect(find.byType(DropdownButton<String>), findsNothing);
    expect(ids().length, species.length);
    store.region = null;
  });

  testWidgets('collection: Duplicates view, a pile opens into its copies', (
    tester,
  ) async {
    final saved = store.backup;
    final robin = _b('robin');
    await store.restore({
      ...saved,
      'cards': jsonEncode([
        // Same bird, rarity and art: the second Common is a duplicate.
        for (final r in ['common', 'rare', 'common'])
          rollCard(robin, null, rarity: r, drawnPhoto: (path: robin.photo)),
        rollCard(_b('heron'), null, rarity: 'epic'),
      ]),
    });
    addTearDown(() => store.restore(saved));
    species = {for (final b in birds) b.id: b};
    tester.view.physicalSize = const Size(1080, 6000); // every copy built
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: CollectionScreen()),
      ),
    );
    await tester.tap(find.byTooltip('Choose the view'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duplicates (1)').last); // one spare Common
    await tester.pumpAndSettle();
    expect(find.byType(CardTile), findsOneWidget); // the robin's pile only
    await tester.tap(find.byType(CardTile));
    await tester.pumpAndSettle(); // the Hero flight and the deal
    expect(tester.takeException(), isNull);
    final tiles = tester.widgetList<CardTile>(find.byType(CardTile)).toList();
    expect(tiles.length, 3);
    expect(tiles.first.card!.rarity, 'rare'); // best copy first
  });

  test('art: photo place; duplicates share bird, rarity and art', () {
    final robin = _b('robin');
    final n = robin.variants.length + 1;
    expect(robin.artOf(null), (1, n)); // older cards: the catalog photo
    expect(robin.artOf(robin.photo), (1, n));
    if (robin.variants.isNotEmpty) {
      expect(robin.artOf(robin.variants.last.photo), (n, n));
    }
    CardData card(String rarity, String photo, int q) => CardData.fromJson({
      ...rollCard(robin, null, rarity: rarity).toJson(),
      'photo': photo,
      'quality': q,
    });
    final low = card('common', robin.photo, 10);
    final high = card('common', robin.photo, 90);
    expect(spareCards([low, high, card('rare', robin.photo, 50)]), [low]);
  });

  testWidgets('tips: four tiles, unavailable without Google Play', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TipsScreen(),
      ),
    );
    // The Play lookup is a platform call: it needs real time to fail.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    for (final name in [
      'Espresso',
      'Cappuccino',
      'Breakfast',
      'Stabilized binoculars',
    ]) {
      expect(find.text(name), findsOneWidget);
    }
    expect(
      find.text('Purchases are not available on this phone.'),
      findsOneWidget,
    );
    // No price, no purchase: every tile is disabled.
    for (final b in tester.widgetList<OutlinedButton>(
      find.byType(OutlinedButton),
    )) {
      expect(b.onPressed, isNull);
    }
  });

  test('every catalog family has a bird group icon', () {
    final f = File('../pipeline/site/v1/species.json');
    if (!f.existsSync()) return; // the full catalog lives next to the app
    final families = {
      for (final b in jsonDecode(f.readAsStringSync()) as List)
        b['family'] as String,
    };
    expect(families.where((x) => familyGroup(x) == null), isEmpty);
    for (final g in familyGroups.keys) {
      expect(groupPath(g).getBounds().isEmpty, isFalse, reason: g);
    }
  });

  test('reminders: strongest nudge first, a different one to follow, at the habit hour', () {
    final now = DateTime(2026, 11, 22, 7, 30); // used at 7:30
    final first = reminderTime(now, reminderFirst);
    final second = reminderTime(first, reminderFollowUp);
    expect(first, DateTime(2026, 11, 25, 9, 30)); // kept from 9:00
    expect(second, DateTime(2026, 11, 29, 9, 30));
    expect(reminderTime(DateTime(2026, 1, 1, 23), reminderFirst).hour, 20);
    (Nudge, Nudge?) pick({
      bool trade = false,
      bool series = false,
      DateTime? first2,
      int missing = 40,
    }) => pickNudges(
      now: now,
      first: first,
      second: first2 ?? second,
      trade: trade,
      series: series,
      seasonal: true,
      missing: missing,
    );
    expect(pick(trade: true, series: true), (Nudge.trade, Nudge.series));
    expect(pick(series: true), (Nudge.series, Nudge.pile));
    expect(pick(), (Nudge.pile, Nudge.missing));
    // The follow-up falls in December: the new month's birds.
    expect(pick(first2: DateTime(2026, 12, 1)), (Nudge.pile, Nudge.month));
    expect(pick(missing: 0), (Nudge.pile, null));
  });

  test(
    'ranking reminder: ~2 days before the UTC month ends, then next month',
    () {
      final mid = rankingReminderTime(DateTime(2026, 11, 10, 7, 30));
      expect((mid.month, mid.hour, mid.minute), (11, 9, 30));
      expect(
        mid.day,
        inInclusiveRange(28, 29),
      ); // the local day depends on the time zone
      final late = rankingReminderTime(DateTime(2026, 11, 30, 12));
      expect((late.month, late.day >= 29), (12, true));
    },
  );
}

Rect _cellRectForTest(String id) =>
    Rect.fromPoints(project(50, 2), project(48, 4)); // N48E002's corners
