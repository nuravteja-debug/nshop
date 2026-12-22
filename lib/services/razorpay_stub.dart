import 'dart:async';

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
  return (
    success: false,
    paymentId: null,
    error: 'Razorpay Checkout JS is only available on Flutter Web.',
  );
}
