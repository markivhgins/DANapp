import 'dart:async';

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
}) async {
  return {
    'success': false,
    'unsupported': true,
    'error': 'Razorpay web checkout is available in browser mode. Use referral code INVEST100 for instant activation or open on web.',
  };
}
