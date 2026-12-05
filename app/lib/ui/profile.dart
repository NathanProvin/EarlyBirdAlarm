import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../account.dart' show friendCards;
import '../birds.dart';
import '../cards.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../names.dart';
import '../profile.dart';
import 'card.dart';
import 'challenge.dart';
import 'collection.dart';
import 'share.dart';
import 'theme.dart';
import 'trade.dart';

/// The profile page's pieces (2026-11-13): the avatar cropped from a card, the @name,
/// the hall of fame, friends. Laid out by AccountScreen (account.dart).

/// The public contact address (privacy page): where reports go.
const contactEmail = 'nanodev009@gmail.com';

/// A player's picture: their chosen card's photo, cropped round, in a ring of the card's
/// rarity colour; a quiet person icon before one is chosen.
class Avatar extends StatelessWidget {
  const Avatar(this.avatar, {this.size = 40, super.key});
  final Map<String, dynamic>? avatar;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final a = avatar;
    final bird = a == null ? null : birdById(a['bird'] as String? ?? '');
    final ring = rarityColor[a?['rarity']] ?? scheme.outlineVariant;
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size / 24 + 1),
      decoration: BoxDecoration(shape: BoxShape.circle, color: ring),
      child: ClipOval(
        child: bird == null
            ? ColoredBox(
                color: scheme.secondaryContainer,
                child: Icon(
                  Icons.person,
                  size: size * 0.55,
                  color: scheme.onSecondaryContainer,
                ),
              )
            : LayoutBuilder(
                builder: (context, box) => Transform(
                  // The crop saved as a share of the circle: the same at any size.
                  transform: Matrix4.identity()
                    ..translateByDouble(
                      (a!['dx'] as num? ?? 0) * box.maxWidth,
                      (a['dy'] as num? ?? 0) * box.maxWidth,
                      0,
                      1,
                    )
                    ..scaleByDouble(
                      (a['scale'] as num? ?? 1).toDouble(),
                      (a['scale'] as num? ?? 1).toDouble(),
                      1,
                      1,
                    ),
                  child: PhotoScale(
                    scale: (a['scale'] as num? ?? 1).toDouble(),
                    child: BirdPhoto(bird, photo: a['photo'] as String?),
                  ),
                ),
              ),
      ),
    );
  }
}

/// Picks one card of the collection (the best copy of each species, rarest first).
Future<CardData?> pickCard(BuildContext context) =>
    Navigator.of(context)
        .push<CardData>(MaterialPageRoute(builder: (_) => const _CardPicker()));

class _CardPicker extends StatelessWidget {
  const _CardPicker();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final best = bestCards(store.cards).values.toList()
      ..sort(
        (a, b) => cardTiers
            .indexOf(cardRarity(b))
            .compareTo(cardTiers.indexOf(cardRarity(a))),
      );
    return Scaffold(
      appBar: AppBar(title: Text(l.chooseCard)),
      body: GridView.count(
        crossAxisCount: 3,
        childAspectRatio: 0.72,
        padding: EdgeInsets.fromLTRB(
          12,
          12,
          12,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: [
          for (final c in best)
            if (birdById(c.birdId) case final bird?)
              CardTile(
                bird: bird,
                card: c,
                heard: false,
                compact: true,
                onTap: () => Navigator.of(context).pop(c),
              ),
        ],
      ),
    );
  }
}

/// Frames [card]'s photo in a circle (pinch to zoom, drag to move); the crop as the
/// avatar map, or null when cancelled.
Future<Map<String, dynamic>?> cropAvatar(BuildContext context, CardData card) =>
    Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(builder: (_) => _Crop(card)),
    );

class _Crop extends StatefulWidget {
  const _Crop(this.card);
  final CardData card;

  @override
  State<_Crop> createState() => _CropState();
}

