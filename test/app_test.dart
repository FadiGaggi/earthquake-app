import 'dart:convert';

import 'package:earthquake_app/main.dart';
import 'package:earthquake_app/providers/app_data_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

final body = jsonEncode({
  'type': 'FeatureCollection',
  'metadata': {'title': 'USGS', 'count': 1},
  'features': [
    {
      'id': 'a',
      'properties': {
        'mag': 5.1,
        'place': 'Test place',
        'time': 1700000000000,
        'alert': 'green',
      },
    },
  ],
});

void main() {
  late List<Uri> requests;
  late AppDataProvider provider;

  setUp(() {
    requests = [];
    provider = AppDataProvider(
      client: MockClient((request) async {
        requests.add(request.url);
        return http.Response(body, 200);
      }),
    );
  });

  test('loads data without a location filter by default', () async {
    await provider.init();
    expect(provider.earthquakeModel!.features!.single.properties!.mag, 5.1);
    expect(requests.single.queryParameters['orderby'], 'time');
    expect(requests.single.queryParameters.containsKey('latitude'), isFalse);
    expect(
      requests.single.queryParameters['endtime'],
      '${provider.endTime}T23:59:59',
    );
  });

  test('sorting and dates reload at once', () async {
    await provider.init();
    provider
      ..setOrder('magnitude')
      ..setStartTime('2026-08-01')
      ..setEndTime('2026-08-05');
    await pumpEventQueue();
    expect(requests.length, 4);
    expect(requests.last.queryParameters['orderby'], 'magnitude');
    expect(requests.last.queryParameters['starttime'], '2026-08-01');
    expect(requests.last.queryParameters['endtime'], '2026-08-05T23:59:59');
  });

  test('server error is reported', () async {
    final failing = AppDataProvider(
      client: MockClient((_) async => http.Response('bad', 400)),
    );
    await failing.init();
    expect(failing.errorMessage, 'Server error: 400');
    expect(failing.isLoading, isFalse);
  });

  testWidgets('Update Time Changes reloads and shows a SnackBar', (
    tester,
  ) async {
    provider.init();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: provider, child: const MyApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Test place'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Update Time Changes'));
    await tester.pump();

    expect(find.text('Times are updated'), findsOneWidget);
    expect(requests.length, 2);
  });
}
