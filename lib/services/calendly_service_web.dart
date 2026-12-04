import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'backend_service.dart';

@JS('Calendly')
external JSObject? get _calendlyJS;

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

  final calendly = _calendlyJS;
  if (calendly != null && calendly.has('initPopupWidget')) {
    try {
      final opts = JSObject()..setProperty('url'.toJS, url.toJS);
      calendly.callMethod('initPopupWidget'.toJS, opts);
      return true;
    } catch (_) {
      // Fallback to external popup/tab
    }
  }
  return BackendService.openUrl(url);
}
