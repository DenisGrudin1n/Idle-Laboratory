import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:idle_laboratory/core/constants/feedback_limits.dart';
import 'package:idle_laboratory/core/enums/feedback_category.dart';
import 'package:idle_laboratory/core/enums/feedback_validation_error.dart';
import 'package:idle_laboratory/core/exceptions/feedback_validation_exception.dart';
import 'package:idle_laboratory/features/home/domain/exceptions/feedback_transport_exceptions.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_attachment.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_device_snapshot.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_device_info_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_endpoint_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_screenshot_upload_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_submit_port.dart';
import 'package:idle_laboratory/features/home/domain/services/feedback_service.dart';
import 'package:mocktail/mocktail.dart';

class _MockSubmitPort extends Mock implements FeedbackSubmitPort {}

class _MockDeviceInfo extends Mock implements FeedbackDeviceInfoPort {}

class _MockUploader extends Mock implements FeedbackScreenshotUploadPort {}

class _FakeEndpointPort extends Fake implements FeedbackEndpointPort {
  _FakeEndpointPort({required this.configured});

  final bool configured;

  @override
  bool get isConfigured => configured;

  @override
  String get submitUrl => configured ? 'https://example.test/form' : '';

  @override
  String get screenshotUploadUrl => 'https://example.test/upload';

  @override
  String get screenshotRetention => '72h';
}