class _CropState extends State<_Crop> {
  final _zoom = TransformationController();
  double _side = 1; // the crop square's side, measured

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final bird = birdById(widget.card.birdId)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.frameAvatar)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: LayoutBuilder(
                      builder: (context, box) => Stack(
                        key: ValueKey(_side = box.maxWidth),
                        fit: StackFit.expand,
                        children: [
                          ClipRect(
                            child: InteractiveViewer(
                              transformationController: _zoom,
                              minScale: 1,
                              maxScale: 6,
                              child: BirdPhoto(bird, photo: widget.card.photo),
                            ),
                          ),
                          // The circle that becomes the avatar; outside it, dimmed.
                          IgnorePointer(
                            child: CustomPaint(
                              painter: _Hole(
                                Theme.of(context).colorScheme.surface,
                                rarityColor[cardRarity(widget.card)]!,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  final m = _zoom.value;
                  final side = _side;
                  Navigator.of(context).pop({
                    'bird': bird.id,
                    'photo': widget.card.photo,
                    'rarity': cardRarity(widget.card),
                    'scale': m.getMaxScaleOnAxis(),
                    'dx': m.getTranslation().x / side,
                    'dy': m.getTranslation().y / side,
                  });
                },
                child: Text(l.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Hole extends CustomPainter {
  const _Hole(this.veil, this.ring);
  final Color veil, ring;

  @override
  void paint(Canvas canvas, Size size) {
    final circle = Path()..addOval(Offset.zero & size);
    canvas
      ..drawPath(
        Path.combine(
          PathOperation.difference,
          Path()..addRect(Offset.zero & size),
          circle,
        ),
        Paint()..color = veil.withValues(alpha: 0.75),
      )
      ..drawPath(
        circle,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = ring,
      );
  }

  @override
  bool shouldRepaint(_Hole old) => old.veil != veil || old.ring != ring;
}

/// The identity block: the avatar (✎ to change it), the @name (✎ to rename), and under
/// them, small, the email or a sign-in link.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({required this.email, required this.onSignIn, super.key});
  final String? email; // null: anonymous
  final VoidCallback onSignIn;

  Future<void> _changeAvatar(BuildContext context) async {
    final card = await pickCard(context);
    if (card == null || !context.mounted) return;
    final crop = await cropAvatar(context, card);
    if (crop == null) return;
    store.avatar = crop;
    unawaited(saveProfile(store).catchError((Object _) {}));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // A friend's profile's layout (2026-11-24): the avatar centred, the @name, then
    // the email (or sign in) under it.
    const size = 128.0;
    return Column(
      children: [
        Semantics(
          button: true,
          label: l.changeAvatar,
          child: GestureDetector(
            onTap: () => _changeAvatar(context),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Avatar(store.avatar, size: size),
                Positioned(
                  right: size * 0.04,
                  bottom: size * 0.04,
                  child: _GlassIcon(Icons.edit, color: scheme.primary),
                ),
              ],
            ),
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: () => showDialog<void>(
            context: context,
            builder: (_) => const _Rename(),
          ),
          child: SizedBox(
            height: 48, // a full touch target
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Shrinks to fit: a 20-character name is shown whole.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '@${store.username ?? '…'}',
                      style: text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.edit, size: 14, color: scheme.primary),
              ],
            ),
          ),
        ),
        if (email == null)
          TextButton(onPressed: onSignIn, child: Text(l.signInToKeep))
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_done_outlined, size: 14, color: scheme.primary),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  email!,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(
                    color: scheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// A small round frosted button (the avatar's ✎).
class _GlassIcon extends StatelessWidget {
  const _GlassIcon(this.icon, {required this.color});
  final IconData icon;
  final Color color;

  @override
  // A plain dark circle: a live background blur was redrawn at each scrolled frame.
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.black.withValues(alpha: 0.6),
      border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
    ),
    child: Icon(icon, size: 15, color: color),
  );
}

/// Change the @name: rules shown as they're typed; once a week (the first change free).
class _Rename extends StatefulWidget {
  const _Rename();

  @override
  State<_Rename> createState() => _RenameState();
}

class _RenameState extends State<_Rename> {
  late final _field = TextEditingController(text: store.username ?? '');
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  String _problem(AppLocalizations l, NameProblem p) => switch (p) {
    NameProblem.length => l.nameLength,
    NameProblem.characters => l.nameCharacters,
    NameProblem.banned => l.nameBanned,
  };

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      await rename(store, _field.text.trim());
      navigator.pop();
    } on RenameException catch (e) {
      setState(
        () => _error = switch (e.error) {
          RenameError.invalid => _problem(l, e.problem!),
          RenameError.taken => l.nameTaken,
          RenameError.tooSoon => l.renameTooSoon(
            MaterialLocalizations.of(context)
                .formatMediumDate(nextRename(store)!),
          ),
          RenameError.offline => l.accountError,
        },
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final next = nextRename(store);
    return AlertDialog(
      title: Text(l.renameTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _field,
            autofocus: next == null,
            enabled: next == null,
            autocorrect: false,
            maxLength: 20,
            decoration: InputDecoration(
              prefixText: '@',
              errorText: _error,
              helperText: next == null
                  ? l.nameRules
                  : l.renameTooSoon(
                      MaterialLocalizations.of(context).formatMediumDate(next),
                    ),
              helperMaxLines: 2,
              errorMaxLines: 2,
            ),
            onChanged: (v) => setState(
              () => _error = switch (nameProblem(v.trim())) {
                final p? when v.isNotEmpty => _problem(l, p),
                _ => null,
              },
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: _busy || next != null ? null : _save,
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// The hall of fame: 3 cards the player chose to show; tap a slot to choose its card.
class HallOfFame extends StatelessWidget {
  const HallOfFame({super.key});

  Future<void> _choose(BuildContext context, int slot) async {
    final card = await pickCard(context);
    if (card == null) return;
    store.hall = [
      for (var i = 0; i < 3; i++)
        i == slot
            ? card.key
            : (store.hall.elementAtOrNull(i) == card.key
                  ? ''
                  : store.hall.elementAtOrNull(i) ?? ''),
    ];
    unawaited(saveProfile(store).catchError((Object _) {}));
  }

  @override
  // Listens itself: placed as a const widget, a parent's rebuild skips it.
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) =>
        HallRow(cards: hallCards(store), onTap: (i) => _choose(context, i)),
  );
}

/// Three cards held like a fan (the player's own, or a friend's to look at): the outer
/// two tilted, the middle one raised on top. Drawn still: the Shiny and star animations
/// repainted every frame and made the page stutter while scrolling (2026-11-13).
class HallRow extends StatelessWidget {
  const HallRow({required this.cards, this.onTap, super.key});
  final List<CardData?> cards;
  final void Function(int slot)? onTap;

  Widget _slot(BuildContext context, int i) {
    final scheme = Theme.of(context).colorScheme;
    final c = cards.elementAtOrNull(i);
    final bird = c == null ? null : birdById(c.birdId);
    if (c != null && bird != null) {
      return CardTile(
        bird: bird,
        card: c,
        heard: false,
        onTap: onTap == null ? null : () => onTap!(i),
      );
    }
    final tap = onTap;
    if (tap == null) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: AppLocalizations.of(context).chooseCard,
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: () => tap(i),
          borderRadius: BorderRadius.circular(radius),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: scheme.onSurface.withValues(alpha: 0.25),
                width: 2,
              ),
            ),
            child: Icon(
              Icons.add,
              size: 32,
              color: scheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, cw = w * 0.44, ch = cw / 0.72;
      Widget card(int i, double x, double y, double angle) => Positioned(
        left: x,
        top: y,
        width: cw,
        height: ch,
        child: Transform.rotate(
          angle: angle,
          alignment: Alignment.bottomCenter,
          child: _slot(context, i),
        ),
      );
      return RepaintBoundary(
        child: TickerMode(
          enabled: false,
          child: SizedBox(
            height: ch * 1.06,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                card(0, w * 0.02, ch * 0.06, -0.17),
                card(2, w - cw - w * 0.02, ch * 0.06, 0.17),
                card(1, (w - cw) / 2, 0, 0), // on top
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Points per card by rarity (reworked 2026-11-23: gentler steps than ×5). Rarity still
/// beats numbers: 100 Rare / Epic / Legendary cards at Hard odds (~3,000) outscore 1,000
/// Common / Uncommon ones (~1,900).
const rarityPoints = {
  'common': 1,
  'uncommon': 5,
  'rare': 20,
  'epic': 60,
  'legendary': 150,
  'shiny': 300,
};

/// The collection's score: each card's rarity points, up to +25 % for its quality and
/// up to +25 % for the share of its species' photos (arts) collected. Derived from the
/// cards each time it shows: always current, nothing saved, a friend's computed alike.
int collectionPoints(List<CardData> cards) {
  final arts = <String, Set<int>>{};
  for (final c in cards) {
    if (birdById(c.birdId)?.artOf(c.photo) case (final x, _)) {
      (arts[c.birdId] ??= {}).add(x);
    }
  }
  var sum = 0.0;
  for (final c in cards) {
    final n = birdById(c.birdId)?.artOf(null)?.$2;
    final share = n == null ? 0 : (arts[c.birdId]?.length ?? 0) / n;
    sum +=
        rarityPoints[cardRarity(c)]! *
        (1 + 0.25 * c.quality / 100) *
        (1 + 0.25 * share);
  }
  return sum.round();
}

/// The collection in three counts side by side: cards, species, regions.
class StatPills extends StatelessWidget {
  const StatPills({required this.cards, super.key});
  final List<CardData> cards;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final stats = [
      (cards.length, l.statCards),
      ({for (final c in cards) c.birdId}.length, l.statSpecies),
      ({for (final c in cards) ?c.region}.length, l.statRegions),
    ];
    final number = text.titleLarge?.copyWith(
      color: scheme.primary,
      fontWeight: FontWeight.bold,
    );
    final pills = [
      for (final (n, label) in stats)
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(radius),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text('$n', style: number),
                  Text(label, style: text.labelMedium),
                ],
              ),
            ),
          ),
        ),
    ];
    return Row(spacing: 6, children: pills);
  }
}

/// The score: a big trophy beating a few times, the number beside it, "Points" under
/// the number, right-aligned with it; the group centred. [onTap]: the ranking. [rank]:
/// the player's own "#1 >" at the right end.
class PointsButton extends StatefulWidget {
  const PointsButton({required this.cards, this.onTap, this.rank, super.key});
  final List<CardData> cards;
  final VoidCallback? onTap;
  final Widget? rank;

  @override
  State<PointsButton> createState() => _PointsButtonState();
}

class _PointsButtonState extends State<PointsButton>
    with SingleTickerProviderStateMixin {
  late final _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2500),
  );
  bool _started = false;

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // 6 beats (15 s) each time the page opens, then still.
    if (!_started && !MediaQuery.disableAnimationsOf(context)) {
      _started = true;
      _beat.repeat(count: 6);
    }
    return Material(
      color: scheme.secondaryContainer,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 12,
                  children: [
                    RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _beat,
                        builder: (context, child) {
                          final b = sin(
                            (_beat.value / 0.35).clamp(0.0, 1.0) * pi,
                          );
                          return Transform.scale(
                            scale: 1 + 0.18 * b,
                            child: Icon(
                              Icons.emoji_events,
                              size: 44,
                              color: scheme.primary,
                              shadows: [
                                if (b > 0)
                                  Shadow(
                                    color: scheme.primary.withValues(
                                      alpha: 0.7 * b,
                                    ),
                                    blurRadius: 12,
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              NumberFormat.decimalPattern(l.localeName)
                                  .format(collectionPoints(widget.cards)),
                              style: text.headlineMedium?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.bold,
                                height: 1.1,
                              ),
                            ),
                            Text(l.statPoints, style: text.labelMedium),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ?widget.rank,
            ],
          ),
        ),
      ),
    );
  }
}

/// A collection's score, then its three counts. [onTap], [rank]: see [PointsButton].
class ProfileStats extends StatelessWidget {
  const ProfileStats({required this.cards, this.onTap, this.rank, super.key});
  final List<CardData> cards;
  final VoidCallback? onTap;
  final Widget? rank;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      PointsButton(cards: cards, onTap: onTap, rank: rank),
      StatPills(cards: cards),
    ],
  );
}

