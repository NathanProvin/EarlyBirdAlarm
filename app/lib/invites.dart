import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'birds.dart';
import 'challenge.dart';
import 'l10n/app_localizations.dart';
import 'profile.dart';
import 'purchases.dart' show navigatorKey;
import 'remote_challenge.dart';
import 'remote_trade.dart';
import 'store.dart';
import 'trade.dart';
import 'ui/challenge.dart';
import 'ui/profile.dart';
import 'ui/trade.dart';

/// Trade proposals and challenges received (2026-12-05, user: players missed them): a
/// popup while the app is open, a notification while it isn't (Invites.kt wakes a
/// background check; no push without Cloud Functions on the free plan).
typedef Invite = ({String key, String friend, bool duel});

/// The invites among [trades] and [duels]: a challenge received and not agreed to yet,
/// a trade where the friend offered cards and this player none yet. Each has its own
/// key (the document and when it was made), so a new one is announced again.
List<Invite> invitesIn(
  Iterable<RemoteTrade> trades,
  Iterable<Challenge> duels,
) => [
  for (final c in duels)
    if (!c.mine && !c.started && !c.iAgreed && c.created != null)
      (
        key: 'c|${c.id}|${c.created!.millisecondsSinceEpoch}',
        friend: c.friend,
        duel: true,
      ),
  for (final t in trades)
    if (!t.swapping &&
        t.theirs.isNotEmpty &&
        t.mine.isEmpty &&
        t.created != null)
      (
        key: 't|${t.id}|${t.created!.millisecondsSinceEpoch}',
        friend: t.friend,
        duel: false,
      ),
];

/// The friend whose trade or challenge screen is open: their invites don't pop up.
String? openFriend;

final _latest = <String, List<Invite>>{}; // per query
final _subs = <StreamSubscription<Object?>>[];
bool _showing = false;
AppLifecycleListener? _resumed;

/// From the sign-in on: this player's trades and challenges, live; each new invite pops
/// up once (also the ones that came while the app was in the background).
void watchInvites(Store store) {
  final me = FirebaseAuth.instance.currentUser?.uid;
  if (me == null) return;
  for (final s in _subs) {
    unawaited(s.cancel());
  }
  _subs.clear();
  _latest.clear();
  final db = FirebaseFirestore.instance;
  for (final side in ['a', 'b']) {
    _subs
      ..add(
        db.collection('trades').where(side, isEqualTo: me).snapshots().listen((
          q,
        ) {
          _latest['t$side'] = invitesIn([
            for (final s in q.docs) ?readTrade(s, me),
          ], const []);
          unawaited(_announce(store));
        }, onError: (Object e) => debugPrint('invites: $e')),
      )
      ..add(
        db
            .collection('challenges')
            .where(side, isEqualTo: me)
            .snapshots()
            .listen((q) {
              _latest['c$side'] = invitesIn(const [], [
                for (final s in q.docs) ?readChallenge(s, me),
              ]);
              unawaited(_announce(store));
            }, onError: (Object e) => debugPrint('invites: $e')),
      );
  }
  _resumed ??= AppLifecycleListener(
    onResume: () => unawaited(_announce(store)),
  );
}

/// Pops up the first invite not announced yet, then the next.
Future<void> _announce(Store store) async {
  if (_showing ||
      WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
    return;
  }
  final shown = store.invitesShown;
  final next = _latest.values
      .expand((l) => l)
      .where((i) => !shown.contains(i.key) && i.friend != openFriend)
      .firstOrNull;
  if (next == null) return;
  _showing = true;
  try {
    store.invitesShown = {...shown, next.key};
    store.tradeWaiting = true; // the profile icon's dot
    final friend = await profileOf(next.friend);
    final context = navigatorKey.currentContext;
    if (friend == null || context == null || !context.mounted) return;
    final view = await showDialog<bool>(
      context: context,
      builder: (_) => _InviteDialog(friend, duel: next.duel),
    );
    if (view == true) {
      unawaited(
        navigatorKey.currentState?.push(
          MaterialPageRoute<void>(
            builder: (_) =>
                next.duel ? ChallengeScreen(friend) : TradeScreen(friend),
          ),
        ),
      );
    }
  } on Exception catch (e) {
    debugPrint('invites: $e');
  } finally {
    _showing = false;
  }
  unawaited(_announce(store)); // the next one, if any
}

/// "@name challenges you to a duel!": their avatar with the duel's (or trade's) icon,
/// Later or View.
class _InviteDialog extends StatelessWidget {
  const _InviteDialog(this.friend, {required this.duel});
  final PlayerProfile friend;
  final bool duel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final name = '@${friend.name}';
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.4, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.elasticOut,
              builder: (_, t, child) => Transform.scale(scale: t, child: child),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Avatar(friend.avatar, size: 88),
                  Positioned(
                    right: -6,
                    bottom: -6,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: duel ? Colors.deepOrange : scheme.primary,
                        border: Border.all(color: scheme.surface, width: 3),
                      ),
                      child: Icon(
                        duel ? Icons.sports_esports : Icons.swap_horiz,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              duel ? l.inviteChallenge(name) : l.inviteTrade(name),
              textAlign: TextAlign.center,
              style: text.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(l.inviteLater),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: () => Navigator.of(context).pop(true),
                    child: Text(l.inviteView),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const _checks = MethodChannel('early_bird/invites'); // Invites.kt

/// Leaving the app: Android checks for invites every 30 min while it is away (only for
/// players with a friend, signed in), or stops checking.
Future<void> armInviteChecks(Store store) async {
  final on =
      store.hasFriends &&
      !store.cloudOff &&
      FirebaseAuth.instance.currentUser != null;
  try {
    await _checks.invokeMethod<void>(on ? 'arm' : 'cancel');
  } on Exception {
    // No platform side (tests).
  }
}

/// The background check (main.dart's inviteCheck, run by Invites.kt): one notification
/// per invite not notified yet, as {id, title, channel}.
Future<List<Map<String, Object>>> inviteNotes() async {
  final auth = FirebaseAuth.instance;
  final user =
      auth.currentUser ??
      await auth.authStateChanges().first.timeout(const Duration(seconds: 5));
  if (user == null) return const [];
  final invites = invitesIn(await myTrades(), await myChallenges());
  final prefs = await SharedPreferences.getInstance();
  await prefs.reload();
  final done = prefs.getStringList('invitesNotified') ?? const [];
  final fresh = [
    for (final i in invites)
      if (!done.contains(i.key)) i,
  ];
  if (fresh.isEmpty) return const [];
  final keep = [...done, for (final i in fresh) i.key];
  await prefs.setStringList(
    'invitesNotified',
    keep.sublist(keep.length > 50 ? keep.length - 50 : 0),
  );
  final code =
      prefs.getString('language') ??
      PlatformDispatcher.instance.locale.languageCode;
  final l = lookupAppLocalizations(
    Locale(catalogLangs.contains(code) ? code : 'en'),
  );
  return [
    for (final i in fresh)
      if (await profileOf(i.friend) case final p?)
        {
          'id': i.key.hashCode & 0x7fffffff,
          'title': i.duel
              ? l.inviteChallenge('@${p.name}')
              : l.inviteTrade('@${p.name}'),
          'channel': l.inviteChannel,
        },
  ];
}

/// [inviteNotes] as the JSON Invites.kt reads.
Future<String> inviteNotesJson() async => jsonEncode(await inviteNotes());
