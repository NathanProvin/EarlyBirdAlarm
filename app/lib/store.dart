import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:alarm/alarm.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'birds.dart';
import 'cards.dart';
import 'content.dart';
import 'ios_alarms.dart';
import 'series.dart';
import 'ui/theme.dart';

class AlarmData {
  AlarmData({
    required this.id,
    required this.hour,
    required this.minute,
    this.days = const {},
    this.enabled = true,
    this.label = '',
    this.snoozeMinutes = 10,
    this.backupMinutes = 3,
  });

  AlarmData.fromJson(Map<String, dynamic> j)
    : this(
        id: j['id'] as int,
        hour: j['hour'] as int,
        minute: j['minute'] as int,
        days: {...(j['days'] as List).cast<int>()},
        enabled: j['enabled'] as bool,
        label: j['label'] as String,
        snoozeMinutes: j['snoozeMinutes'] as int,
        backupMinutes: j['backupMinutes'] as int? ?? 3, // older alarms: on
      );

  final int id;
  int hour;
  int minute;
  Set<int> days; // DateTime.monday..sunday; empty = rings once
  bool enabled;
  String label;
  int snoozeMinutes;
  int backupMinutes; // the rooster rings this long after the bird if unanswered; 0 = off

  Map<String, dynamic> toJson() => {
    'id': id,
    'hour': hour,
    'minute': minute,
    'days': days.toList()..sort(),
    'enabled': enabled,
    'label': label,
    'snoozeMinutes': snoozeMinutes,
    'backupMinutes': backupMinutes,
  };
}

/// The backup alarm of alarm [id]: a rooster at full volume over the bird if nobody
/// answers (see Store.save). Alarm ids stay far below this offset.
int backupId(int id) => id + backupOffset;
const backupOffset = 100000;

/// A ringing bird starts silent and rises linearly to full volume over [ringFade]; the
/// phone starts vibrating after [ringVibrate] (RingScreen). Testers found the old start
/// harsh (2026-11-10).
const ringFade = Duration(seconds: 60);
const ringVibrate = Duration(seconds: 40);
const roosterAsset = 'assets/rooster.m4a'; // credit: l10n creditsBody

/// The alarm a ringing id belongs to: itself, or the one it backs up.
int mainIdOf(int id) => id >= backupOffset ? id - backupOffset : id;

/// The first time after [now] at [a]'s hour and minute on one of its days.
DateTime nextRing(AlarmData a, DateTime now) {
  for (var i = 0; ; i++) {
    final t = DateTime(now.year, now.month, now.day + i, a.hour, a.minute);
    if (t.isAfter(now) && (a.days.isEmpty || a.days.contains(t.weekday))) {
      return t;
    }
  }
}

/// Twitch mode: up to [twitchMax] quizzes, one more every [twitchEvery]. The count is
/// derived from one timestamp: whole periods elapsed since [start], capped.
const twitchMax = 5;

/// Developer tools, off in every normal build (test or release): the dev rows in Credits
/// and a 1-minute Twitch Zone. On only with `flutter build … --dart-define=DEV_TOOLS=true`.
const devTools = bool.fromEnvironment('DEV_TOOLS');

// 15 min (10 until the 2026-10-31 balance pass); 1 min with devTools to try it quickly.
const twitchEvery = Duration(minutes: devTools ? 1 : 15);

/// Twitch Plus (one-time purchase, see purchases.dart): a booster every minute.
const twitchPlusEvery = Duration(minutes: 1);

/// `--dart-define=HIDE_PLUS=true`: a build that shows the app as without Plus (to check
/// its layouts) while the purchase stays saved; a normal build brings Plus back.
const _hidePlus = bool.fromEnvironment('HIDE_PLUS');

int twitchCharges(
  DateTime start,
  DateTime now, [
  Duration every = twitchEvery,
]) => min(twitchMax, now.difference(start).inSeconds ~/ every.inSeconds);

/// Time until the next quiz comes back (meaningless when full).
Duration twitchNextIn(
  DateTime start,
  DateTime now, [
  Duration every = twitchEvery,
]) =>
    every -
    Duration(seconds: now.difference(start).inSeconds % every.inSeconds);

/// The new start after using one quiz: charges above the cap are dropped first.
DateTime twitchUse(
  DateTime start,
  DateTime now, [
  Duration every = twitchEvery,
]) {
  final full = now.subtract(every * twitchMax);
  return (start.isBefore(full) ? full : start).add(every);
}

/// How many recently heard birds a new ring avoids.
const recentCount = 10;

/// Alarms, streak, recent birds and settings, saved in shared_preferences.
class Store extends ChangeNotifier {
  Store._(this._prefs);
  final SharedPreferences _prefs;

  static Future<Store> load() async =>
      Store._(await SharedPreferences.getInstance());

  /// The pile's cards held by scheduled alarms (alarm id → song): the next draw takes the
  /// top card no alarm holds, so two alarms, or an alarm and a booster, never share one.
  final _held = <int, String>{};
  final _heldBird =
      <int, String>{}; // alarm id → bird, for its Shiny photo (#10)

