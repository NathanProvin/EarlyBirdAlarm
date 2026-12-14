import 'package:early_bird/ios_alarms.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AlarmKit weekdays: Dart Monday 1 .. Sunday 7, sorted', () {
    expect(kitWeekdays({7, 1, 3}), ['monday', 'wednesday', 'sunday']);
    expect(kitWeekdays({}), isEmpty);
  });

  test('only an alarm due within seconds rings in the app, not through AlarmKit', () {
    final now = DateTime(2026, 12, 9, 7);
    expect(ringsNow(now, now), isTrue); // "Guess the bird" tapped: ring now
    expect(ringsNow(now.add(const Duration(seconds: 2)), now), isTrue);
    expect(ringsNow(now.add(const Duration(minutes: 3)), now), isFalse); // the rooster
    expect(ringsNow(now.add(const Duration(hours: 9)), now), isFalse);
  });
}
