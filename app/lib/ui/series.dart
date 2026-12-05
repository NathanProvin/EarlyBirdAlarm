import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:intl/intl.dart';

import '../birds.dart';
import '../cards.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../series.dart';
import 'card.dart';
import 'collection.dart';
import 'theme.dart';

String seriesName(AppLocalizations l, SeriesState s) =>
    s.series?.nameIn(l.localeName) ??
    '${switch (s.id) {
      collector => l.collector,
      localExpert => l.localExpert,
      twitcher => l.twitcher,
      duplicates => l.duplicates,
      fullSet => l.fullSet,
      perfectSpecimen => l.perfectSpecimen,
      rareFinds => l.rareFinds,
      epicFinds => l.epicFinds,
      legendaryHunter => l.legendaryHunter,
      sharpEar => l.sharpEar,
      wakeUpStreak => l.wakeUpStreak,
      ornithologist => l.ornithologist,
      gallery => l.gallery,
      crafter => l.crafter,
      explorer => l.explorer,
      score => l.score,
      podium => l.podium,
      dailyBirder => l.dailyBirder,
      fidelity => l.fidelity,
      globetrotter => l.globetrotter,
      fullHouse => l.fullHouse,
      trader => l.trader,
      duelist => l.duelist,
      birdCaller => l.birdCaller,
      _ => l.influencer,
    }} ${const ['I', 'II', 'III', 'IV', 'V'][min(s.tier, 4)]}';

/// What an achievement's current tier asks for (shown on a tap); null for a bird series.
String? seriesGoal(AppLocalizations l, SeriesState s) {
  if (s.series != null) return null;
  final n = s.total;
  return switch (s.id) {
    collector => l.goalCollector(n),
    localExpert => l.goalLocalExpert(n),
    twitcher => l.goalTwitcher(n),
    duplicates => l.goalDuplicates(n),
    fullSet => l.goalFullSet(n),
    perfectSpecimen => l.goalPerfectSpecimen(n),
    rareFinds => l.goalRareFinds(n),
    epicFinds => l.goalEpicFinds(n),
    legendaryHunter => l.goalLegendaryHunter(n),
    sharpEar => l.goalSharpEar(n),
    wakeUpStreak => l.goalWakeUpStreak(n),
    ornithologist => l.goalOrnithologist(n),
    gallery => l.goalGallery(n),
    crafter => l.goalCrafter(n),
    explorer => l.goalExplorer(n),
    score => l.goalScore(n),
    podium => l.goalPodium(
      NumberFormat.decimalPattern(l.localeName)
          .format(podiumTops[min(s.tier, 4)]),
    ),
    dailyBirder => l.goalDailyBirder(n),
    fidelity => l.goalFidelity(n),
    globetrotter => l.goalGlobetrotter(n),
    fullHouse => l.goalFullHouse(n),
    trader => l.goalTrader(n),
    duelist => l.goalDuelist(n),
    birdCaller => l.goalBirdCaller(n),
    _ => l.goalInfluencer(n),
  };
}

