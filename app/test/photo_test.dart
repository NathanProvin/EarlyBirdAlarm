import 'dart:io';

import 'package:early_bird/birds.dart';
import 'package:early_bird/content.dart';
import 'package:early_bird/ui/card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('a friend\'s card photo shows once fetched', (tester) async {
    debugContentDir(Directory.systemTemp.createTempSync('eb_photo'));
    final jpg = File('assets/content/photos/anas_platyrhynchos.jpg')
        .readAsBytesSync();
    final bird = Bird.fromJson(
      {
        'id': 'duck', 'latin': 'd', 'en': 'd', 'fr': 'd', //
        'order': 'o', 'family': 'Anatidae', 'number': 1,
        'photo': 'photos/duck.jpg', 'photoCredit': 'p',
        'shiny': [
          {
            'photo': 'photos/duck-shiny.jpg',
            'credit': 'c',
            'kind': 'leucistic',
          },
        ],
        'recordings': [],
        'stats': <String, dynamic>{
          'weight': [20, 2],
          'wingspan': [22, 1],
          'length': null,
          'distance': [0, 50],
        },
      },
      {5: 'common'},
    );
    await http.runWithClient(
      () async {
        await tester.pumpWidget(
          MaterialApp(
            home: Column(
              children: [
                for (final w in [40.0, 128.0, 300.0])
                  SizedBox(
                    width: w,
                    height: w,
                    child: BirdPhoto(bird, photo: 'photos/duck-shiny.jpg'),
                  ),
              ],
            ),
          ),
        );
        for (var i = 0; i < 40; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)),
          );
          await tester.pump();
        }
      },
      () => MockClient((_) async {
        return http.Response.bytes(jpg, 200);
      }),
    );
    expect(phonePath('photos/duck-shiny.jpg'), isNotNull);
    final raws = tester.widgetList<RawImage>(find.byType(RawImage)).toList();
    expect(raws, isNotEmpty);
    expect(raws.every((r) => r.image != null), isTrue);
  });
}
