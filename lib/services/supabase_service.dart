import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/nshop_models.dart';

/// Supabase client & database sync service.
///
/// Configured with the `nshop` Supabase project by default, and can be
/// overridden via `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`.
class NShopSupabaseService {
  NShopSupabaseService._();

  static const String _supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://kgtsohojjvfnvckblowp.supabase.co',
  );
  static const String _supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_xBAoKCHVl39yNZGk9V58Gw_wS5Gby5F',
  );
  static const String _googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );

  static bool _initialized = false;

  static bool get isConfigured =>
      _supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty;

  static bool get isReady => _initialized && isConfigured;

  static SupabaseClient? get client =>
      isReady ? Supabase.instance.client : null;

  static User? get currentUser => client?.auth.currentUser;

  static Stream<AuthState>? get authStateChanges =>
      client?.auth.onAuthStateChange;

  static Future<void> initialize() async {
    if (!isConfigured || _initialized) return;
    try {
      await Supabase.initialize(
        url: _supabaseUrl,
        publishableKey: _supabaseAnonKey,
      );
      _initialized = true;
    } catch (e) {
      debugPrint('Supabase initialization skipped: $e');
    }
  }

  static Future<String?> signUpWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final c = client;
    if (c == null) return null;
    try {
      final res = await c.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );
      final uid = res.user?.id;
      if (uid != null) {
        await c.from('profiles').upsert({
          'id': uid,
          'full_name': name,
          'email': email,
          'tier': 'TIER 1',
        });
      }
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final c = client;
    if (c == null) return null;
    try {
      await c.auth.signInWithPassword(email: email, password: password);
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<String?> signInWithGoogle() async {
    final c = client;
    if (c == null) return null;
    try {
      // On mobile (Android/iOS), use native in-app Google Sign-In when
      // GOOGLE_WEB_CLIENT_ID is configured; otherwise fall back to OAuth.
      if (!kIsWeb && _googleWebClientId.isNotEmpty) {
        final googleSignIn = GoogleSignIn(serverClientId: _googleWebClientId);
        final googleUser = await googleSignIn.signIn();
        if (googleUser == null) return 'Google sign-in cancelled.';
        final googleAuth = await googleUser.authentication;
        final idToken = googleAuth.idToken;
        if (idToken == null) {
          return 'Missing Google ID token. Check GOOGLE_WEB_CLIENT_ID.';
        }
        await c.auth.signInWithIdToken(
          provider: OAuthProvider.google,
          idToken: idToken,
          accessToken: googleAuth.accessToken,
        );
        return null;
      }

      await c.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: kIsWeb
            ? '${Uri.base.origin}/'
            : 'io.supabase.nshoping://login-callback/',
      );
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  static Future<void> signOut() async {
    final c = client;
    if (c == null) return;
    try {
      await c.auth.signOut();
    } catch (e) {
      debugPrint('Supabase signOut error: $e');
    }
  }

  static Future<Map<String, dynamic>?> ensureAndFetchProfile(User user) async {
    final c = client;
    if (c == null) return null;
    try {
      final meta = user.userMetadata ?? const <String, dynamic>{};
      final name = (meta['full_name'] as String?) ??
          (meta['name'] as String?) ??
          (user.email?.split('@').first ?? 'NShop Member');
      final email = user.email ?? '';

      final existing = await c
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (existing != null) return existing;

      final inserted = await c
          .from('profiles')
          .upsert({
            'id': user.id,
            'full_name': name,
            'email': email,
            'tier': 'TIER 1',
          })
          .select()
          .single();
      return inserted;
    } catch (e) {
      debugPrint('Supabase profile fetch error: $e');
      return null;
    }
  }

  static Future<List<String>> fetchWishlistProductIds() async {
    final c = client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return const [];
    try {
      final rows = await c
          .from('wishlists')
          .select('product_id')
          .eq('user_id', uid);
      return rows
          .map<String>((r) => r['product_id'] as String)
          .toList();
    } catch (e) {
      debugPrint('Supabase wishlist fetch error: $e');
      return const [];
    }
  }

  static Future<void> syncWishlist({
    required String productId,
    required bool liked,
  }) async {
    final c = client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return;
    try {
      if (liked) {
        await c.from('wishlists').upsert(
          {
            'user_id': uid,
            'product_id': productId,
          },
          onConflict: 'user_id,product_id',
        );
      } else {
        await c
            .from('wishlists')
            .delete()
            .eq('user_id', uid)
            .eq('product_id', productId);
      }
    } catch (e) {
      debugPrint('Supabase wishlist sync error: $e');
    }
  }

  static Future<void> syncOrder({
    required String orderNumber,
    required String statusLabel,
    required String etaLabel,
    required double total,
    required String productName,
    required String variantLabel,
    required String imageAsset,
    required String productId,
    String paymentMethod = 'Razorpay',
    String transactionId = '',
    String customerName = '',
    String customerEmail = '',
    String phoneNumber = '',
    String shippingAddress = '',
  }) async {
    final c = client;
    if (c == null) return;
    final uid = c.auth.currentUser?.id;
    try {
      await c.from('orders').insert({
        'user_id': ?uid,
        'order_number': orderNumber,
        'status_label': statusLabel,
        'eta_label': etaLabel,
        'total': total,
        'product_name': productName,
        'variant_label': variantLabel,
        'image_asset': imageAsset,
        'product_id': productId,
        'is_active': true,
        'payment_method': paymentMethod,
        'transaction_id': transactionId,
        'customer_name': customerName,
        'customer_email': customerEmail.trim().toLowerCase(),
        'phone_number': phoneNumber,
        'shipping_address': shippingAddress,
      });
    } catch (e) {
      debugPrint('Supabase order sync error: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchUserOrders({
    String? userId,
    String? email,
  }) async {
    final c = client;
    if (c == null) return const [];
    try {
      final cleanEmail = email?.trim().toLowerCase() ?? '';
      if (userId != null && cleanEmail.isNotEmpty) {
        final rows = await c
            .from('orders')
            .select()
            .or('user_id.eq.$userId,customer_email.eq.$cleanEmail')
            .order('created_at', ascending: false);
        return (rows as List).cast<Map<String, dynamic>>();
      } else if (userId != null) {
        final rows = await c
            .from('orders')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false);
        return (rows as List).cast<Map<String, dynamic>>();
      } else if (cleanEmail.isNotEmpty) {
        final rows = await c
            .from('orders')
            .select()
            .eq('customer_email', cleanEmail)
            .order('created_at', ascending: false);
        return (rows as List).cast<Map<String, dynamic>>();
      }
      return const [];
    } catch (e) {
      debugPrint('Supabase fetchUserOrders error: $e');
      return const [];
    }
  }

  static Future<void> syncProfile({
    required String fullName,
    required String phoneNumber,
    required String shippingAddress,
    required String city,
    required String paymentSummary,
    required double walletBalance,
  }) async {
    final c = client;
    final uid = c?.auth.currentUser?.id;
    if (c == null || uid == null) return;
    try {
      await c.from('profiles').update({
        'full_name': fullName,
        'phone_number': phoneNumber,
        'shipping_address': shippingAddress,
        'city': city,
        'payment_summary': paymentSummary,
        'wallet_balance': walletBalance,
      }).eq('id', uid);
    } catch (e) {
      debugPrint('Supabase profile sync error: $e');
    }
  }

  /// Sends an order confirmation or delivery email via the
  /// `send-order-confirmation` Supabase Edge Function (backed by Resend).
  static Future<String?> sendOrderConfirmationEmail({
    required String to,
    required String customerName,
    required String orderNumber,
    required String productName,
    required String variantLabel,
    required double total,
    required String etaLabel,
    required String shippingAddress,
    String customerPhone = '',
    String imageUrl = '',
    double discount = 0,
    String couponCode = '',
    String paymentMethod = 'Razorpay',
    String transactionId = '',
    String status = 'CONFIRMED',
  }) async {
    final c = client;
    if (c == null) return 'Supabase is not initialized.';
    try {
      final res = await c.functions.invoke(
        'send-order-confirmation',
        body: {
          'to': to,
          'customerName': customerName,
          'customerPhone': customerPhone,
          'orderNumber': orderNumber,
          'productName': productName,
          'variantLabel': variantLabel,
          'imageUrl': imageUrl,
          'total': total,
          'discount': discount,
          'couponCode': couponCode,
          'etaLabel': etaLabel,
          'shippingAddress': shippingAddress,
          'paymentMethod': paymentMethod,
          'transactionId': transactionId,
          'status': status,
        },
      );
      if (res.status >= 400) {
        return 'Email service returned ${res.status}: ${res.data}';
      }
      return null;
    } catch (e) {
      debugPrint('Order confirmation email error: $e');
      return e.toString();
    }
  }

  /// Sends a 6-digit email verification code via the `send-verification-email`
  /// Supabase Edge Function (backed by Resend).
  static Future<String?> sendVerificationEmail({
    required String to,
    required String customerName,
    required String code,
  }) async {
    final c = client;
    if (c == null) return 'Supabase is not initialized.';
    try {
      final res = await c.functions.invoke(
        'send-verification-email',
        body: {
          'to': to,
          'customerName': customerName,
          'code': code,
        },
      );
      if (res.status >= 400) {
        return 'Email service returned ${res.status}: ${res.data}';
      }
      return null;
    } catch (e) {
      debugPrint('Verification email error: $e');
      return e.toString();
    }
  }

  /// Creates a Razorpay order via the `create-razorpay-order` Supabase Edge Function.
  static Future<({String? orderId, int? amountPaise, String? keyId, String? error})>
      createRazorpayOrder({
    required double amountInr,
    String? receipt,
  }) async {
    final c = client;
    if (c == null) {
      return (
        orderId: null,
        amountPaise: null,
        keyId: null,
        error: 'Supabase is not initialized.',
      );
    }
    try {
      final res = await c.functions.invoke(
        'create-razorpay-order',
        body: {
          'amountInr': amountInr,
          'receipt': ?receipt,
        },
      );
      if (res.status >= 400 || res.data is! Map) {
        return (
          orderId: null,
          amountPaise: null,
          keyId: null,
          error: 'Razorpay order error (${res.status}): ${res.data}',
        );
      }
      final map = Map<String, dynamic>.from(res.data as Map);
      return (
        orderId: map['orderId']?.toString(),
        amountPaise: (map['amount'] as num?)?.toInt(),
        keyId: map['keyId']?.toString(),
        error: null,
      );
    } catch (e) {
      debugPrint('Razorpay order creation error: $e');
      return (
        orderId: null,
        amountPaise: null,
        keyId: null,
        error: e.toString(),
      );
    }
  }

  static Future<List<Map<String, dynamic>>> fetchProducts() async {
    final c = client;
    if (c == null) return const [];
    try {
      final rows = await c.from('products').select();
      return (rows as List).cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Supabase fetchProducts error: $e');
      return const [];
    }
  }

  static Future<void> updateProductPriceInDb({
    required String id,
    required double price,
    required String stockLabel,
  }) async {
    final c = client;
    if (c == null) return;
    try {
      await c
          .from('products')
          .update({'price': price, 'stock_label': stockLabel})
          .eq('id', id);
    } catch (e) {
      debugPrint('Supabase updateProductPriceInDb error: $e');
    }
  }

  static Future<void> upsertProductInDb(Product p) async {
    final c = client;
    if (c == null) return;
    try {
      await c.from('products').upsert({
        'id': p.id,
        'sku': p.sku,
        'name': p.name,
        'subtitle': p.subtitle,
        'category': p.category.key,
        'default_colorway': p.defaultColorway,
        'price': p.price,
        'rating': p.rating,
        'review_count': p.reviewCount,
        'image_asset': p.imageAsset,
        'stock_label': p.stockLabel,
        'is_low_stock': p.isLowStock,
        'sizes': p.sizes,
        'materials_description': p.materialsDescription,
        'shipping_description': p.shippingDescription,
      });
    } catch (e) {
      debugPrint('Supabase upsertProductInDb error: $e');
    }
  }

  static Future<void> deleteProductInDb(String id) async {
    final c = client;
    if (c == null) return;
    try {
      await c.from('products').delete().eq('id', id);
    } catch (e) {
      debugPrint('Supabase deleteProductInDb error: $e');
    }
  }

  static Future<Map<String, double>> fetchCoupons() async {
    final c = client;
    if (c == null) return const {};
    try {
      final rows =
          await c.from('coupons').select().eq('active', true) as List;
      final out = <String, double>{};
      for (final row in rows) {
        final code = (row['code'] as String?)?.toUpperCase();
        final rate = (row['discount_rate'] as num?)?.toDouble();
        if (code != null && rate != null && rate > 0) {
          out[code] = rate;
        }
      }
      return out;
    } catch (e) {
      debugPrint('Supabase fetchCoupons error: $e');
      return const {};
    }
  }

  static Future<void> upsertCoupon(String code, double rate) async {
    final c = client;
    if (c == null) return;
    try {
      await c.from('coupons').upsert({
        'code': code.toUpperCase(),
        'discount_rate': rate,
        'active': true,
      });
    } catch (e) {
      debugPrint('Supabase upsertCoupon error: $e');
    }
  }

  static Future<void> deleteCoupon(String code) async {
    final c = client;
    if (c == null) return;
    try {
      await c.from('coupons').delete().eq('code', code.toUpperCase());
    } catch (e) {
      debugPrint('Supabase deleteCoupon error: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchAllProfiles() async {
    final c = client;
    if (c == null) return const [];
    try {
      final rows = await c
          .from('profiles')
          .select()
          .order('created_at', ascending: false);
      return (rows as List).cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Supabase fetchAllProfiles error: $e');
      return const [];
    }
  }

  static Future<void> updateOrderStatusInDb({
    required String orderNumber,
    required String statusLabel,
    required String etaLabel,
    required bool isActive,
  }) async {
    final c = client;
    if (c == null) return;
    try {
      await c.from('orders').update({
        'status_label': statusLabel,
        'eta_label': etaLabel,
        'is_active': isActive,
      }).eq('order_number', orderNumber);
    } catch (e) {
      debugPrint('Supabase updateOrderStatusInDb error: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchAllOrders() async {
    final c = client;
    if (c == null) return const [];
    try {
      final rows = await c
          .from('orders')
          .select()
          .order('created_at', ascending: false);
      return (rows as List).cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Supabase fetchAllOrders error: $e');
      return const [];
    }
  }

  static Future<void> logActivity({
    required String userName,
    required String userEmail,
    required String eventType,
    String details = '',
  }) async {
    final c = client;
    if (c == null) return;
    try {
      await c.from('user_activity_logs').insert({
        'user_name': userName,
        'user_email': userEmail,
        'event_type': eventType,
        'details': details,
      });
    } catch (e) {
      debugPrint('Supabase logActivity error: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchActivityLogs() async {
    final c = client;
    if (c == null) return const [];
    try {
      final rows = await c
          .from('user_activity_logs')
          .select()
          .order('created_at', ascending: false)
          .limit(50);
      return (rows as List).cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('Supabase fetchActivityLogs error: $e');
      return const [];
    }
  }
}