  List<AlarmData> get alarms => [
    for (final j in jsonDecode(_prefs.getString('alarms') ?? '[]') as List)
      AlarmData.fromJson(j as Map<String, dynamic>),
  ]..sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));

  int get streak => _prefs.getInt('streak') ?? 0;

  /// See [twitchCharges]; a new player starts full.
  DateTime get twitchStart =>
      DateTime.fromMillisecondsSinceEpoch(_prefs.getInt('twitchStart') ?? 0);

  /// Boosters won by completing series: on top of the timed ones, used first.
  int get twitchBonus => _prefs.getInt('twitchBonus') ?? 0;

  /// Plus on: bought for life (restored from Google Play after a reinstall), or a 1-month
  /// / 1-year pass still running (1.4.1).
  bool get twitchPlus =>
      !_hidePlus &&
      ((_prefs.getBool('twitchPlus') ?? false) ||
          plusUntil.isAfter(DateTime.now()));

  /// Plus for life bought.
  set twitchPlus(bool on) =>
      _prefs.setBool('twitchPlus', on).then((_) => notifyListeners());

  /// The end of the Plus passes (one-off, no renewal; 1970: none). Kept in the cloud
  /// backup: a consumed pass isn't restored by Google Play.
  DateTime get plusUntil =>
      DateTime.fromMillisecondsSinceEpoch(_prefs.getInt('plusUntil') ?? 0);

  /// A pass bought (Google Play [order]): [days] more, from now or from the running
  /// pass's end. Each order counts once (Play can deliver it again).
  Future<void> addPlus(String order, int days) async {
    final done = _prefs.getStringList('plusOrders') ?? const <String>[];
    if (done.contains(order)) return;
    final now = DateTime.now();
    final from = plusUntil.isAfter(now) ? plusUntil : now;
    await _prefs.setInt(
      'plusUntil',
      from.add(Duration(days: days)).millisecondsSinceEpoch,
    );
    await _prefs.setStringList('plusOrders', [...done, order]);
    notifyListeners();
  }

  /// Time between two Twitch boosters.
  Duration get twitchPeriod => twitchPlus ? twitchPlusEvery : twitchEvery;

  /// Twitch quizzes available now: the timed ones plus the bonus.
  int twitchReady(DateTime now) =>
      twitchCharges(twitchStart, now, twitchPeriod) + twitchBonus;

  /// Uses one Twitch quiz (the caller checks there is one): a bonus one first, so the
  /// timed ones keep coming back.
  Future<void> useTwitch() async {
    if (twitchBonus > 0) {
      await _prefs.setInt('twitchBonus', twitchBonus - 1);
    } else {
      final start = twitchUse(twitchStart, DateTime.now(), twitchPeriod);
      await _prefs.setInt('twitchStart', start.millisecondsSinceEpoch);
    }
    notifyListeners();
  }

  /// The longest streak ever (alarms and Training).
  int get bestStreak => max(_prefs.getInt('bestStreak') ?? 0, streak);

  /// Alarm answers only, for the streak achievements ("Perfect week", "Iron streak"):
  /// Training would make them too easy (decided 2026-11-10). Until 1.0.1 the streak was
  /// alarms only, so the old values seed these.
  int get alarmStreak =>
      _prefs.getInt('alarmStreak') ?? _prefs.getInt('streak') ?? 0;
  int get bestAlarmStreak => max(
    _prefs.getInt('bestAlarmStreak') ?? _prefs.getInt('bestStreak') ?? 0,
    alarmStreak,
  );

  /// Series and achievements already collected ("region:id" for series, "id#n" for an
  /// achievement's tier n; before the tiers, the achievement's id). Before 2026-10-31
  /// completing one gave a Twitch booster at once; those stay collected.
  Set<String> get _collected => {...?_prefs.getStringList('seriesDone')};
  String _collectKey(SeriesState s) =>
      s.series == null ? '${s.id}#${s.tier + 1}' : '$region:${s.id}';

  /// Friends who joined through this player's invite link, as last counted online
  /// (account.dart): the Influencer achievement works offline.
  int get friends => _prefs.getInt('friends') ?? 0;
  set friends(int n) {
    if (n == friends) return;
    _prefs.setInt('friends', n);
    notifyListeners();
  }

  /// Cards forged (the Crafter achievement); boosters from the forge don't count.
  int get crafted => _prefs.getInt('crafted') ?? 0;

  /// Duels won against friends (the 1v1 achievement).
  int get duelsWon => _prefs.getInt('duelsWon') ?? 0;

  /// Cards won in duels (the Card stealer achievement).
  int get duelCards => _prefs.getInt('duelCards') ?? 0;

  /// Lures used, ever (the Bird Caller achievement).
  int get lured => _prefs.getInt('lured') ?? 0;

  /// Podium tiers reached (podiumTiers of the best place seen in any month).
  int get podium => _prefs.getInt('podium') ?? 0;

  /// A place seen in a month's ranking: keeps the best Podium tier reached.
  void notePodium(int rank, int total) {
    final n = podiumTiers(rank, total);
    if (n <= podium) return;
    _prefs.setInt('podium', n);
    notifyListeners();
  }

  /// The region's series and the achievements, as they stand.
  List<SeriesState> get seriesNow => seriesStates(birds, achievementCards, (
    bestStreak: bestStreak,
    bestAlarmStreak: bestAlarmStreak,
    given: given.where((c) => !c.lost).length,
    duelsWon: duelsWon,
    duelCards: duelCards,
    friends: friends,
    crafted: crafted,
    podium: podium,
    lured: lured,
    collected: _collected,
  ));

  /// Completed and not collected yet: its badge glows until tapped.
  bool claimable(SeriesState s) => s.complete && !_isCollected(s);

  /// A series' reward is earned once, in any region (2026-12-04: changing region let the
  /// same series be collected again and again).
  bool _isCollected(SeriesState s) => s.series == null
      ? _collected.contains(_collectKey(s))
      : _collected.any((k) => k.endsWith(':${s.id}'));

  /// Anything to collect on the Series screen (a dot on its button).
  bool get anyClaimable => seriesNow.any(claimable);

  /// Collects a completed series or achievement: a card of its guaranteed [SeriesState.reward]
  /// rarity, of one of the series' birds (an achievement: a bird drafted as for a ring).
  /// Null when already collected: marked before any await, so a repeated tap on the badge
  /// gets nothing (2026-12-04, like the forge).
  Future<CardData?> claim(SeriesState s, [Random? random]) async {
    if (!claimable(s)) return null;
    final marked = _prefs.setStringList('seriesDone', [
      ..._collected,
      _collectKey(s),
    ]); // the prefs cache changes at once
    random ??= Random();
    final bird = s.birds.isNotEmpty
        ? s.birds[random.nextInt(s.birds.length)]
        : pickBird(
            recent,
            monthFor(DateTime.now()),
            difficulty,
            (_) => true,
            random,
          )!.$1;
    final card = rollCard(
      bird,
      region,
      rarity: s.reward,
      recording: bird.recordings.firstOrNull?.file,
      random: random,
    );
    await marked;
    await _add(card);
    notifyListeners();
    return card;
  }

  /// Saves a card won outside a quiz (a series, a gift): its bird is no longer "heard".
  /// Its own photo (a variant, a Shiny) is waited for as at a quiz's reveal (4 s at most;
  /// else the catalog photo shows until the next sync fetches it).
  Future<void> _add(CardData card) async {
    await _saveCards([...cards, card]);
    if (card.photo case final p? when !localFile(p).existsSync()) {
      await download(p)
          .timeout(const Duration(seconds: 4), onTimeout: () => false);
    }
    await _prefs.setStringList('heard', [
      for (final id in heard)
        if (id != card.birdId) id,
    ]);
    notifyListeners();
  }

  /// A gift card of [rarity] from the region (a code, the welcome card): 'shiny' gives one
  /// of the region's Shiny birds, or a Legendary when it has none. Null before the region's
  /// birds are known (the gift waits for the next launch).
  Future<CardData?> gift(String rarity, [Random? random]) async {
    random ??= Random();
    final shinies = [
      for (final b in birds)
        if (b.shiny.isNotEmpty) b,
    ];
    final bird = rarity == 'shiny' && shinies.isNotEmpty
        ? shinies[random.nextInt(shinies.length)]
        : pickBird(
            recent,
            monthFor(DateTime.now()),
            difficulty,
            (_) => true,
            random,
          )?.$1;
    if (bird == null) return null;
    final card = rollCard(
      bird,
      region,
      rarity: rarity, // rollCard turns 'shiny' into Legendary for a bird without one
      recording: bird.recordings.firstOrNull?.file,
      random: random,
    );
    await _add(card);
    return card;
  }

  /// The profile page (2026-11-13), cached so it shows offline; `profiles/{uid}` in
  /// Firestore is the copy other players read (profile.dart).
  String? get username => _prefs.getString('username');
  set username(String? n) {
    n == null ? _prefs.remove('username') : _prefs.setString('username', n);
    notifyListeners();
  }

  /// When the @name was last chosen by the player (null: still the automatic one).
  DateTime? get renamedAt => switch (_prefs.getInt('renamedAt')) {
    final ms? => DateTime.fromMillisecondsSinceEpoch(ms),
    null => null,
  };
  set renamedAt(DateTime? t) => t == null
      ? _prefs.remove('renamedAt')
      : _prefs.setInt('renamedAt', t.millisecondsSinceEpoch);

  /// The profile picture: a card's bird and photo, its rarity (the ring's colour) and the
  /// round crop (zoom, then the offset as a share of the circle's size).
  Map<String, dynamic>? get avatar => switch (_prefs.getString('avatar')) {
    final j? => jsonDecode(j) as Map<String, dynamic>,
    null => null,
  };
  set avatar(Map<String, dynamic>? a) {
    a == null
        ? _prefs.remove('avatar')
        : _prefs.setString('avatar', jsonEncode(a));
    notifyListeners();
  }

  /// The 3 cards of the hall of fame (card keys; "" for an empty slot).
  List<String> get hall => _prefs.getStringList('hall') ?? const ['', '', ''];
  set hall(List<String> keys) {
    _prefs.setStringList('hall', keys);
    notifyListeners();
  }

  /// Remote trades already applied on this phone ("id|hash"): a swap is applied once.
  Set<String> get tradesApplied => {...?_prefs.getStringList('tradesApplied')};
  set tradesApplied(Set<String> keys) =>
      _prefs.setStringList('tradesApplied', keys.toList());

  /// A remote trade waits for this player: a dot on the profile icon (remote_trade.dart).
  bool get tradeWaiting => _tradeWaiting;
  bool _tradeWaiting = false;
  set tradeWaiting(bool v) {
    if (v == _tradeWaiting) return;
    _tradeWaiting = v;
    notifyListeners();
  }

  /// Players whose friend requests are hidden (kept in the backup).
  Set<String> get blocked => {...?_prefs.getStringList('blocked')};
  set blocked(Set<String> uids) {
    _prefs.setStringList('blocked', uids.toList());
    notifyListeners();
  }

  /// The friend whose invite link brought this install (their account id), read once from
  /// the Play referrer (see account.dart); their welcome card is given while [welcomed] is false.
  String? get invitedBy => _prefs.getString('invitedBy');
  set invitedBy(String? uid) => uid == null
      ? _prefs.remove('invitedBy')
      : _prefs.setString('invitedBy', uid);
  bool get welcomed => _prefs.getBool('welcomed') ?? false;
  set welcomed(bool v) => _prefs.setBool('welcomed', v);

  /// The Play referrer was read and the referral written (or there was none).
  bool get referrerDone => _prefs.getBool('referrerDone') ?? false;
  set referrerDone(bool v) => _prefs.setBool('referrerDone', v);

  /// Ids of the last birds heard, newest first.
  List<String> get recent => _prefs.getStringList('recent') ?? [];

  /// Song files that already rang, newest first (see [fresh]): the deck moves on to new
  /// songs. Longer than the songs kept on the phone (keepSongs), so all of those count.
  List<String> get played => _prefs.getStringList('played') ?? [];
  static const playedCount = 200;

  Difficulty get difficulty =>
      Difficulty.values[_prefs.getInt('difficulty') ?? Difficulty.easy.index];
  set difficulty(Difficulty d) =>
      _prefs.setInt('difficulty', d.index).then((_) => notifyListeners());

  /// The introduction was seen (or skipped): it shows once, on first launch.
  /// The release notes last shown (main.dart's releaseNotes).
  String? get notesSeen => _prefs.getString('notesSeen');
  set notesSeen(String? id) => _prefs.setString('notesSeen', id ?? '');

  bool get onboarded => _prefs.getBool('onboarded') ?? false;
  set onboarded(bool on) =>
      _prefs.setBool('onboarded', on).then((_) => notifyListeners());

  /// Closing a card reveal asks Google's in-app review once, from 15 cards, and the
  /// reveal shows a support line once, from 30 cards (decided 2026-11-10).
  /// Has at least one friend (profile.dart): trades and challenges are checked in the
  /// background only then.
  bool get hasFriends => _prefs.getBool('hasFriends') ?? false;
  set hasFriends(bool on) => _prefs.setBool('hasFriends', on);

  /// Trade proposals and challenges already announced in a popup (invites.dart).
  Set<String> get invitesShown => {...?_prefs.getStringList('invitesShown')};
  set invitesShown(Set<String> keys) => _prefs.setStringList(
    'invitesShown',
    keys.toList().reversed.take(50).toList().reversed.toList(),
  );

  bool get reviewAsked => _prefs.getBool('reviewAsked') ?? false;
  set reviewAsked(bool on) => _prefs.setBool('reviewAsked', on);
  bool get supportNudged => _prefs.getBool('supportNudged') ?? false;
  set supportNudged(bool on) => _prefs.setBool('supportNudged', on);

  /// Cards and boosters lean as the phone moves (ui/gyro.dart).
  bool get gyro => _prefs.getBool('gyro') ?? true;
  set gyro(bool on) =>
      _prefs.setBool('gyro', on).then((_) => notifyListeners());

  /// Come-back reminders after a few days away (reminders.dart); on by default (user).
  bool get reminders => _prefs.getBool('reminders') ?? true;
  set reminders(bool on) =>
      _prefs.setBool('reminders', on).then((_) => notifyListeners());

  /// Ignore the season: any bird of the region can ring.
  bool get allBirds => _prefs.getBool('allBirds') ?? false;
  set allBirds(bool on) =>
      _prefs.setBool('allBirds', on).then((_) => notifyListeners());

  /// Color theme: 'system' (Blue Tit, or Blackbird in the phone's dark mode) or a bird
  /// of [palettes]. A theme from an older version (dawn, dusk, forest) falls back to 'system'.
  String get theme => switch (_prefs.getString('theme')) {
    final t? when palettes.containsKey(t) => t,
    _ => 'system',
  };
  set theme(String name) =>
      _prefs.setString('theme', name).then((_) => notifyListeners());

  /// 'en', 'fr', or null to follow the phone.
  String? get language => _prefs.getString('language');
  set language(String? code) =>
      (code == null
              ? _prefs.remove('language')
              : _prefs.setString('language', code))
          .then((_) => notifyListeners());

  /// Region id from the catalog (a GPS cell like N48E002, or a country / bioregion like FR, US-NE).
  /// Where the user dropped the region pin (lat, lon); null before the pin picker.
  (double, double)? get pin =>
      switch ((_prefs.getDouble('pinLat'), _prefs.getDouble('pinLon'))) {
        (final lat?, final lon?) => (lat, lon),
        _ => null,
      };
  Future<void> setPin(double lat, double lon) async {
    await _prefs.setDouble('pinLat', lat);
    await _prefs.setDouble('pinLon', lon);
  }

  String? get region => _prefs.getString('region');
  set region(String? id) =>
      (id == null ? _prefs.remove('region') : _prefs.setString('region', id))
          .then((_) => notifyListeners());

  /// Schedules every enabled alarm the alarm plugin doesn't have, e.g. after a Google
  /// backup restore (only our preferences are backed up, not the plugin's schedule).
  /// Reads which pile cards the scheduled alarms hold: before the first screen, so a
  /// booster opened at launch can't take an alarm's card (2026-11-11).
  Future<void> loadHeld() async {
    try {
      for (final (id, payload) in await _scheduled()) {
        if (_songOf(payload) case final song?) _held[id] = song;
        if (_birdOf(payload) case final bird?) _heldBird[id] = bird;
      }
    } on Object catch (e) {
      debugPrint('alarms: $e');
    }
  }

  Future<void> healAlarms() async {
    final scheduled = {for (final (id, _) in await _scheduled()) id};
    final title = _prefs.getString('notificationTitle') ?? 'Guess the bird!';
    for (final a in alarms.where(
      (a) =>
          a.enabled &&
          (!scheduled.contains(a.id) ||
              // iOS: AlarmKit keeps the backup with its alarm (no separate record).
              (!iOS &&
                  a.backupMinutes > 0 &&
                  !scheduled.contains(backupId(a.id)))),
    )) {
      await save(a, title);
    }
  }

  /// Picks new birds for every alarm, e.g. after a region change.
  Future<void> rescheduleAll() async {
    // The banner title last used, in the app's language (the store has no locale).
    final title = _prefs.getString('notificationTitle') ?? 'Guess the bird!';
    for (final a in alarms.where((a) => a.enabled)) {
      await save(a, title);
    }
  }

  /// Background catch-up with the chosen region (see syncRegion); when its data
  /// changed, every alarm gets a bird from the new data.
  Future<void> sync() async {
    final r = region;
    if (r == null) return;
    // Songs of scheduled alarms must stay on the phone through the clean-up.
    final scheduled = {
      for (final (_, payload) in await _scheduled()) ?_songOf(payload),
    };
    if (await syncRegion(
      r,
      monthFor(DateTime.now()),
      difficulty,
      heard: recent.toSet(), // the deck rotates past the birds just heard
      played: resting(monthFor(DateTime.now())),
      keep: scheduled,
      // Read when needed, so a draw made during this sync keeps its photo too.
      wanted: () => {...ownedPhotos, ..._pendingPhotos},
    )) {
      await rescheduleAll();
      notifyListeners();
    }
    _prepareQuizzes();
  }

  /// The alarms scheduled ahead, (id, payload): the plugin's on Android; on iOS, AlarmKit's
  /// as recorded in [_kitAlarms] (a one-time alarm whose time has passed no longer counts,
  /// so healAlarms sets it again after a Stop on the system alert).
  Future<List<(int, String?)>> _scheduled() async {
    if (!iOS) {
      return [for (final a in await Alarm.getAlarms()) (a.id, a.payload)];
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    return [
      for (final MapEntry(:key, :value) in _kitAlarms.entries)
        if (value['repeat'] == true || (value['at'] as int) > now)
          (int.parse(key), value['payload'] as String?),
    ];
  }

  /// iOS: the AlarmKit alarms set, by id: {payload, at (ms), repeat}.
  Map<String, Map<String, dynamic>> get _kitAlarms => (jsonDecode(
    _prefs.getString('kitAlarms') ?? '{}',
  ) as Map<String, dynamic>).cast<String, Map<String, dynamic>>();
  Future<void> _setKitAlarm(int id, Map<String, dynamic>? value) =>
      _prefs.setString(
        'kitAlarms',
        jsonEncode({..._kitAlarms..remove('$id'), '$id': ?value}),
      );

  /// The song file an alarm will play, from its payload {"bird", "rec"} (null if older).
  static String? _songOf(String? payload) => _field(payload, 'rec');
  static String? _birdOf(String? payload) => _field(payload, 'bird');
  static String? _field(String? payload, String key) {
    try {
      return (jsonDecode(payload ?? '') as Map<String, dynamic>)[key]
          as String?;
    } on Object {
      return null;
    }
  }

  /// The month whose birds ring at [at], or null with "All birds".
  int? monthFor(DateTime at) => allBirds ? null : at.month;

  AlarmData? byId(int id) => alarms.where((a) => a.id == id).firstOrNull;

  int get nextId => alarms.fold(0, (m, a) => a.id > m ? a.id : m) + 1;

  /// Saves [a] (adds it if new) and schedules or cancels its ring.
  /// [notificationTitle] is passed in because the store has no locale.
  Future<void> save(AlarmData a, String notificationTitle) async {
    await _prefs.setString('notificationTitle', notificationTitle);
    await _write([...alarms.where((x) => x.id != a.id), a]);
    if (!a.enabled) {
      await stopRing(a.id);
      return;
    }
    final at = nextRing(a, DateTime.now());
    final (bird, rec) = pickNext(at, forAlarm: a.id);
    await _schedule(a, at, bird.id, rec.file, notificationTitle);
  }

  /// Sets alarm [a] to ring at [at] with [birdId]'s recording [recFile], and its backup.
  /// [once]: a snooze rings once even for an alarm with days (iOS: not AlarmKit's weekly
  /// repeat).
  Future<void> _schedule(
    AlarmData a,
    DateTime at,
    String birdId,
    String recFile,
    String notificationTitle, {
    bool once = false,
  }) async {
    _held[a.id] = recFile;
    _heldBird[a.id] = birdId;
    final payload = jsonEncode({'bird': birdId, 'rec': recFile});
    final notification = NotificationSettings(
      title: notificationTitle, // big bold line of the banner
      body: a.label.isEmpty ? 'Early Bird' : a.label,
      androidStopAlarmOnDismiss: false, // only a guess stops it
      icon: 'ic_notification', // white logo, res/drawable-*dpi
      iconColor: coral,
    );
    if (iOS && !ringsNow(at, DateTime.now())) {
      final repeat = !once && a.days.isNotEmpty;
      await kitSchedule(
        id: a.id,
        at: at,
        hour: a.hour,
        minute: a.minute,
        weekdays: repeat ? kitWeekdays(a.days) : const [],
        sound: phonePath(recFile),
        title: notification.body,
        guess: notificationTitle,
      );
      await _setKitAlarm(a.id, {
        'payload': payload,
        'at': at.millisecondsSinceEpoch,
        'repeat': repeat,
      });
    } else {
      await _ringInApp(a, at, recFile, payload, notification);
    }
    if (a.backupMinutes == 0) {
      await (iOS ? kitCancel(backupId(a.id)) : Alarm.stop(backupId(a.id)));
      return;
    }
    if (iOS) {
      // The rooster, if the bird wasn't guessed (Stop on the alert, or the app left).
      await kitSchedule(
        id: backupId(a.id),
        at: at.add(Duration(minutes: a.backupMinutes)),
        hour: a.hour,
        minute: a.minute,
        sound: roosterAsset,
        title: notification.body,
        guess: notificationTitle,
      );
      return;
    }
    // The backup: a rooster at full volume over the bird, the volume buttons locked.
    // Scheduled by Android like the alarm, so it rings even if the app was closed.
    await Alarm.set(
      alarmSettings: AlarmSettings(
        id: backupId(a.id),
        dateTime: at.add(Duration(minutes: a.backupMinutes)),
        assetAudioPath: roosterAsset,
        payload: payload, // the same quiz, whichever of the two opens the app
        allowAlarmOverlap: true,
        volumeSettings: const VolumeSettings.fixed(
          volume: 1,
          volumeEnforced: true,
        ),
        notificationSettings: notification,
      ),
    );
  }

  /// The plugin's ring: every alarm on Android; on iOS only one due now, in the open app.
  Future<void> _ringInApp(
    AlarmData a,
    DateTime at,
    String recFile,
    String payload,
    NotificationSettings notification,
  ) async {
    final path = phonePath(recFile);
    await Alarm.set(
      alarmSettings: AlarmSettings(
        id: a.id,
        dateTime: at,
        // iOS: the plugin reads a downloaded file relative to Documents (content/…).
        assetAudioPath: iOS && path != null && !path.startsWith('assets/')
            ? 'content/$recFile'
            : path,
        payload: payload,
        // The phone's alarm volume goes to the maximum while it rings (put back after):
        // a low alarm volume once let the user sleep through. The song fades up from
        // silence (the plugin interpolates linearly between steps), so the start is gentle.
        // iOS: AlarmKit already woke the player, who tapped "Guess the bird": no fade.
        volumeSettings: iOS
            ? const VolumeSettings.fixed(volume: 1)
            : VolumeSettings.staircaseFade(
                volume: 1,
                fadeSteps: [
                  VolumeFadeStep(Duration.zero, 0),
                  VolumeFadeStep(ringFade, 1),
                ],
              ),
        // The plugin's vibration starts at once: RingScreen starts one at ringVibrate.
        vibrate: false,
        notificationSettings: notification,
        // iOS: no silent audio to keep the app alive, no "app killed" warning: AlarmKit
        // rings the scheduled alarms.
        warningNotificationOnKill: !iOS,
        iOSBackgroundAudio: !iOS,
      ),
    );
  }

  /// iOS: "Guess the bird" was tapped on AlarmKit's alert of alarm [id] (or its rooster):
  /// the same bird rings now in the app, which opens RingScreen (Alarm.ringing).
  Future<void> ringOpened(int id) async {
    final a = byId(mainIdOf(id));
    final payload = _kitAlarms['${mainIdOf(id)}']?['payload'] as String?;
    final (bird, rec) = (_birdOf(payload), _songOf(payload));
    if (a == null || bird == null || rec == null) return;
    await _schedule(
      a,
      DateTime.now(),
      bird,
      rec,
      _prefs.getString('notificationTitle') ?? 'Guess the bird!',
    );
  }

  /// Stops alarm [id] (or the one a backup id belongs to) and its backup.
  Future<void> stopRing(int id) async {
    _held.remove(mainIdOf(id));
    _heldBird.remove(mainIdOf(id));
    await Alarm.stop(mainIdOf(id));
    await Alarm.stop(backupId(mainIdOf(id)));
    if (iOS) {
      await kitCancel(mainIdOf(id));
      await kitCancel(backupId(mainIdOf(id)));
      await _setKitAlarm(mainIdOf(id), null);
    }
  }

  /// Snooze: the ringing alarm and its backup ring again after its snooze time, with
  /// the same bird.
  Future<void> snooze(AlarmSettings ringing) async {
    final a = byId(mainIdOf(ringing.id));
    await stopRing(ringing.id);
    final at = DateTime.now().add(Duration(minutes: a?.snoozeMinutes ?? 10));
    final song = jsonDecode(ringing.payload ?? '{}') as Map<String, dynamic>;
    if (a == null || song['bird'] == null || song['rec'] == null) {
      // An alarm deleted meanwhile, or an older payload: the same settings again.
      await Alarm.set(
        alarmSettings: ringing.copyWith(id: mainIdOf(ringing.id), dateTime: at),
      );
      return;
    }
    await _schedule(
      a,
      at,
      song['bird'] as String,
      song['rec'] as String,
      _prefs.getString('notificationTitle') ?? 'Guess the bird!',
      once: true,
    );
  }

  /// The bird and recording to play at [at]: the top card of the pile ([deckPile]) that
  /// no other alarm holds ([forAlarm]: the alarm being scheduled may take its own card
  /// back). An empty pile (offline, first launch): any downloaded song, then the bundled
  /// birds of the region, then any.
  (Bird, Recording) pickNext(DateTime at, {int? forAlarm}) {
    final clock = Stopwatch()..start();
    final held = {
      for (final MapEntry(:key, :value) in _held.entries)
        if (key != forAlarm) value,
    };
    final next =
        _takeLure(at, held) ??
        deckPile(
          monthFor(at),
          difficulty,
          resting(monthFor(at)),
        ).where((c) => !held.contains(c.$2.file)).firstOrNull ??
        _fallback(at);
    _drawPhoto(next.$1, next.$2.file, alarm: forAlarm != null);
    _drawChoices(next.$1, next.$2.file, monthFor(at));
    // Timing log (dev builds): the draw, pile building included.
    if (devTools) {
      debugPrint('perf: draw ${clock.elapsedMicroseconds / 1000} ms');
    }
    return next;
  }

  /// Lure (Plus, 2026-11-27; FR "Repasse"): a bird called from Training, 3 times a day.
  /// The next card drawn, Training or an alarm, has one chance in two of being it; a
  /// miss uses the call up. shortcut: an alarm re-picked later (region change) loses
  /// a lured card it held, fine while lures are a nudge.
  static const lureMax = 3;
  String _today(DateTime now) => '${now.year}-${now.month}-${now.day}';
  int lureLeft(DateTime now) => _prefs.getString('lureDay') == _today(now)
      ? max(0, lureMax - (_prefs.getInt('lureUses') ?? 0))
      : lureMax;

  /// Calls [birdId] (its song already downloaded by the caller): one use of today's.
  Future<void> lure(String birdId, DateTime now) async {
    final used = lureMax - lureLeft(now);
    await _prefs.setString('lureDay', _today(now));
    await _prefs.setInt('lureUses', used + 1);
    await _prefs.setInt('lured', lured + 1);
    await _prefs.setString('lure', birdId);
    notifyListeners();
  }

  /// The lured bird's card for this draw (50 %), from its songs on the phone; null on a
  /// miss, with no lure, or when the bird can't ring now. The lure goes either way.
  (Bird, Recording)? _takeLure(DateTime at, Set<String> held) {
    final id = _prefs.getString('lure');
    if (id == null) return null;
    unawaited(_prefs.remove('lure'));
    if (Random().nextBool()) return null;
    final bird = pool(
      monthFor(at),
      difficulty,
    ).keys.where((b) => b.id == id).firstOrNull;
    if (bird == null) return null;
    final songs = songsOnPhone();
    final rec = bird
        .playable(difficulty)
        .where((r) => songs.containsKey(r.file) && !held.contains(r.file))
        .firstOrNull;
    return rec == null ? null : (bird, rec);
  }

  /// The card photo of each pending draw (song → photo, "" for the catalog photo), picked
  /// at the draw so it downloads while the song plays: the reveal needn't wait
  /// (2026-11-11). Kept in the preferences: an alarm's draw outlives an app restart.
  Map<String, String> get _drawn => {
    for (final e
        in (jsonDecode(_prefs.getString('drawnPhotos') ?? '{}') as Map).entries)
      e.key as String: e.value as String,
  };

  void _drawPhoto(Bird bird, String song, {bool alarm = false}) {
    final photo = drawPhoto(bird);
    // An alarm may ring offline: its bird's Shiny photo comes along too (#10), so a
    // Shiny card won then still shows it. A booster is played online: fetched at the win.
    if (alarm) {
      for (final s in bird.shiny) {
        if (!localFile(s.photo).existsSync()) {
          _fetching[s.photo] = _fetch(s.photo);
        }
      }
    }
    // Only the draws still pending: this one and the scheduled alarms'.
    final pending = {..._held.values, song};
    unawaited(
      _prefs.setString(
        'drawnPhotos',
        jsonEncode({
          for (final MapEntry(:key, :value) in _drawn.entries)
            if (pending.contains(key)) key: value,
          song: photo ?? '',
        }),
      ),
    );
    if (photo != null && !localFile(photo).existsSync()) {
      _fetching[photo] = _fetch(photo);
    }
  }

  /// Each pile card's quiz (song → the 4 bird ids), picked when the card joins the pile
  /// and its catalog photos fetched then: when it's drawn ~14 cards later, the whole quiz
  /// is on the phone. On mobile data the region's photos aren't all there, and wrong
  /// answers picked when the quiz opened showed blank while they came (2026-11-11).
  Map<String, List<String>> get _choicesDrawn => {
    for (final e in (jsonDecode(
      _prefs.getString('drawnChoices') ?? '{}',
    ) as Map).entries)
      e.key as String: (e.value as List).cast<String>(),
  };

  Future<void> _saveChoices(Map<String, List<String>> m) =>
      _prefs.setString('drawnChoices', jsonEncode(m));

  /// Gives each pile card without one its quiz, forgets the cards gone, fetches photos.
  void _prepareQuizzes() {
    final month = monthFor(DateTime.now());
    final pile = deckPile(month, difficulty, resting(month));
    final keep = {..._held.values, for (final (_, r) in pile) r.file};
    final m = {
      for (final MapEntry(:key, :value) in _choicesDrawn.entries)
        if (keep.contains(key)) key: value,
    };
    for (final (b, r) in pile) {
      m[r.file] ??= [for (final c in choicesFor(b, month, difficulty)) c.id];
    }
    unawaited(_saveChoices(m));
    for (final id in {for (final ids in m.values) ...ids}) {
      if (birdById(id) case final b? when phonePath(b.photo) == null) {
        unawaited(keepPhoto(b.photo));
      }
    }
  }

  /// A drawn card without a quiz yet (the pile was empty, or a card from before this
  /// version) gets one now; its photos come while the quiz opens.
  void _drawChoices(Bird bird, String song, int? month) {
    if (_choicesDrawn.containsKey(song)) return;
    final choices = choicesFor(bird, month, difficulty);
    unawaited(
      _saveChoices({
        ..._choicesDrawn,
        song: [for (final b in choices) b.id],
      }),
    );
    for (final b in choices) {
      if (phonePath(b.photo) == null) unawaited(keepPhoto(b.photo));
    }
  }

  /// The quiz choices picked when [song] was drawn; null if drawn before this version or
  /// no longer valid (a bird gone from the catalog, or not the one ringing).
  List<Bird>? drawnChoices(Bird bird, String? song) {
    final ids = _choicesDrawn[song];
    if (ids == null || !ids.contains(bird.id)) return null;
    final choices = [for (final id in ids) ?birdById(id)];
    return choices.length == ids.length ? choices : null;
  }

  /// Photo downloads under way, so the reveal waits for the same one, never a second.
  final _fetching = <String, Future<bool>>{};

  Future<bool> _fetch(String photo) async {
    final clock = Stopwatch()..start();
    final ok = await download(photo);
    if (devTools) {
      // Timing log (dev builds): the download itself, during the quiz.
      debugPrint(
        'photo fetch: ${clock.elapsedMilliseconds} ms, '
        '${ok ? '${localFile(photo).lengthSync() ~/ 1024} KB' : 'failed'}',
      );
    }
    return ok;
  }

  /// How many of the last songs played can't come back yet: [playedCount], or half the
  /// songs that can ring now when that's fewer (2026-11-11: Easy has ~110 songs in a
  /// region, so a 200-song rest held them all after a week and the pile ran dry).
  int _rest(int? month) {
    final songs = pool(
      month,
      difficulty,
    ).keys.fold(0, (n, b) => n + b.playable(difficulty).length);
    return min(playedCount, max(1, songs ~/ 2));
  }

  /// The photo of each card owned (its variant or Shiny photo, else the catalog one):
  /// downloaded once and kept, so the collection works offline.
  Set<String> get ownedPhotos => {
    for (final c in cards)
      if (birdById(c.birdId) case final b?) b.photoOf(c.photo).photo,
  };

  /// Photos of draws not answered yet: the quiz in progress and the scheduled alarms
  /// (with their bird's Shiny photo). The clean-up keeps them (#2: an alarm's photo,
  /// fetched at scheduling, was deleted by the next sync).
  Set<String> get _pendingPhotos => {
    for (final p in _drawn.values)
      if (p.isNotEmpty) p,
    for (final id in _heldBird.values)
      ...?birdById(id)?.shiny.map((s) => s.photo),
  };

  /// The songs still resting: out of the pile until enough others have rung.
  Set<String> resting(int? month) => played.take(_rest(month)).toSet();

  (Bird, Recording) _fallback(DateTime at) =>
      pickBird(recent, monthFor(at), difficulty, downloaded) ??
      pickBird(recent, monthFor(at), difficulty, onPhone) ??
      species.values
          .where((b) => b.recordings.any(onPhone))
          .map((b) => (b, b.recordings.firstWhere(onPhone)))
          .first;

  Future<void> delete(AlarmData a) async {
    await stopRing(a.id);
    await _write(alarms.where((x) => x.id != a.id).toList());
  }

  /// Every card earned, oldest first (duplicates included). Decoded once and kept: it was
  /// decoded at every read, several times per redraw, and froze the app at 10,000 cards
  /// (5 MB of JSON; 2026-11-11). Changed only through [_saveCards].
  List<CardData> get cards => _cards ??= _decode('cards');

  /// Cards given away in face-to-face trades (see [trade]).
  List<CardData> get given => _given ??= _decode('given');

  List<CardData>? _cards, _given, _achievement;

  List<CardData> _decode(String key) => List.unmodifiable([
    for (final j in jsonDecode(_prefs.getString(key) ?? '[]') as List)
      CardData.fromJson(j as Map<String, dynamic>),
  ]);

  /// Saves the cards (and the given ones) and keeps them decoded.
  Future<void> _saveCards(List<CardData> list, [List<CardData>? gave]) async {
    _cards = List.unmodifiable(list);
    _achievement = null;
    await _prefs.setString('cards', jsonEncode(list));
    if (gave != null) {
      _given = List.unmodifiable(gave);
      await _prefs.setString('given', jsonEncode(gave));
    }
  }

  /// What series and achievements count: the cards owned plus the ones given away, so a
  /// trade never takes progress back (decided 2026-10-31).
  List<CardData> get achievementCards =>
      _achievement ??= List.unmodifiable([...cards, ...given]);

  /// A face-to-face trade: [give] leaves the collection (kept in [given]), [get] joins it.
  /// Both are marked as traded now.
  Future<void> trade(List<CardData> give, List<CardData> get) async {
    final now = DateTime.now();
    final gone = {for (final c in give) c.key};
    await _saveCards(
      [
        for (final c in cards)
          if (!gone.contains(c.key)) c,
        for (final c in get) c.tradedAt(now),
      ],
      [...given, for (final c in give) c.tradedAt(now)],
    );
    final won = {for (final c in get) c.birdId};
    await _prefs.setStringList('heard', [
      for (final id in heard)
        if (!won.contains(id)) id,
    ]);
    notifyListeners();
  }

  /// A challenge's bet (remote_challenge.dart): [out] leaves for the escrow, [back] joins
  /// (a bet returned, cards won), [lost] goes to [given] so series progress stays (marked
  /// lost: not a trade). [victory]: the duel was won, one more for the 1v1 achievement;
  /// [stolen]: the friend's cards won (Card stealer).
  Future<void> stake(
    List<CardData> out,
    List<CardData> back, [
    List<CardData> lost = const [],
    bool victory = false,
    int stolen = 0,
  ]) async {
    final gone = {for (final c in out) c.key};
    if (victory) await _prefs.setInt('duelsWon', duelsWon + 1);
    if (stolen > 0) await _prefs.setInt('duelCards', duelCards + stolen);
    await _saveCards([
      for (final c in cards)
        if (!gone.contains(c.key)) c,
      ...back,
    ], lost.isEmpty ? null : [...given, for (final c in lost) c.asLost]);
    final won = {for (final c in back) c.birdId};
    await _prefs.setStringList('heard', [
      for (final id in heard)
        if (!won.contains(id)) id,
    ]);
    notifyListeners();
  }

  /// Monthly ranking rewards collected, kept in seriesDone ('rank:202610') so the backup
  /// carries them: a reinstall or another phone can't collect one twice.
  bool rankCollected(String month) => _collected.contains('rank:$month');

  /// Collects [month]'s ranking reward: a gift card of [rarity] (null: the region's birds
  /// aren't known yet, try later).
  Future<CardData?> collectRank(String month, String rarity) async {
    final card = await gift(rarity);
    if (card == null) return null;
    await _prefs.setStringList('seriesDone', [..._collected, 'rank:$month']);
    notifyListeners();
    return card;
  }

  /// Crafting (Plus): [used] leave the collection; [forged] joins it, or 2 bonus boosters
  /// when null. Not kept in [given]: that counts trades (the Trader achievement).
  /// False when one of [used] is gone already: a repeated tap on Forge used to forge the
  /// same cards again and again (checked before any await: [cards] changes at once).
  Future<bool> craft(List<CardData> used, CardData? forged) async {
    final gone = {for (final c in used) c.key};
    final owned = {for (final c in cards) c.key};
    if (!gone.every(owned.contains)) return false;
    await _saveCards([
      for (final c in cards)
        if (!gone.contains(c.key)) c,
      ?forged,
    ]);
    if (forged == null) {
      await _prefs.setInt(
        'twitchBonus',
        twitchBonus + 2,
      ); // 2 Commons → 2 boosters
    } else {
      await _prefs.setInt('crafted', crafted + 1);
    }
    notifyListeners();
    return true;
  }

  /// Ids of birds guessed wrong and not yet won as a card.
  Set<String> get heard => {...?_prefs.getStringList('heard')};

  /// The collection as mirrored to the cloud (account.dart), in the form it is saved.
  Map<String, Object?> get backup => {
    'cards': _prefs.getString('cards') ?? '[]',
    'given': _prefs.getString('given') ?? '[]',
    'heard': heard.toList(),
    'seriesDone': _collected.toList(),
    'streak': streak,
    'bestStreak': bestStreak,
    'alarmStreak': alarmStreak,
    'bestAlarmStreak': bestAlarmStreak,
    'twitchBonus': twitchBonus,
    'crafted': crafted,
    'duelsWon': duelsWon,
    'duelCards': duelCards,
    'podium': podium,
    'lured': lured,
    'plusUntil': _prefs.getInt('plusUntil') ?? 0,
    'blocked': blocked.toList(),
  };

  /// Replaces the collection with [b] (a merged [backup]).
  Future<void> restore(Map<String, Object?> b) async {
    await _prefs.setString('cards', b['cards'] as String);
    await _prefs.setString('given', b['given'] as String);
    _cards = _given = _achievement = null; // decoded again at the next read
    for (final k in ['heard', 'seriesDone', 'blocked']) {
      await _prefs.setStringList(k, (b[k] as List? ?? const []).cast<String>());
    }
    for (final k in [
      'streak',
      'bestStreak',
      'alarmStreak',
      'bestAlarmStreak',
      'twitchBonus',
      'crafted',
      'duelsWon',
      'duelCards',
      'podium',
      'lured',
      'plusUntil',
    ]) {
      await _prefs.setInt(
        k,
        b[k] as int? ?? 0,
      ); // older backups: no crafted, podium
    }
    notifyListeners();
  }

  /// Set when the player deleted their account: no new anonymous account, no backup,
  /// until they sign in with Google again.
  bool get cloudOff => _prefs.getBool('cloudOff') ?? false;
  set cloudOff(bool on) =>
      _prefs.setBool('cloudOff', on).then((_) => notifyListeners());

  /// Records a guess (a correct one wins a card, returned), then schedules
  /// the alarm's next ring or turns it off. A null [alarmId] is a Twitch quiz:
  /// the wake-up streak and alarms are left alone.
  Future<CardData?> answered(
    int? alarmId,
    Bird bird,
    Recording? recording, // the one that rang, kept on the card
    bool correct,
    String notificationTitle,
  ) async {
    final clock = Stopwatch()..start();
    // Seeded from the old keys on the first answer of any kind, before 'streak' changes.
    final best = bestAlarmStreak, current = alarmStreak;
    await _prefs.setInt('bestAlarmStreak', best); // before a miss resets it
    if (alarmId != null) {
      await _prefs.setInt('alarmStreak', correct ? current + 1 : 0);
    } else if (!_prefs.containsKey('alarmStreak')) {
      await _prefs.setInt('alarmStreak', current);
    }
    // Alarms and Training both count (decided 2026-11-10).
    await _prefs.setInt(
      'bestStreak',
      bestStreak,
    ); // before a miss resets the streak
    await _prefs.setInt('streak', correct ? streak + 1 : 0);
    await _prefs.setStringList('recent', [
      bird.id,
      ...recent.take(recentCount - 1),
    ]);
    if (recording != null) {
      await _prefs.setStringList('played', [
        recording.file,
        ...played.where((f) => f != recording.file).take(playedCount - 1),
      ]);
      // The song whose rest just ended goes under the pile, as a new card would (its file
      // is old: it would come back on top).
      if (played.elementAtOrNull(_rest(monthFor(DateTime.now())))
          case final back?) {
        try {
          toBottom(back);
        } on Error catch (e) {
          debugPrint('pile: $e'); // no content folder (tests)
        }
      }
    }
    // The bird was drafted when the alarm was set; the card's rarity is drawn now,
    // leaning toward how scarce the bird is this month (all year with "All birds").
    final card = correct
        ? rollCard(
            bird,
            region,
            rarity: drawRarity(
              difficulty,
              birdTier: bird.tierIn(monthFor(DateTime.now())) ?? bird.rarity,
              ownsLegendary: achievementCards.any(
                (c) => c.birdId == bird.id && c.rarity == 'legendary',
              ),
            ),
            recording: recording?.file,
            drawnPhoto: switch (_drawn[recording?.file]) {
              final String p => (path: p.isEmpty ? null : p),
              null => null, // drawn before this version, or a bundled bird
            },
          )
        : null;
    if (card != null) {
      await _saveCards([...cards, card]);
      // Timing log (dev builds): the answer's bookkeeping, up to the card saved.
      if (devTools) {
        debugPrint('perf: answer ${clock.elapsedMicroseconds / 1000} ms');
      }
      // Its own photo: usually already fetched during the quiz; else waited for here (4 s
      // at most; offline the catalog photo shows and the next sync fetches it).
      if (card.photo case final p?) {
        final clock = Stopwatch()..start();
        var how = 'ready';
        if (!localFile(p).existsSync()) {
          final ok = await (_fetching[p] ?? download(p)).timeout(
            const Duration(seconds: 4),
            onTimeout: () => false,
          );
          how = ok ? 'waited' : 'not yet';
        }
        if (devTools) {
          // Timing log (dev builds): what the player waits at the reveal.
          debugPrint('photo reveal: ${clock.elapsedMilliseconds} ms ($how)');
        }
      }
    }
    await _prefs.setStringList(
      'heard',
      (correct ? (heard..remove(bird.id)) : {...heard, bird.id}).toList(),
    );
    final a = alarmId == null ? null : byId(alarmId);
    if (a == null) {
      notifyListeners();
      return card;
    }
    if (a.days.isEmpty) a.enabled = false;
    await save(a, notificationTitle);
    return card;
  }

  Future<void> _write(List<AlarmData> list) async {
    await _prefs.setString('alarms', jsonEncode(list));
    notifyListeners();
  }
}
