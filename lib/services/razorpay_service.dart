export 'razorpay_service_stub.dart'
    if (dart.library.io) 'razorpay_service_mobile.dart'
    if (dart.library.js_interop) 'razorpay_service_web.dart'
    show openRazorpayCheckout;