void main() {
  late FeedbackService service;
  late _MockSubmitPort submitPort;
  late _MockDeviceInfo deviceInfo;
  late _MockUploader uploader;

  setUpAll(() {
    registerFallbackValue(FeedbackCategory.bug);
    registerFallbackValue(const <FeedbackAttachment>[]);
    registerFallbackValue(
      const FeedbackDeviceSnapshot(
        appVersion: '0',
        buildNumber: '0',
        platform: 'test',
        osVersion: '0',
        deviceModel: 'test',
      ),
    );
  });

  setUp(() {
    submitPort = _MockSubmitPort();
    deviceInfo = _MockDeviceInfo();
    uploader = _MockUploader();
    service = FeedbackService(
      submitPort,
      deviceInfo,
      _FakeEndpointPort(configured: true),
      uploader,
    );
    when(deviceInfo.collect).thenAnswer(
      (_) async => const FeedbackDeviceSnapshot(
        appVersion: '1.0.0',
        buildNumber: '1',
        platform: 'test',
        osVersion: '1',
        deviceModel: 'unit',
      ),
    );
    when(
      () => submitPort.submit(
        message: any(named: 'message'),
        name: any(named: 'name'),
        email: any(named: 'email'),
        category: any(named: 'category'),
        device: any(named: 'device'),
        screenshotUrls: any(named: 'screenshotUrls'),
      ),
    ).thenAnswer((_) async {});
  });

  test('validate rejects short messages', () {
    expect(
      service.validate(message: 'hi', name: '', email: '', attachments: const []),
      [FeedbackValidationError.messageTooShort],
    );
  });

  test('validate rejects invalid optional email', () {
    expect(
      service.validate(
        message: 'Something broke in crafting.',
        name: 'Denis',
        email: 'not-an-email',
        attachments: const [],
      ),
      [FeedbackValidationError.emailInvalid],
    );
  });

  test('validate collects multiple field errors', () {
    expect(
      service.validate(
        message: 'hi',
        name: 'Denis',
        email: 'not-an-email',
        attachments: const [],
      ),
      [
        FeedbackValidationError.messageTooShort,
        FeedbackValidationError.emailInvalid,
      ],
    );
  });

  test('validate rejects oversized attachments', () {
    final big = FeedbackAttachment(
      id: '1',
      fileName: 'big.jpg',
      bytes: Uint8List(FeedbackLimits.maxAttachmentBytes + 1),
    );
    expect(
      service.validate(
        message: 'Something broke in crafting.',
        name: '',
        email: '',
        attachments: [big],
      ),
      [FeedbackValidationError.attachmentTooLarge],
    );
  });

  test('validate rejects missing endpoint', () {
    final unconfigured = FeedbackService(
      submitPort,
      deviceInfo,
      _FakeEndpointPort(configured: false),
      uploader,
    );
    expect(
      unconfigured.validate(
        message: 'Something broke in crafting.',
        name: '',
        email: '',
        attachments: const [],
      ),
      [FeedbackValidationError.notConfigured],
    );
  });

  test('submit aborts without queue on screenshot upload policy reject', () async {
    final shot = FeedbackAttachment(
      id: '1',
      fileName: 'a.png',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    when(() => uploader.uploadAll(any())).thenThrow(
      FeedbackScreenshotUploadException('boom'),
    );

    await expectLater(
      () => service.submit(
        message: 'Something broke in crafting.',
        name: 'Tester',
        email: 'denish@testmail.com',
        category: FeedbackCategory.bug,
        attachments: [shot],
      ),
      throwsA(
        isA<FeedbackValidationException>().having(
          (e) => e.errors,
          'errors',
          [FeedbackValidationError.attachmentUploadFailed],
        ),
      ),
    );
    verifyNever(
      () => submitPort.submit(
        message: any(named: 'message'),
        name: any(named: 'name'),
        email: any(named: 'email'),
        category: any(named: 'category'),
        device: any(named: 'device'),
        screenshotUrls: any(named: 'screenshotUrls'),
      ),
    );
    expect(service.hasQueued, isFalse);
  });

  test('submit queues on transient screenshot upload network failure', () async {
    final shot = FeedbackAttachment(
      id: '1',
      fileName: 'a.png',
      bytes: Uint8List.fromList([1, 2, 3]),
    );
    when(() => uploader.uploadAll(any())).thenThrow(Exception('socket hang up'));

    await expectLater(
      () => service.submit(
        message: 'Something broke in crafting.',
        name: 'Tester',
        email: 'denish@testmail.com',
        category: FeedbackCategory.bug,
        attachments: [shot],
      ),
      throwsA(isA<Exception>()),
    );
    verifyNever(
      () => submitPort.submit(
        message: any(named: 'message'),
        name: any(named: 'name'),
        email: any(named: 'email'),
        category: any(named: 'category'),
        device: any(named: 'device'),
        screenshotUrls: any(named: 'screenshotUrls'),
      ),
    );
    expect(service.hasQueued, isTrue);
  });

  test('submit uploads screenshots then posts URLs', () async {
    final shots = [
      for (var i = 0; i < 3; i++)
        FeedbackAttachment(
          id: '$i',
          fileName: 's$i.png',
          bytes: Uint8List.fromList([i, i, i]),
        ),
    ];
    when(() => uploader.uploadAll(any())).thenAnswer(
      (_) async => [
        'https://litter.catbox.moe/a.png',
        'https://litter.catbox.moe/b.png',
        'https://litter.catbox.moe/c.png',
      ],
    );

    await service.submit(
      message: 'Something broke in crafting.',
      name: 'Tester',
      email: 'denish@testmail.com',
      category: FeedbackCategory.ux,
      attachments: shots,
    );

    final verified = verify(
      () => submitPort.submit(
        message: captureAny(named: 'message'),
        name: 'Tester',
        email: 'denish@testmail.com',
        category: FeedbackCategory.ux,
        device: any(named: 'device'),
        screenshotUrls: captureAny(named: 'screenshotUrls'),
      ),
    )..called(1);
    expect(verified.captured[0], 'Something broke in crafting.');
    expect(verified.captured[1], [
      'https://litter.catbox.moe/a.png',
      'https://litter.catbox.moe/b.png',
      'https://litter.catbox.moe/c.png',
    ]);
  });

  test('queued payload expires after queueTtl', () async {
    var now = DateTime.utc(2026, 1, 1, 12);
    final timed = FeedbackService(
      submitPort,
      deviceInfo,
      _FakeEndpointPort(configured: true),
      uploader,
      clock: () => now,
    );
    when(
      () => submitPort.submit(
        message: any(named: 'message'),
        name: any(named: 'name'),
        email: any(named: 'email'),
        category: any(named: 'category'),
        device: any(named: 'device'),
        screenshotUrls: any(named: 'screenshotUrls'),
      ),
    ).thenThrow(Exception('network down'));

    await expectLater(
      () => timed.submit(
        message: 'Something broke in crafting.',
        name: '',
        email: '',
        category: FeedbackCategory.bug,
        attachments: const [],
      ),
      throwsA(isA<Exception>()),
    );
    expect(timed.hasQueued, isTrue);

    now = now.add(FeedbackLimits.queueTtl);
    expect(timed.hasQueued, isFalse);
    expect(await timed.flushQueue(), isFalse);
  });
}
