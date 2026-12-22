import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('Razorpay')
external JSFunction? get _razorpayConstructor;

Future<({bool success, String? paymentId, String? error})>
    openPlatformRazorpay({
  required String keyId,
  required int amountPaise,
  required String orderId,
  required String name,
  required String description,
  required String customerName,
  required String customerEmail,
  required String customerPhone,
}) async {
  final ctor = _razorpayConstructor;
  if (ctor == null) {
    return (
      success: false,
      paymentId: null,
      error: 'Razorpay SDK failed to load. Check internet connection.',
    );
  }

  final completer =
      Completer<({bool success, String? paymentId, String? error})>();

  final options = <String, dynamic>{
    'key': keyId,
    'amount': amountPaise,
    'currency': 'INR',
    'name': name,
    'description': description,
    if (orderId.isNotEmpty) 'order_id': orderId,
    'prefill': <String, dynamic>{
      'name': customerName,
      'email': customerEmail,
      'contact': customerPhone,
    },
    'theme': <String, dynamic>{
      'color': '#002B1E',
    },
  }.jsify() as JSObject;

  options['handler'] = ((JSObject response) {
    if (completer.isCompleted) return;
    final paymentId =
        (response['razorpay_payment_id'] as JSString?)?.toDart ?? '';
    completer.complete((
      success: true,
      paymentId: paymentId.isNotEmpty ? paymentId : 'rzp_paid',
      error: null,
    ));
  }).toJS;

  final modal = JSObject();
  modal['ondismiss'] = (() {
    if (completer.isCompleted) return;
    completer.complete((
      success: false,
      paymentId: null,
      error: 'Payment cancelled.',
    ));
  }).toJS;
  options['modal'] = modal;

  final instance = ctor.callAsConstructor<JSObject>(options);
  instance.callMethod(
    'on'.toJS,
    'payment.failed'.toJS,
    ((JSObject err) {
      if (completer.isCompleted) return;
      final errorObj = err['error'] as JSObject?;
      final desc = (errorObj?['description'] as JSString?)?.toDart ??
          'Razorpay payment failed.';
      completer.complete((
        success: false,
        paymentId: null,
        error: desc,
      ));
    }).toJS,
  );
  instance.callMethod('open'.toJS);

  return completer.future;
}
