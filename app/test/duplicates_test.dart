import 'package:early_bird/cards.dart';
import 'package:early_bird/ui/collection.dart';
import 'package:flutter_test/flutter_test.dart';

CardData _card(String rarity, int quality, int day) => CardData.fromJson({
  'bird': 'robin',
  'stats': <String, dynamic>{},
  'quality': quality,
  'rarity': rarity,
  'earned': DateTime(2026, 1, day).toIso8601String(),
});

void main() {
  test('spares: same bird, rarity and art; the best quality is kept', () {
    final low = _card('common', 40, 1), best = _card('common', 60, 2);
    final mid = _card('common', 50, 3), rare = _card('rare', 10, 4);
    final spares = spareCards([low, best, mid, rare]);
    expect(spares.map((c) => c.quality).toSet(), {40, 50});
    expect(spareCards([rare, best]), isEmpty); // another rarity: not a copy
  });
}
