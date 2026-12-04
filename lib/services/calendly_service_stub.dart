import 'backend_service.dart';

Future<bool> openCalendlyPopup({
  String? customUrl,
  String? prefillName,
  String? prefillEmail,
}) async {
  var url = customUrl ?? BackendService.calendlyMeetingUrl;
  final params = <String>[];
  if (prefillName != null && prefillName.trim().isNotEmpty) {
    params.add('name=${Uri.encodeComponent(prefillName.trim())}');
  }
  if (prefillEmail != null && prefillEmail.trim().isNotEmpty) {
    params.add('email=${Uri.encodeComponent(prefillEmail.trim())}');
  }
  if (params.isNotEmpty) {
    url += (url.contains('?') ? '&' : '?') + params.join('&');
  }
  return BackendService.openUrl(url);
}
