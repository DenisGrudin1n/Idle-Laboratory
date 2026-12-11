import 'package:http/http.dart' as http;
import 'package:idle_laboratory/core/enums/feedback_category.dart';
import 'package:idle_laboratory/core/extensions/feedback_category_ext.dart';
import 'package:idle_laboratory/features/home/data/feedback/feedback_endpoint_config.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_device_snapshot.dart';
import 'package:injectable/injectable.dart';

/// Multipart POST to Formspree / Forminit / Make webhook (no Telegram secrets in-app).
///
/// Screenshots are sent as HTTPS URL fields (uploaded earlier) — free Formspree
/// rejects binary file parts.
@lazySingleton
class FeedbackFormClient {
  FeedbackFormClient(this._config);

  final FeedbackEndpointConfig _config;

  Future<void> submit({
    required String message,
    required String name,
    required String email,
    required FeedbackCategory category,
    required FeedbackDeviceSnapshot device,
    required List<String> screenshotUrls,
  }) async {
    final uri = Uri.parse(_config.submitUrl);
    final composedMessage = _composeMessage(message, screenshotUrls);
    final request = http.MultipartRequest('POST', uri)
      ..headers['Accept'] = 'application/json'
      ..fields['message'] = composedMessage
      ..fields['category'] = category.wireValue
      ..fields['subject'] = 'Idle Laboratory feedback (${category.wireValue})'
      ..fields.addAll(device.toFormFields());

    if (name.isNotEmpty) {
      request.fields['name'] = name;
    }
    if (email.isNotEmpty) {
      request.fields['email'] = email;
      request.fields['_replyto'] = email;
    }

    for (var i = 0; i < screenshotUrls.length; i++) {
      request.fields['screenshot${i + 1}'] = screenshotUrls[i];
    }
    if (screenshotUrls.isNotEmpty) {
      request.fields['screenshots'] = screenshotUrls.join('\n');
    }

    final streamed = await request.send().timeout(const Duration(seconds: 45));
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode >= 200 && response.statusCode < 300) return;

    throw FeedbackSubmitException(
      'Feedback submit failed (${response.statusCode}): ${response.body}',
    );
  }

  String _composeMessage(String message, List<String> screenshotUrls) {
    if (screenshotUrls.isEmpty) return message;
    final buffer = StringBuffer(message)..writeln()..writeln()..writeln('Screenshots:');
    for (var i = 0; i < screenshotUrls.length; i++) {
      buffer.writeln('${i + 1}. ${screenshotUrls[i]}');
    }
    return buffer.toString().trimRight();
  }
}

/// Non-network HTTP rejection from the feedback endpoint.
class FeedbackSubmitException implements Exception {
  FeedbackSubmitException(this.message);
  final String message;

  @override
  String toString() => message;
}
