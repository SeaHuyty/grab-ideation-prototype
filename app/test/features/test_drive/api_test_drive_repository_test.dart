import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grab_driver/core/locale/locale_controller.dart';
import 'package:grab_driver/dev/main_test_drive.dart';
import 'package:grab_driver/features/test_drive/data/repository/api_test_drive_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _event = {
  'id': 'e1',
  'title': {'en': 'YADEA test drive', 'km': 'សាកល្បង YADEA'},
  'posterUrl': 'https://example.com/yadea.jpg',
  'place': {'en': 'Grab head office', 'km': 'ការិយាល័យកណ្តាល Grab'},
  'mapsQuery': 'Grab office Phnom Penh',
  'startsOn': '2027-01-09',
  'endsOn': '2027-01-10',
  'opensAt': '08:00',
  'closesAt': '17:00',
  'models': {'en': 'YADEA E8', 'km': 'YADEA E8'},
  'bookingNeeded': true,
  'bring': {'en': 'ID card', 'km': 'អត្តសញ្ញាណប័ណ្ណ'},
};

const _video = {
  'id': 'v1',
  'title': {'en': 'Meet the E8', 'km': 'ស្គាល់ E8'},
  'source': {'en': 'YADEA · EV moto', 'km': 'YADEA · ម៉ូតូ EV'},
  'duration': '12:32',
  'thumbnailUrl': 'https://example.com/e8.jpg',
  'videoUrl': null,
};

ApiTestDriveRepository _repository({int status = 200}) {
  return ApiTestDriveRepository(
    baseUrl: 'http://api.test',
    client: MockClient((request) async {
      final data = switch (request.url.toString()) {
        'http://api.test/drivers/test-drive-events' => [_event],
        'http://api.test/drivers/ev-videos' => [_video],
        final url => throw StateError('Unexpected $url'),
      };
      return http.Response.bytes(
        utf8.encode(jsonEncode({'success': true, 'data': data})),
        status,
      );
    }),
  );
}

void main() {
  test('reads events', () async {
    final event = (await _repository().getEvents()).single;
    expect(event.poster, 'https://example.com/yadea.jpg');
    expect(event.title.km, 'សាកល្បង YADEA');
    expect(event.startDate, DateTime(2027, 1, 9));
    expect(event.endDate, DateTime(2027, 1, 10));
    expect(event.hours, '8:00–17:00');
    expect(event.bookingNeeded, isTrue);
    expect(event.mapsUri.queryParameters['query'], 'Grab office Phnom Penh');
  });

  test('reads videos', () async {
    final story = (await _repository().getStories()).single;
    expect(story.thumbnail, 'https://example.com/e8.jpg');
    expect(story.source.en, 'YADEA · EV moto');
    expect(story.videoUrl, isNull);
  });

  test('fails when the server does', () {
    expect(
      _repository(status: 500).getEvents(),
      throwsA(isA<http.ClientException>()),
    );
  });

  testWidgets('shows an event whose poster cannot load', (tester) async {
    SharedPreferences.setMockInitialValues({});
    // The Figma frame size.
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      TestDriveApp(
        localeController: LocaleController(LocaleController.english),
        repository: _repository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    // Tests have no network, so both pictures show the placeholder.
    expect(find.byIcon(Icons.image_not_supported_outlined), findsNWidgets(2));
    await tester.tap(find.text('9 – 10 Jan 2027'));
    await tester.pumpAndSettle();
    expect(find.text('9–10 Jan 2027 · 8:00–17:00'), findsOneWidget);
    expect(find.text('Needed'), findsOneWidget);
  });
}