/// Achievements and series as badges, 2 columns × 3 rows per page; swipe for more.
/// A half-width pill on top switches between the two (swipe it or tap it, 2026-11-12).
class SeriesScreen extends StatefulWidget {
  const SeriesScreen({super.key});

  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen> {
  int _page = 0;
  bool _series = false; // Achievements first

  void _show(bool series) {
    if (series == _series) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _series = series;
      _page = 0;
    });
  }

  /// Collects a completed series or achievement: its guaranteed card flips in.
  Future<void> _collect(SeriesState s) async {
    unawaited(HapticFeedback.mediumImpact());
    final card = await store.claim(s);
    if (card == null || !mounted) return;
    final l = AppLocalizations.of(context);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RewardScreen(
          title: s.series == null ? l.achievementUnlocked : l.seriesComplete,
          card: card,
        ),
      ),
    );
    // The first achievement card: a happy moment for Google's review sheet (2026-12-04,
    // user). Asked once, shared with the 15-cards ask in ring.dart; never gated.
    if (s.series == null && !store.reviewAsked) {
      store.reviewAsked = true;
      unawaited(InAppReview.instance.requestReview());
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final states = store.seriesNow;
    // The badges in group order, packed 6 per page with no gaps (2026-11-24, user: no
    // half-empty pages); achievements end with "to be added" badges (null) up to a full page.
    final shown = <SeriesState?>[
      for (final g in seriesGroups)
        if (g.startsWith('achievements') != _series)
          ...states.where((s) => s.group == g),
    ];
    if (!_series) shown.addAll(List.filled(6 - shown.length % 6, null));
    final pages = [
      for (var i = 0; i < shown.length; i += 6) shown.skip(i).take(6).toList(),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l.series)),
      // Back within the thumb's reach, bottom right.
      // Lifted clear of the navigation bar, which the Scaffold doesn't do for it.
      floatingActionButton: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: FloatingActionButton.small(
          elevation: 0,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.of(context).pop(),
          child: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            ModeSwitch(
              series: _series,
              onChanged: _show,
              left: l.achievements,
              right: l.series,
            ),
            Expanded(
              child: PageView(
                key: ValueKey(_series), // back to the first page on a switch
                onPageChanged: (p) => setState(() => _page = p),
                children: [
                  for (final page in pages)
                    LayoutBuilder(
                      // Three rows always fit, even above a 3-button navigation bar.
                      builder: (context, box) => GridView.count(
                        crossAxisCount: 2,
                        childAspectRatio: max(
                          0.85,
                          (box.maxWidth - 32) / 2 / ((box.maxHeight - 32) / 3),
                        ),
                        padding: const EdgeInsets.all(16),
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          for (final s in page)
                            if (s == null)
                              _Badge.soon(name: l.comingSoon)
                            else
                              _Badge(
                                s,
                                name: seriesName(l, s),
                                claimable: store.claimable(s),
                                onTap: store.claimable(s)
                                    ? () => _collect(s)
                                    : s.birds.isEmpty
                                    ? null
                                    : () => Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => _SeriesCards(s),
                                        ),
                                      ),
                              ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            // Page dots.
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  for (var i = 0; i < pages.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _page
                            ? scheme.primary
                            : scheme.onSurface.withValues(alpha: 0.25),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Achievements | Series switch (2026-11-12, user): both names on a track, the
/// chosen one on a thumb that slides across, so it reads as a switch, not a title. Tap a
/// name, or drag across: the thumb follows the finger.
class ModeSwitch extends StatelessWidget {
  const ModeSwitch({
    super.key,
    required this.series,
    required this.onChanged,
    required this.left,
    required this.right,
    this.width = 0.7,
  });
  final double width; // a share of the screen's width
  final bool series;
  final ValueChanged<bool> onChanged;
  final String left, right;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const slide = Duration(milliseconds: 250);
    // The thumb's colour changes too: the accent for Achievements, ink for Series.
    final thumb = series ? scheme.onSurface : scheme.primary;
    final onThumb = series ? scheme.surface : scheme.onPrimary;
    return FractionallySizedBox(
      widthFactor: width,
      child: LayoutBuilder(
        builder: (context, box) => GestureDetector(
          onHorizontalDragUpdate: (d) =>
              onChanged(d.localPosition.dx > box.maxWidth / 2),
          child: Container(
            height: 56, // each half a 48 dp target
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedAlign(
                  duration: slide,
                  curve: Curves.easeOutCubic,
                  alignment: series
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: 0.5,
                    child: AnimatedContainer(
                      duration: slide,
                      decoration: BoxDecoration(
                        color: thumb,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final (side, label) in [(false, left), (true, right)])
                      Expanded(
                        child: Semantics(
                          button: true,
                          selected: series == side,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => onChanged(side),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: AnimatedDefaultTextStyle(
                                    duration: slide,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium!
                                        .copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: series == side
                                              ? onThumb
                                              : scheme.onSecondaryContainer
                                                    .withValues(alpha: 0.7),
                                        ),
                                    child: Text(
                                      label,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A round badge: the series' bird (greyed until one is won) or the achievement's
/// icon, an accent arc for the progress, a foil ring once complete.
class _Badge extends StatelessWidget {
  const _Badge(
    SeriesState this.s, {
    required this.name,
    this.claimable = false,
    this.onTap,
  });

  /// An empty badge on the page kept for later achievements.
  const _Badge.soon({required this.name})
    : s = null,
      claimable = false,
      onTap = null;
  final SeriesState? s;
  final String name;
  final bool claimable; // complete, not collected yet: glows until tapped
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final s = this.s;
    if (s == null) {
      return Opacity(
        opacity: 0.4,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: FittedBox(
                child: SizedBox.square(
                  dimension: 112,
                  child: CustomPaint(
                    painter: _Ring(
                      0,
                      track: scheme.onSurface.withValues(alpha: 0.15),
                      accent: scheme.primary,
                    ),
                    child: Icon(
                      Icons.lock_outline,
                      size: 40,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(name, style: text.titleSmall, textAlign: TextAlign.center),
          ],
        ),
      );
    }
    final face = s.face;
    final icon = switch (s.id) {
      collector => Icons.collections_bookmark,
      localExpert => Icons.place,
      twitcher => Icons.travel_explore,
      duplicates => Icons.content_copy,
      fullSet => Icons.style,
      perfectSpecimen => Icons.workspace_premium,
      rareFinds => Icons.diamond,
      epicFinds => Icons.auto_awesome_outlined,
      legendaryHunter => Icons.auto_awesome,
      sharpEar => Icons.hearing,
      wakeUpStreak => Icons.local_fire_department,
      ornithologist => Icons.account_tree_outlined,
      gallery => Icons.photo_library_outlined,
      crafter => Icons.hardware,
      explorer => Icons.explore,
      score => Icons.stars,
      podium => Icons.leaderboard,
      dailyBirder => Icons.calendar_today,
      fidelity => Icons.event_repeat,
      globetrotter => Icons.public,
      fullHouse => Icons.emoji_events,
      trader => Icons.swap_horiz,
      duelist => Icons.sports_esports,
      influencer => Icons.group_add,
      birdCaller => Icons.campaign, // the Lure button's
      _ => Icons.flutter_dash, // a series whose birds have no photo
    };
    final inner = face != null
        ? (s.owned > 0
              ? BirdPhoto(face)
              : ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.grey,
                    BlendMode.saturation,
                  ),
                  child: Opacity(opacity: 0.5, child: BirdPhoto(face)),
                ))
        : ColoredBox(
            color: scheme.secondaryContainer,
            child: Icon(
              icon,
              size: 44,
              color: s.owned > 0
                  ? scheme.primary
                  : scheme.onSurface.withValues(alpha: 0.4),
            ),
          );
    final l = AppLocalizations.of(context);
    final goal = seriesGoal(l, s);
    final reward = rarityName(l, s.reward);
    final ring = SizedBox.square(
      dimension: 112,
      child: CustomPaint(
        painter: _Ring(
          s.owned / s.total,
          track: scheme.onSurface.withValues(alpha: 0.15),
          // An achievement's ring takes its tier's rarity colour.
          accent: s.series == null ? rarityColor[s.reward]! : scheme.primary,
        ),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: ClipOval(child: inner),
        ),
      ),
    );
    final badge = Semantics(
      button: onTap != null,
      label: [
        '$name, ${s.owned}/${s.total}',
        ?goal,
        l.rewardRarity(reward),
        if (claimable) l.tapToCollect,
      ].join('. '),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // The ring shrinks when large text needs the room (two-line names).
            Flexible(
              child: FittedBox(
                child: claimable
                    ? _Glow(
                        accent: scheme.primary,
                        sparkle: rarityColor[s.reward]!,
                        child: ring,
                      )
                    : ring,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: text.titleSmall,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            // In the colour of the prize: the rarity of the card collected on completion.
            Text(
              '${s.owned}/${s.total}',
              style: text.labelMedium?.copyWith(
                color: rarityColor[s.reward],
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
    // A tap shows an achievement's goal (unless it collects the reward).
    return goal == null
        ? badge
        : Tooltip(
            message: goal,
            triggerMode: onTap == null
                ? TooltipTriggerMode.tap
                : TooltipTriggerMode.longPress,
            showDuration: const Duration(seconds: 4),
            child: badge,
          );
  }
}

/// A completed badge waiting to be collected: a soft pulsing glow in the theme's accent
/// and three sparkles of the reward's rarity orbiting the ring.
class _Glow extends StatefulWidget {
  const _Glow({
    required this.accent,
    required this.sparkle,
    required this.child,
  });
  final Color accent, sparkle;
  final Widget child;

  @override
  State<_Glow> createState() => _GlowState();
}

class _GlowState extends State<_Glow> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Orbit(_c, accent: widget.accent, sparkle: widget.sparkle),
    child: widget.child,
  );
}

class _Orbit extends CustomPainter {
  _Orbit(this.t, {required this.accent, required this.sparkle})
    : super(repaint: t);
  final Animation<double> t;
  final Color accent, sparkle;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final pulse = 0.5 + 0.5 * sin(4 * pi * t.value);
    canvas.drawCircle(
      c,
      r + 4,
      Paint()
        ..color = accent.withValues(alpha: 0.18 + 0.22 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    for (var i = 0; i < 3; i++) {
      final a = 2 * pi * (t.value + i / 3) - pi / 2;
      final p = c + Offset(cos(a), sin(a)) * (r + 2);
      canvas.drawCircle(
        p,
        6,
        Paint()
          ..color = sparkle.withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(p, 3, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(_Orbit old) =>
      old.accent != accent || old.sparkle != sparkle;
}

/// The card collected for a series or an achievement, flipping in like a won card.
/// A card won outside a quiz (a series, an achievement, a code, the welcome card) flips in.
class RewardScreen extends StatefulWidget {
  RewardScreen({super.key, required this.title, required CardData card})
    : cards = [card];

  /// Several cards won at once (a duel, 2026-12-05): each flips in after the last is
  /// closed, "2 / 5" beside the title, Skip to leave the rest (already collected).
  const RewardScreen.all({super.key, required this.title, required this.cards});
  final String title;
  final List<CardData> cards;

  @override
  State<RewardScreen> createState() => _RewardScreenState();
}

class _RewardScreenState extends State<RewardScreen> {
  // A card of a bird this phone's catalog doesn't know yet can't be shown (it is kept).
  late final _cards = [
    for (final c in widget.cards)
      if (birdById(c.birdId) != null) c,
  ];
  int _i = 0;

  void _next() => _i + 1 < _cards.length
      ? setState(() => _i++)
      : Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final many = _cards.length > 1;
    if (_cards.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop();
      });
      return const Scaffold();
    }
    final card = _cards[_i];
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (many && _i + 1 < _cards.length)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l.skip),
            ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          12,
          0,
          12,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        child: CardDetail(
          key: ValueKey(_i), // a new flip for each card
          bird: birdById(card.birdId)!,
          card: card,
          flipIn: true,
          header: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              many
                  ? '${widget.title}  ${_i + 1} / ${_cards.length}'
                  : widget.title,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          onClose: _next,
        ),
      ),
    );
  }
}

/// The progress ring around a badge: an accent arc, or a full foil ring when done.
class _Ring extends CustomPainter {
  const _Ring(this.progress, {required this.track, required this.accent});
  final double progress;
  final Color track, accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arc = rect.deflate(3);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    if (progress >= 1) {
      // The foil of the boosters, all around.
      const silver = Color(0xFFDADBE0);
      paint
        ..strokeWidth = 6
        ..shader = SweepGradient(
          colors: [silver, accent, silver, accent, silver],
        ).createShader(rect);
      canvas.drawCircle(rect.center, arc.width / 2, paint);
      return;
    }
    canvas.drawCircle(rect.center, arc.width / 2, paint..color = track);
    if (progress > 0) {
      canvas.drawArc(
        arc,
        -pi / 2,
        2 * pi * progress,
        false,
        paint..color = accent,
      );
    }
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.progress != progress || old.accent != accent || old.track != track;
}

/// A series' birds of the region, 3 per row: won cards, "heard" birds and "?".
class _SeriesCards extends StatelessWidget {
  const _SeriesCards(this.s);
  final SeriesState s;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final cards = store.cards;
    final best = bestCards(cards);
    final heard = store.heard;
    final entries = [for (final b in s.birds) (b, best[b.id])];
    final openable = [
      for (final e in entries)
        if (e.$2 != null || heard.contains(e.$1.id)) e,
    ];
    return Scaffold(
      appBar: AppBar(title: Text('${seriesName(l, s)}  ${s.owned}/${s.total}')),
      body: GridView.builder(
        padding: EdgeInsets.fromLTRB(
          12,
          12,
          12,
          12 + MediaQuery.paddingOf(context).bottom,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.68,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: entries.length,
        itemBuilder: (context, i) {
          final (b, c) = entries[i];
          final open = openable.indexOf(entries[i]);
          return CardTile(
            bird: b,
            card: c,
            copies: cards.where((x) => x.birdId == b.id).length,
            heard: heard.contains(b.id),
            compact: true,
            onTap: open < 0
                ? null
                : () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          CardPager(entries: openable, initial: open),
                    ),
                  ),
          );
        },
      ),
    );
  }
}
