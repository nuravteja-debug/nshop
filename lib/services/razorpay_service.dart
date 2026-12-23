import 'razorpay_stub.dart'
    if (dart.library.js_interop) 'razorpay_web.dart'
    if (dart.library.io) 'razorpay_mobile.dart' as platform_rzp;
import 'supabase_service.dart';

class NShopRazorpayService {
  NShopRazorpayService._();

  static const String _fallbackKeyId = String.fromEnvironment(
    'RAZORPAY_KEY_ID',
    defaultValue: '',
  );

  static Future<({bool success, String? paymentId, String? error})>
      payWithRazorpay({
    required double amountInr,
    required String description,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    String? overrideKeyId,
  }) async {
    String keyId = (overrideKeyId ?? '').trim();
    String orderId = '';
    int amountPaise = (amountInr * 100).round();

    if (NShopSupabaseService.isReady) {
      final orderRes = await NShopSupabaseService.createRazorpayOrder(
        amountInr: amountInr,
      );
      if (orderRes.error == null &&
          (orderRes.keyId ?? '').isNotEmpty &&
          (orderRes.orderId ?? '').isNotEmpty) {
        keyId = orderRes.keyId!;
        orderId = orderRes.orderId!;
        amountPaise = orderRes.amountPaise ?? amountPaise;
      } else if (keyId.isEmpty && _fallbackKeyId.isEmpty) {
        return (
          success: false,
          paymentId: null,
          error: orderRes.error ??
              'Add RAZORPAY_KEY_ID & RAZORPAY_KEY_SECRET in Supabase Edge Function Secrets.',
        );
      }
    }

    if (keyId.isEmpty) keyId = _fallbackKeyId;
    if (keyId.isEmpty) {
      return (
        success: false,
        paymentId: null,
        error:
            'Razorpay API key not configured. Add RAZORPAY_KEY_ID & RAZORPAY_KEY_SECRET in Supabase Secrets or enter your Key ID.',
      );
    }

    return platform_rzp.openPlatformRazorpay(
      keyId: keyId,
      amountPaise: amountPaise,
      orderId: orderId,
      name: 'NShop Horology',
      description: description,
      customerName: customerName,
      customerEmail: customerEmail,
      customerPhone: customerPhone,
    );
  }
}