/// Friends: Add friend, the requests received (Accept / Decline), then the friends.
class Friends extends StatefulWidget {
  const Friends({super.key});

  @override
  State<Friends> createState() => _FriendsState();
}

class _FriendsState extends State<Friends> {
  late Future<({List<PlayerProfile> requests, List<PlayerProfile> friends})>
  _social = social(store);

  void _reload() => setState(() => _social = social(store));

  Future<void> _run(Future<void> Function() job) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await job();
    } catch (e) {
      // Any failure, not only Exceptions: a silent one left a request pending.
      debugPrint('friends: $e');
      messenger.showSnackBar(SnackBar(content: Text(l.accountError)));
    }
    if (mounted) _reload();
  }

  Future<void> _add() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        final field = TextEditingController();
        return AlertDialog(
          title: Text(l.addFriend),
          content: TextField(
            controller: field,
            autofocus: true,
            autocorrect: false,
            decoration: InputDecoration(
              prefixText: '@',
              hintText: l.friendNameHint,
            ),
            onSubmitted: (v) => Navigator.pop(context, v),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, field.text),
              child: Text(l.sendRequest),
            ),
          ],
        );
      },
    );
    if (name == null || name.trim().isEmpty) return;
    try {
      await sendRequest(name);
      messenger.showSnackBar(SnackBar(content: Text(l.requestSent)));
    } on FriendException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (e.error) {
            FriendError.notFound => l.friendNotFound,
            FriendError.self => l.friendSelf,
            FriendError.already => l.friendAlready,
            FriendError.offline => l.accountError,
          }),
        ),
      );
    }
  }

  /// The invite message with the Play link carrying this player's account id.
  void _invite() {
    final l = AppLocalizations.of(context);
    SharePlus.instance.share(
      ShareParams(text: l.inviteText(playLink('invite'))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return FutureBuilder(
      future: _social,
      builder: (context, snap) {
        final data = snap.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                for (final (icon, label, onTap) in [
                  (Icons.person_add_alt_1, l.addFriend, _add),
                  (Icons.share_outlined, l.inviteFriends, _invite),
                ]) ...[
                  if (icon == Icons.share_outlined) const SizedBox(width: 8),
                  Expanded(
                    child: FriendButton(
                      icon: icon,
                      label: label,
                      color: scheme.primary,
                      onPressed: onTap,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            if (data == null)
              Padding(
                padding: const EdgeInsets.all(16),
                child: snap.hasError
                    ? Text(l.accountError, textAlign: TextAlign.center)
                    : const Center(child: CircularProgressIndicator()),
              )
            else
              // The friends in a light frame: easy to spot on the page.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: scheme.primary, width: 1.5),
                  color: scheme.surfaceContainerLow,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final p in data.requests)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Avatar(p.avatar),
                        title: Text('@${p.name}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: l.decline,
                              icon: const Icon(Icons.close),
                              onPressed: () => _run(() => decline(p.uid)),
                            ),
                            IconButton.filled(
                              tooltip: l.accept,
                              icon: const Icon(Icons.check),
                              onPressed: () => _run(() => accept(p.uid)),
                            ),
                          ],
                        ),
                      ),
                    for (final p in data.friends.take(3))
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Avatar(p.avatar),
                        title: Text('@${p.name}'),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: scheme.primary,
                        ),
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => FriendScreen(p),
                            ),
                          );
                          if (mounted) _reload();
                        },
                      ),
                    if (data.friends.length > 3)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const SizedBox(
                          width: 40,
                          child: Icon(Icons.group_outlined),
                        ),
                        title: Text(l.seeAllFriends(data.friends.length)),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: scheme.primary,
                        ),
                        onTap: () async {
                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => _AllFriends(data.friends),
                            ),
                          );
                          if (mounted) _reload();
                        },
                      ),
                    if (data.requests.isEmpty && data.friends.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          l.noFriendsYet,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: scheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            // Trade and Challenge straight from the profile (2026-12-05, user): a friend
            // to pick first.
            const SizedBox(height: 12),
            Row(
              children: [
                for (final (duel, icon, label) in [
                  (false, Icons.swap_horiz, l.trade),
                  (true, Icons.sports_esports, l.challenge),
                ]) ...[
                  if (duel) const SizedBox(width: 8),
                  Expanded(
                    child: FriendButton(
                      icon: icon,
                      label: label,
                      color: scheme.primary,
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FriendPickerScreen(duel: duel),
                          ),
                        );
                        if (mounted) _reload();
                      },
                    ),
                  ),
                ],
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The profile's friend buttons (2026-12-05, user): flat, in the theme's accent, side
/// by side (the theme's buttons are full width).
class FriendButton extends StatelessWidget {
  const FriendButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
    super.key,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor:
          ThemeData.estimateBrightnessForColor(color) == Brightness.dark
          ? Colors.white
          : Colors.black87,
      minimumSize: const Size(0, 56),
      padding: const EdgeInsets.symmetric(horizontal: 12),
    ),
    icon: Icon(icon),
    label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
    onPressed: onPressed,
  );
}

