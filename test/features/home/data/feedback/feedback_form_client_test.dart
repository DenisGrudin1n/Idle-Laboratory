import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:idle_laboratory/core/enums/feedback_category.dart';
import 'package:idle_laboratory/features/home/data/feedback/feedback_form_client.dart';
import 'package:idle_laboratory/features/home/domain/exceptions/feedback_transport_exceptions.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_device_snapshot.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_endpoint_port.dart';

class _FakeEndpoint implements FeedbackEndpointPort {
  @override
  bool get isConfigured => true;

  @override
  String get submitUrl => 'https://example.test/form';

  @override
  String get screenshotUploadUrl => 'https://example.test/upload';

  @override
  String get screenshotRetention => '72h';
}

void main() {
  const device = FeedbackDeviceSnapshot(
    appVersion: '1.0.0',
    buildNumber: '1',
    platform: 'test',
    osVersion: '1',
    deviceModel: 'unit',
  );

  test('submit succeeds on 2xx', () async {
    final client = FeedbackFormClient(
      _FakeEndpoint(),
      MockClient((request) async {
        expect(request.url.toString(), 'https://example.test/form');
        expect(request.method, 'POST');
        return http.Response('{"ok":true}', 200);
      }),
    );

    await client.submit(
      message: 'Hello from tests.',
      name: 'Denis',
      email: 'denis@test.com',
      category: FeedbackCategory.bug,
      device: device,
      screenshotUrls: const ['https://litter.catbox.moe/a.png'],
    );
  });

  test('submit throws FeedbackSubmitException on non-2xx', () async {
    final client = FeedbackFormClient(
      _FakeEndpoint(),
      MockClient((request) async => http.Response(jsonEncode({'error': 'nope'}), 400)),
    );

    await expectLater(
      () => client.submit(
        message: 'Hello from tests.',
        name: '',
        email: '',
        category: FeedbackCategory.other,
        device: device,
        screenshotUrls: const [],
      ),
      throwsA(isA<FeedbackSubmitException>()),
    );
  });
}
