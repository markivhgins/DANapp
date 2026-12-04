import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('Razorpay')
extension type _RazorpayJS._(JSObject _) implements JSObject {
  external factory _RazorpayJS(JSObject options);
  external void open();
  external void on(JSString event, JSFunction callback);
}

Future<Map<String, dynamic>> openRazorpayCheckout({
  required String keyId,
  required int amountPaise,
  required String currency,
  required String orderId,
  required String name,
  required String description,
  required String prefillName,
  required String prefillEmail,
  required String prefillContact,
}) {
  final completer = Completer<Map<String, dynamic>>();

  if (!globalContext.has('Razorpay')) {
    completer.complete({
      'success': false,
      'error': 'Razorpay Checkout SDK could not load. Please check your internet connection.',
    });
    return completer.future;
  }

  final prefill = JSObject()
    ..setProperty('name'.toJS, prefillName.toJS)
    ..setProperty('email'.toJS, prefillEmail.toJS)
    ..setProperty('contact'.toJS, prefillContact.toJS);

  final theme = JSObject()..setProperty('color'.toJS, '#E5BE73'.toJS);

  final modal = JSObject()
    ..setProperty(
      'ondismiss'.toJS,
      (() {
        if (!completer.isCompleted) {
          completer.complete({
            'success': false,
            'cancelled': true,
            'error': 'Payment checkout cancelled.',
          });
        }
      }).toJS,
    );

  final options = JSObject()
    ..setProperty('key'.toJS, keyId.toJS)
    ..setProperty('amount'.toJS, amountPaise.toJS)
    ..setProperty('currency'.toJS, currency.toJS)
    ..setProperty('name'.toJS, name.toJS)
    ..setProperty('description'.toJS, description.toJS)
    ..setProperty('prefill'.toJS, prefill)
    ..setProperty('theme'.toJS, theme)
    ..setProperty('modal'.toJS, modal)
    ..setProperty(
      'handler'.toJS,
      ((JSObject response) {
        if (!completer.isCompleted) {
          final paymentId = (response.getProperty('razorpay_payment_id'.toJS) as JSString?)?.toDart ?? '';
          final respOrderId = (response.getProperty('razorpay_order_id'.toJS) as JSString?)?.toDart ?? orderId;
          final signature = (response.getProperty('razorpay_signature'.toJS) as JSString?)?.toDart ?? '';
          completer.complete({
            'success': true,
            'razorpay_payment_id': paymentId,
            'razorpay_order_id': respOrderId,
            'razorpay_signature': signature,
          });
        }
      }).toJS,
    );

  if (orderId.isNotEmpty) {
    options.setProperty('order_id'.toJS, orderId.toJS);
  }

  try {
    final rzp = _RazorpayJS(options);
    rzp.on(
      'payment.failed'.toJS,
      ((JSObject errObj) {
        if (!completer.isCompleted) {
          final err = errObj.getProperty('error'.toJS) as JSObject?;
          final desc = (err?.getProperty('description'.toJS) as JSString?)?.toDart ?? 'Payment failed.';
          completer.complete({
            'success': false,
            'error': desc,
          });
        }
      }).toJS,
    );
    rzp.open();
  } catch (e) {
    if (!completer.isCompleted) {
      completer.complete({
        'success': false,
        'error': 'Failed to open Razorpay checkout: $e',
      });
    }
  }

  return completer.future;
}