/// Every friend, from "See all".
class _AllFriends extends StatelessWidget {
  const _AllFriends(this.friends);
  final List<PlayerProfile> friends;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.friends)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          for (final p in friends)
            ListTile(
              leading: Avatar(p.avatar),
              title: Text('@${p.name}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => FriendScreen(p))),
            ),
        ],
      ),
    );
  }
}

/// A friend's Cards / Species / Regions, from their backup (nothing until it loads, or
/// if it can't be read).
class _FriendStats extends StatefulWidget {
  const _FriendStats(this.uid);
  final String uid;

  @override
  State<_FriendStats> createState() => _FriendStatsState();
}

class _FriendStatsState extends State<_FriendStats> {
  late final _cards = friendCards(widget.uid);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _cards,
    builder: (_, s) => s.hasData
        ? Padding(
            padding: const EdgeInsets.only(top: 20),
            child: ProfileStats(cards: s.data!),
          )
        : const SizedBox.shrink(),
  );
}

/// A friend's profile: their avatar, @name and hall of fame; Challenge and Trade to come;
/// Remove, Block and Report in the menu.
class FriendScreen extends StatelessWidget {
  const FriendScreen(this.friend, {super.key});
  final PlayerProfile friend;

  Future<void> _act(BuildContext context, String action) async {
    final navigator = Navigator.of(context);
    switch (action) {
      case 'remove':
        await removeFriend(friend.uid);
      case 'block':
        await block(store, friend.uid);
      case 'report':
        await launchUrl(
          Uri(
            scheme: 'mailto',
            path: contactEmail,
            query:
                'subject=${Uri.encodeComponent('Report @${friend.name}')}'
                '&body=${Uri.encodeComponent('Player id: ${friend.uid}\n')}',
          ),
        );
        return;
    }
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<String>(
            onSelected: (a) => _act(context, a),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'remove', child: Text(l.removeFriend)),
              PopupMenuItem(value: 'block', child: Text(l.blockPlayer)),
              PopupMenuItem(value: 'report', child: Text(l.reportPlayer)),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          24,
          0,
          24,
          24 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Center(child: Avatar(friend.avatar, size: 128)),
          const SizedBox(height: 12),
          Text(
            '@${friend.name}',
            textAlign: TextAlign.center,
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          // Their hall of fame as a fan, untitled like the player's own; none: nothing.
          if (friend.hall.isNotEmpty) ...[
            const SizedBox(height: 24),
            HallRow(cards: friend.hall),
          ],
          _FriendStats(friend.uid),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: FriendButton(
                  icon: Icons.swap_horiz,
                  label: l.trade,
                  color: Theme.of(context).colorScheme.primary,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TradeScreen(friend),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FriendButton(
                  icon: Icons.sports_esports,
                  label: l.challenge,
                  color: Theme.of(context).colorScheme.primary,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ChallengeScreen(friend),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
