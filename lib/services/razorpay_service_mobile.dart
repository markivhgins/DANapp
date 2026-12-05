import 'dart:async';
import 'package:razorpay_flutter/razorpay_flutter.dart';

/// Native Android / iOS Razorpay Checkout using `razorpay_flutter`.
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
  final razorpay = Razorpay();

  void finish(Map<String, dynamic> result) {
    razorpay.clear();
    if (!completer.isCompleted) {
      completer.complete(result);
    }
  }

  razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse response) {
    finish({
      'success': true,
      'razorpay_payment_id': response.paymentId ?? '',
      'razorpay_order_id': response.orderId ?? orderId,
      'razorpay_signature': response.signature ?? '',
    });
  });

  razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, (PaymentFailureResponse response) {
    finish({
      'success': false,
      'error': response.message ?? 'Payment cancelled or failed.',
    });
  });

  razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, (ExternalWalletResponse response) {
    finish({
      'success': false,
      'error': 'External wallet selected: ${response.walletName ?? ''}',
    });
  });

  final options = <String, dynamic>{
    'key': keyId,
    'amount': amountPaise,
    'currency': currency,
    'name': name,
    'description': description,
    if (orderId.isNotEmpty) 'order_id': orderId,
    'prefill': {
      'name': prefillName,
      'email': prefillEmail,
      'contact': prefillContact,
    },
    'theme': {'color': '#D4AF37'},
  };

  try {
    razorpay.open(options);
  } catch (e) {
    finish({'success': false, 'error': e.toString()});
  }

  return completer.future;
}
