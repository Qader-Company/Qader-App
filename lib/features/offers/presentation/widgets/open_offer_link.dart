import 'package:flutter/widgets.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/widgets/app_toast.dart';
import '../offers_copy.dart';

/// Opens [link] outside the app: Android and iOS hand Zoom, Google Meet and
/// Teams links to their app when it is installed, otherwise to the browser.
/// A link without a scheme (`qader.com`) is opened as `https`. Shows an
/// error toast when it cannot be opened.
Future<void> openOfferLink(BuildContext context, String link) async {
  final uri = Uri.tryParse(link.contains('://') ? link : 'https://$link');
  final opened =
      uri != null &&
      uri.hasScheme &&
      await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (opened || !context.mounted) return;
  showAppToast(context, ot(context, 'link_failed'), type: ToastType.error);
}
