import 'package:url_launcher/url_launcher.dart';

Future<void> openMapsDirections(
  double lat,
  double lon, {
  String? label,
}) async {
  final name = label != null ? Uri.encodeComponent(label) : '';
  final uri = Uri.parse(
    'https://www.google.com/maps/dir/?api=1&destination=$lat,$lon&destination_place_id=$name',
  );
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

Future<void> openEmail(String email, {String? subject, String? body}) async {
  final uri = Uri(
    scheme: 'mailto',
    path: email,
    queryParameters: {
      if (subject != null) 'subject': subject,
      if (body != null) 'body': body,
    },
  );
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri);
  }
}
