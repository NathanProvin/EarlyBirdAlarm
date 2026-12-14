import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// iPhone (iOS 26+): Apple's AlarmKit rings every scheduled alarm, the app closed or the
/// phone rebooted included (AppDelegate.swift). Its alert has "Guess the bird", which
/// opens the app: the alarm plugin then rings the same bird inside the open app and the
/// usual RingScreen shows. The plugin never holds a future alarm on iOS: it would need
/// silent background audio to stay alive, which App Review rejects (decisions.md, iOS).
final bool iOS = Platform.isIOS;

const _kit = MethodChannel('early_bird/alarmkit');

const _weekdays = [
  'monday',
  'tuesday',
  'wednesday',
  'thursday',
  'friday',
  'saturday',
  'sunday',
];

/// AlarmKit's weekday names for Dart's DateTime.monday (1) .. sunday (7).
List<String> kitWeekdays(Set<int> days) => [
  for (final d in days.toList()..sort()) _weekdays[d - 1],
];

/// An alarm due within a few seconds rings in the open app (after "Guess the bird"),
/// not through AlarmKit.
bool ringsNow(DateTime at, DateTime now) =>
    at.difference(now) < const Duration(seconds: 5);

/// Schedules (or replaces) AlarmKit alarm [id] at [at], or every [weekdays] at
/// [hour]:[minute] when not empty. [sound]: a downloaded file's path or an `assets/` key
/// (the system's alarm sound when null).
Future<void> kitSchedule({
  required int id,
  required DateTime at,
  required int hour,
  required int minute,
  List<String> weekdays = const [],
  required String? sound,
  required String title,
  required String guess,
}) async {
  try {
    await _kit.invokeMethod<void>('schedule', {
      'id': id,
      'at': at.millisecondsSinceEpoch,
      'hour': hour,
      'minute': minute,
      'weekdays': weekdays,
      'sound': sound,
      'title': title,
      'guess': guess,
    });
  } on PlatformException catch (e) {
    // Alarms not allowed (the onboarding's alarm row shows it with a Fix button).
    debugPrint('alarmkit: $e');
  }
}

Future<void> kitCancel(int id) => _kit.invokeMethod<void>('cancel', id);

/// The alarm whose "Guess the bird" was tapped since the last call (null if none).
Future<int?> kitOpened() => _kit.invokeMethod<int>('opened');

/// [onOpened] runs when "Guess the bird" is tapped while the app is alive.
void onKitOpened(Future<void> Function() onOpened) =>
    _kit.setMethodCallHandler((call) async {
      if (call.method == 'opened') await onOpened();
    });
