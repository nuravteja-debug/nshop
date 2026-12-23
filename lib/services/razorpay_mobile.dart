import 'dart:async';
import 'dart:io';
import 'package:razorpay_flutter/razorpay_flutter.dart';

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
  if (!Platform.isAndroid && !Platform.isIOS) {
    return (
      success: false,
      paymentId: null,
      error: 'Razorpay native checkout is supported on Android, iOS, and Web.',
    );
  }

  final razorpay = Razorpay();
  final completer =
      Completer<({bool success, String? paymentId, String? error})>();

  void handleSuccess(PaymentSuccessResponse response) {
    if (completer.isCompleted) return;
    razorpay.clear();
    completer.complete((
      success: true,
      paymentId: (response.paymentId ?? '').isNotEmpty
          ? response.paymentId
          : 'rzp_paid',
      error: null,
    ));
  }

  void handleError(PaymentFailureResponse response) {
    if (completer.isCompleted) return;
    razorpay.clear();
    completer.complete((
      success: false,
      paymentId: null,
      error: response.message ?? 'Razorpay payment cancelled or failed.',
    ));
  }

  void handleExternalWallet(ExternalWalletResponse response) {
    if (completer.isCompleted) return;
    razorpay.clear();
    completer.complete((
      success: true,
      paymentId: 'wallet_${response.walletName ?? 'external'}',
      error: null,
    ));
  }

  razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, handleSuccess);
  razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, handleError);
  razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, handleExternalWallet);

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
  };

  try {
    razorpay.open(options);
  } catch (e) {
    razorpay.clear();
    if (!completer.isCompleted) {
      completer.complete((
        success: false,
        paymentId: null,
        error: e.toString(),
      ));
    }
  }

  return completer.future;
}
