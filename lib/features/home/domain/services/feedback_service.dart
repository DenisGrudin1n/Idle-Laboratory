import 'package:idle_laboratory/core/constants/feedback_limits.dart';
import 'package:idle_laboratory/core/enums/feedback_category.dart';
import 'package:idle_laboratory/core/enums/feedback_validation_error.dart';
import 'package:idle_laboratory/core/exceptions/feedback_validation_exception.dart';
import 'package:idle_laboratory/core/utils/feedback_form_validators.dart';
import 'package:idle_laboratory/features/home/domain/exceptions/feedback_transport_exceptions.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_attachment.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_device_info_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_endpoint_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_screenshot_upload_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_submit_port.dart';
import 'package:injectable/injectable.dart';

/// Validates, rate-limits, and submits beta feedback (thin outbound HTTPS only).
@lazySingleton
class FeedbackService {
  FeedbackService(
    this._submitPort,
    this._deviceInfo,
    this._endpointConfig,
    this._screenshotUploader, {
    @ignoreParam DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  final FeedbackSubmitPort _submitPort;
  final FeedbackDeviceInfoPort _deviceInfo;
  final FeedbackEndpointPort _endpointConfig;
  final FeedbackScreenshotUploadPort _screenshotUploader;
  final DateTime Function() _now;

  DateTime? _lastSubmitAt;
  _QueuedFeedback? _queued;

  bool get hasQueued {
    _expireQueueIfNeeded();
    return _queued != null;
  }

  /// Collects every current validation problem (field + form). Empty = ok to send.
  List<FeedbackValidationError> validate({
    required String message,
    required String name,
    required String email,
    required List<FeedbackAttachment> attachments,
    bool ignoreCooldown = false,
  }) {
    if (!_endpointConfig.isConfigured) {
      return const [FeedbackValidationError.notConfigured];
    }

    final errors = FeedbackFormValidators.fieldErrors(
      message: message,
      name: name,
      email: email,
      attachmentByteLengths: attachments.map((a) => a.sizeBytes),
    );

    if (!ignoreCooldown && _lastSubmitAt != null) {
      final elapsed = _now().difference(_lastSubmitAt!);
      if (elapsed < FeedbackLimits.submitCooldown) {
        errors.add(FeedbackValidationError.cooldown);
      }
    }
    return errors;
  }

  /// Submits now. Queues on transient transport failures (form POST *or* screenshot
  /// upload network/timeout). Does **not** queue HTTP/policy rejects
  /// ([FeedbackSubmitException], [FeedbackScreenshotUploadException] → validation).
  ///
  /// If screenshots are attached, every image must upload successfully before the
  /// form is posted — otherwise nothing is sent.
  Future<void> submit({
    required String message,
    required String name,
    required String email,
    required FeedbackCategory category,
    required List<FeedbackAttachment> attachments,
  }) async {
    final errors = validate(
      message: message,
      name: name,
      email: email,
      attachments: attachments,
    );
    if (errors.isNotEmpty) throw FeedbackValidationException(errors);

    final payload = _QueuedFeedback(
      message: message.trim(),
      name: name.trim(),
      email: email.trim(),
      category: category,
      attachments: List<FeedbackAttachment>.unmodifiable(attachments),
      queuedAt: _now(),
    );

    try {
      await _send(payload);
      _queued = null;
      _lastSubmitAt = _now();
    } on FeedbackValidationException {
      rethrow;
    } on FeedbackSubmitException {
      rethrow;
    } on Object {
      _queued = payload;
      rethrow;
    }
  }

  /// Retries the last failed submission (if any). Returns `false` when nothing queued
  /// (including after [FeedbackLimits.queueTtl] expiry).
  Future<bool> flushQueue() async {
    _expireQueueIfNeeded();
    final queued = _queued;
    if (queued == null) return false;

    final errors = validate(
      message: queued.message,
      name: queued.name,
      email: queued.email,
      attachments: queued.attachments,
      ignoreCooldown: true,
    );
    if (errors.isNotEmpty) throw FeedbackValidationException(errors);

    await _send(queued);
    _queued = null;
    _lastSubmitAt = _now();
    return true;
  }

  void _expireQueueIfNeeded() {
    final queued = _queued;
    if (queued == null) return;
    if (_now().difference(queued.queuedAt) >= FeedbackLimits.queueTtl) {
      _queued = null;
    }
  }

  Future<void> _send(_QueuedFeedback payload) async {
    var screenshotUrls = const <String>[];
    if (payload.attachments.isNotEmpty) {
      try {
        screenshotUrls = await _screenshotUploader.uploadAll(payload.attachments);
      } on FeedbackScreenshotUploadException {
        // Host policy / non-HTTPS body — not retryable via queue.
        throw FeedbackValidationException(const [
          FeedbackValidationError.attachmentUploadFailed,
        ]);
      }
      // Transient network / timeout: propagate so [submit] can queue the payload.
    }

    final device = await _deviceInfo.collect();
    await _submitPort.submit(
      message: payload.message,
      name: payload.name,
      email: payload.email,
      category: payload.category,
      device: device,
      screenshotUrls: screenshotUrls,
    );
  }
}

class _QueuedFeedback {
  const _QueuedFeedback({
    required this.message,
    required this.name,
    required this.email,
    required this.category,
    required this.attachments,
    required this.queuedAt,
  });

  final String message;
  final String name;
  final String email;
  final FeedbackCategory category;
  final List<FeedbackAttachment> attachments;
  final DateTime queuedAt;
}
