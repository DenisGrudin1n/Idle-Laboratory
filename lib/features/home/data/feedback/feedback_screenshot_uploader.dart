import 'package:http/http.dart' as http;
import 'package:idle_laboratory/features/home/domain/exceptions/feedback_transport_exceptions.dart';
import 'package:idle_laboratory/features/home/domain/models/feedback_attachment.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_endpoint_port.dart';
import 'package:idle_laboratory/features/home/domain/ports/feedback_screenshot_upload_port.dart';
import 'package:injectable/injectable.dart';

/// Uploads feedback screenshots to a temporary public host; returns HTTPS URLs.
@LazySingleton(as: FeedbackScreenshotUploadPort)
class FeedbackScreenshotUploader implements FeedbackScreenshotUploadPort {
  FeedbackScreenshotUploader(this._config, this._httpClient);

  final FeedbackEndpointPort _config;
  final http.Client _httpClient;

  @override
  Future<List<String>> uploadAll(List<FeedbackAttachment> attachments) async {
    final urls = <String>[];
    for (final attachment in attachments) {
      urls.add(await uploadOne(attachment));
    }
    return urls;
  }

  Future<String> uploadOne(FeedbackAttachment attachment) async {
    final uri = Uri.parse(_config.screenshotUploadUrl);
    final request = http.MultipartRequest('POST', uri)
      ..fields['reqtype'] = 'fileupload'
      ..fields['time'] = _config.screenshotRetention
      ..files.add(
        http.MultipartFile.fromBytes(
          'fileToUpload',
          attachment.bytes,
          filename: attachment.fileName.isEmpty ? 'screenshot.jpg' : attachment.fileName,
        ),
      );

    final streamed = await _httpClient.send(request).timeout(const Duration(seconds: 45));
    final response = await http.Response.fromStream(streamed);
    final body = response.body.trim();
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        !_looksLikeHttpsUrl(body)) {
      throw FeedbackScreenshotUploadException(
        'Screenshot upload failed (${response.statusCode}): $body',
      );
    }
    return body;
  }

  bool _looksLikeHttpsUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null && uri.hasScheme && uri.isScheme('https') && uri.host.isNotEmpty;
  }
}
