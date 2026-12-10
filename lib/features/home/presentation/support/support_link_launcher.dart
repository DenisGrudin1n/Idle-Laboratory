import 'package:idle_laboratory/core/constants/support_links.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the Ko-fi tip page in an external browser.
///
/// Kept in presentation (url_launcher is platform/Flutter); inject a fake in tests.
class SupportLinkLauncher {
  const SupportLinkLauncher();

  Future<bool> openKoFi() => openUri(Uri.parse(SupportLinks.koFiUrl));

  Future<bool> openUri(Uri uri) async {
    if (!await canLaunchUrl(uri)) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
