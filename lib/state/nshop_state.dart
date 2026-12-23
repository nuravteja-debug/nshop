import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/nshop_models.dart';
import '../services/notification_service.dart';
import '../services/supabase_service.dart';
import '../theme/nshop_theme.dart';

class _UserAccount {
  _UserAccount({
    required this.name,
    required this.email,
    required this.password,
    required this.tier,
  });

  String name;
  final String email;
  String password;
  final String tier;
  String phone = '';
  String shippingAddress = '';
  String shortAddress = '';
  String city = '';
  String paymentSummary = 'Apple Pay ·••• 4242';
  double walletBalance = 0.0;
  bool profileCompleted = false;
  List<OrderRecord> orders = [];
  Set<String> wishlistIds = {};
  List<BagItem> bagItems = [];
  List<AppNotification> notifications = [];
}

class NShopState extends ChangeNotifier {
  static const String brandName = 'NShop Horology';
  static const String adminEmail = 'admin@nshop.studio';
  static const String adminPassword = 'NShop@2026';

  bool isAdmin = false;
  String razorpayKeyId = '';

  NShopState() {
    _authSub = NShopSupabaseService.authStateChanges?.listen(_handleAuthChange);
    final current = NShopSupabaseService.currentUser;
    if (current != null) {
      isSignedIn = true;
      profileCompleted = true;
      _hydrateFromSupabaseUser(current, isInitialSession: true);
    }
    if (NShopSupabaseService.isReady) {
      _syncCatalogFromSupabase();
    }
  }

  Future<void> _syncCatalogFromSupabase() async {
    final rows = await NShopSupabaseService.fetchProducts();
    if (rows.isNotEmpty) {
      for (final row in rows) {
        final id = row['id'] as String?;
        final priceNum = row['price'] as num?;
        if (id == null || priceNum == null) continue;
        final priceVal = priceNum.toDouble();
        final stock = (row['stock_label'] as String?) ?? 'IN STOCK';
        final existingIdx = products.indexWhere((p) => p.id == id);
        if (existingIdx != -1) {
          final old = products[existingIdx];
          products[existingIdx] = Product(
            id: old.id,
            sku: old.sku,
            name: (row['name'] as String?) ?? old.name,
            subtitle: (row['subtitle'] as String?) ?? old.subtitle,
            category: old.category,
            defaultColorway: old.defaultColorway,
            price: priceVal,
            rating: old.rating,
            reviewCount: old.reviewCount,
            imageAsset: old.imageAsset,
            stockLabel: stock,
            isLowStock: stock.contains('LOW') || stock.contains('LIMITED'),
            colorways: old.colorways,
            sizes: old.sizes,
            materialsDescription: old.materialsDescription,
            shippingDescription: old.shippingDescription,
          );
        } else {
          final catKey = (row['category'] as String?) ?? 'automatic';
          final cat = ProductCategory.values.firstWhere(
            (c) => c.key == catKey,
            orElse: () => ProductCategory.automatic,
          );
          final sizesRaw = row['sizes'];
          final sizes = sizesRaw is List
              ? sizesRaw.map((e) => e.toString()).toList()
              : ['40mm'];
          products.add(
            Product(
              id: id,
              sku: (row['sku'] as String?) ?? 'NH-ED1',
              name: (row['name'] as String?) ?? 'NShop Watch',
              subtitle: (row['subtitle'] as String?) ?? 'Edition 01 timepiece',
              category: cat,
              defaultColorway:
                  (row['default_colorway'] as String?) ?? 'Brushed Steel',
              price: priceVal,
              rating: ((row['rating'] as num?) ?? 5.0).toDouble(),
              reviewCount: ((row['review_count'] as num?) ?? 1).toInt(),
              imageAsset: (row['image_asset'] as String?) ??
                  'assets/images/watch_01_chrono38.png',
              stockLabel: stock,
              isLowStock: (row['is_low_stock'] as bool?) ?? false,
              colorways: const [
                ColorwayOption(
                    name: 'Brushed Steel', color: NShopColors.primary),
              ],
              sizes: sizes.isEmpty ? ['40mm'] : sizes,
              materialsDescription:
                  (row['materials_description'] as String?) ?? '',
              shippingDescription:
                  (row['shipping_description'] as String?) ??
                      'Insured 2-day express courier.',
            ),
          );
        }
      }
      notifyListeners();
    }

    final dbCoupons = await NShopSupabaseService.fetchCoupons();
    if (dbCoupons.isNotEmpty) {
      couponCodes.addAll(dbCoupons);
      notifyListeners();
    }
  }

  StreamSubscription<AuthState>? _authSub;
  final Map<String, _UserAccount> _accounts = {};

  final List<Product> products = [
    const Product(
      id: 'chrono-38',
      sku: 'NH-CHR-01',
      name: 'Chrono 38',
      subtitle: '38mm brushed steel field chronograph',
      category: ProductCategory.chronograph,
      defaultColorway: 'Brushed Steel',
      price: 32000,
      rating: 4.9,
      reviewCount: 142,
      imageAsset: 'assets/images/watch_01_chrono38.png',
      stockLabel: 'IN STOCK',
      isLowStock: false,
      colorways: [
        ColorwayOption(name: 'Brushed Steel', color: NShopColors.outline),
        ColorwayOption(name: 'Forest Dial', color: NShopColors.primary),
        ColorwayOption(name: 'Obsidian Ink', color: NShopColors.onSurface),
      ],
      sizes: ['38mm', '40mm'],
      materialsDescription:
          '316L brushed stainless steel case, anti-reflective sapphire crystal, and Swiss-regulated quartz chronograph.',
      shippingDescription:
          'Insured 2-day express courier with signature delivery and 30-day studio returns.',
    ),
    const Product(
      id: 'meridian-40',
      sku: 'NH-AUT-02',
      name: 'Meridian 40',
      subtitle: '40mm automatic GMT exhibition caseback',
      category: ProductCategory.automatic,
      defaultColorway: 'Forest Dial',
      price: 48000,
      rating: 4.9,
      reviewCount: 98,
      imageAsset: 'assets/images/watch_02_meridian40.png',
      stockLabel: 'IN STOCK',
      isLowStock: false,
      colorways: [
        ColorwayOption(name: 'Forest Dial', color: NShopColors.primary),
        ColorwayOption(name: 'Brushed Steel', color: NShopColors.outline),
      ],
      sizes: ['40mm', '42mm'],
      materialsDescription:
          'Miyota 9075 true-GMT automatic caliber with 42-hour power reserve and sapphire exhibition caseback.',
      shippingDescription:
          'Insured 2-day express courier with signature delivery.',
    ),
    const Product(
      id: 'apex-field-36',
      sku: 'NH-FLD-03',
      name: 'Apex Field 36',
      subtitle: '36mm bead-blasted titanium field watch',
      category: ProductCategory.field,
      defaultColorway: 'Titanium Matte',
      price: 26500,
      rating: 4.8,
      reviewCount: 114,
      imageAsset: 'assets/images/watch_03_apex36.png',
      stockLabel: 'IN STOCK',
      isLowStock: false,
      colorways: [
        ColorwayOption(name: 'Titanium Matte', color: NShopColors.outlineVariant),
        ColorwayOption(name: 'Obsidian Ink', color: NShopColors.onSurface),
      ],
      sizes: ['36mm', '38mm'],
      materialsDescription:
          'Grade 2 bead-blasted titanium case, Super-LumiNova BGW9 indices, and 100m water resistance.',
      shippingDescription: 'Complimentary 2-day express courier.',
    ),
    const Product(
      id: 'solstice-dress',
      sku: 'NH-DRS-04',
      name: 'Solstice 37',
      subtitle: '37mm ultra-thin dress timepiece',
      category: ProductCategory.dress,
      defaultColorway: 'Warm Cream',
      price: 39000,
      rating: 4.9,
      reviewCount: 76,
      imageAsset: 'assets/images/watch_04_solstice37.png',
      stockLabel: 'LOW STOCK · 37MM',
      isLowStock: true,
      colorways: [
        ColorwayOption(name: 'Warm Cream', color: NShopColors.surfaceDim),
        ColorwayOption(name: 'Burnt Terracotta', color: NShopColors.secondary),
      ],
      sizes: ['37mm', '39mm'],
      materialsDescription:
          '7.2mm slim profile steel case, Italian calfskin strap, and domed sapphire crystal.',
      shippingDescription:
          'Insured 2-day express courier with collector presentation box.',
    ),
    const Product(
      id: 'atelier-chrono',
      sku: 'NH-CHR-05',
      name: 'Atelier Chrono',
      subtitle: '39mm bicompax tachymeter chronograph',
      category: ProductCategory.chronograph,
      defaultColorway: 'Obsidian Dial',
      price: 45000,
      rating: 4.9,
      reviewCount: 64,
      imageAsset: 'assets/images/watch_05_atelier.png',
      stockLabel: 'IN STOCK',
      isLowStock: false,
      colorways: [
        ColorwayOption(name: 'Obsidian Dial', color: NShopColors.onSurface),
        ColorwayOption(name: 'Brushed Steel', color: NShopColors.outline),
      ],
      sizes: ['39mm', '41mm'],
      materialsDescription:
          'Column-wheel meca-quartz chronograph with recessed sub-dials and solid 316L steel bracelet.',
      shippingDescription: 'Insured 2-day express courier with signature delivery.',
    ),
    const Product(
      id: 'valencia-auto',
      sku: 'NH-AUT-06',
      name: 'Valencia Auto',
      subtitle: '39mm textured dial automatic',
      category: ProductCategory.automatic,
      defaultColorway: 'Emerald Sunburst',
      price: 52000,
      rating: 5.0,
      reviewCount: 53,
      imageAsset: 'assets/images/watch_06_valencia.png',
      stockLabel: 'LIMITED · 50 PCS',
      isLowStock: true,
      colorways: [
        ColorwayOption(name: 'Emerald Sunburst', color: NShopColors.primary),
        ColorwayOption(name: 'Terracotta', color: NShopColors.secondary),
      ],
      sizes: ['39mm'],
      materialsDescription:
          '28,800 vph automatic caliber, sunburst emerald dial, and quick-release steel links.',
      shippingDescription:
          'Insured 2-day express courier with collector presentation box.',
    ),
    const Product(
      id: 'scout-gmt-38',
      sku: 'NH-FLD-07',
      name: 'Scout 38',
      subtitle: '38mm 24-hour bezel expedition watch',
      category: ProductCategory.field,
      defaultColorway: 'Slate Steel',
      price: 31000,
      rating: 4.8,
      reviewCount: 89,
      imageAsset: 'assets/images/watch_07_scout38.png',
      stockLabel: 'IN STOCK',
      isLowStock: false,
      colorways: [
        ColorwayOption(name: 'Slate Steel', color: NShopColors.outline),
        ColorwayOption(name: 'Forest Dial', color: NShopColors.primaryContainer),
      ],
      sizes: ['38mm', '40mm'],
      materialsDescription:
          'Screw-down crown, 200m water resistance, and woven nylon + steel bracelet kit.',
      shippingDescription: 'Complimentary 2-day express courier.',
    ),
    const Product(
      id: 'monolith-36',
      sku: 'NH-DRS-08',
      name: 'Monolith 36',
      subtitle: '36mm integrated bracelet dress watch',
      category: ProductCategory.dress,
      defaultColorway: 'Satin Silver',
      price: 41000,
      rating: 4.9,
      reviewCount: 47,
      imageAsset: 'assets/images/watch_08_monolith36.png',
      stockLabel: 'IN STOCK',
      isLowStock: false,
      colorways: [
        ColorwayOption(name: 'Satin Silver', color: NShopColors.surfaceDim),
        ColorwayOption(name: 'Obsidian Ink', color: NShopColors.onSurface),
      ],
      sizes: ['36mm', '38mm'],
      materialsDescription:
          'Chamfered integrated steel bracelet, applied baton markers, and hidden butterfly clasp.',
      shippingDescription:
          'Insured 2-day express courier with collector presentation box.',
    ),
    const Product(
      id: 'nordic-chrono',
      sku: 'NH-CHR-09',
      name: 'Nordic 41',
      subtitle: '41mm panda dial racing chronograph',
      category: ProductCategory.chronograph,
      defaultColorway: 'Cream / Ink',
      price: 43500,
      rating: 4.9,
      reviewCount: 71,
      imageAsset: 'assets/images/watch_09_nordic41.png',
      stockLabel: 'IN STOCK',
      isLowStock: false,
      colorways: [
        ColorwayOption(name: 'Cream / Ink', color: NShopColors.surfaceDim),
        ColorwayOption(name: 'Terracotta Accent', color: NShopColors.secondary),
      ],
      sizes: ['41mm'],
      materialsDescription:
          'High-contrast cream panda dial with terracotta sweep hand and perforated leather strap.',
      shippingDescription: 'Insured 2-day express courier with signature delivery.',
    ),
    const Product(
      id: 'horizon-auto',
      sku: 'NH-AUT-10',
      name: 'Horizon 40',
      subtitle: '40mm power-reserve automatic',
      category: ProductCategory.automatic,
      defaultColorway: 'Brushed Steel',
      price: 56000,
      rating: 5.0,
      reviewCount: 39,
      imageAsset: 'assets/images/watch_10_horizon40.png',
      stockLabel: 'EDITION 01',
      isLowStock: false,
      colorways: [
        ColorwayOption(name: 'Brushed Steel', color: NShopColors.outline),
        ColorwayOption(name: 'Forest Dial', color: NShopColors.primary),
      ],
      sizes: ['40mm', '42mm'],
      materialsDescription:
          '48-hour power reserve indicator, thermally blued steel hands, and double-domed sapphire.',
      shippingDescription:
          'Insured 2-day express courier with collector presentation box.',
    ),
  ];

  // Wishlist starts empty for real user selections
  final Set<String> _wishlistIds = {};

  final List<BagItem> _bagItems = [];
  bool _promoApplied = false;
  String _promoCode = '';
  double _promoRate = 0.0;
  int _nextOrderSeq = 1001;

  final List<OrderRecord> _orders = [];

  final List<AppNotification> notifications = [];

  // Settings toggles
  bool dropEarlyAccess = true;
  bool orderSmsUpdates = true;
  bool restockAlerts = false;
  bool faceIdSignIn = true;
  bool pushNotificationsEnabled = NShopNotificationService.permissionGranted;

  // User profile & wallet (populated from real login / profile setup)
  bool isSignedIn = false;
  bool profileCompleted = false;
  String userName = '';
  String userEmail = '';
  String phoneNumber = '';
  String userTier = 'MEMBER';
  String shippingAddress = '';
  String city = '';
  String shortAddress = 'Not set';
  String paymentSummary = 'Not set';
  double walletBalance = 0.00;

  // Shell navigation index (0: Home, 1: Drops, 2: Saved, 3: Settings)
  int currentTabIndex = 0;

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  final Map<String, double> couponCodes = {};

  void _handleAuthChange(AuthState authState) {
    final user = authState.session?.user;
    if (user != null &&
        (authState.event == AuthChangeEvent.signedIn ||
            authState.event == AuthChangeEvent.initialSession)) {
      _hydrateFromSupabaseUser(
        user,
        isInitialSession: authState.event == AuthChangeEvent.initialSession,
      );
    } else if (authState.event == AuthChangeEvent.signedOut) {
      isSignedIn = false;
      profileCompleted = false;
      notifyListeners();
    }
  }

  Future<void> _hydrateFromSupabaseUser(
    User user, {
    bool isInitialSession = false,
  }) async {
    final meta = user.userMetadata ?? const <String, dynamic>{};
    userEmail = user.email ?? userEmail;
    userName = (meta['full_name'] as String?) ??
        (meta['name'] as String?) ??
        userEmail.split('@').first;
    if (isInitialSession) {
      profileCompleted = true;
    }

    final profile = await NShopSupabaseService.ensureAndFetchProfile(user);
    if (profile != null) {
      userName = (profile['full_name'] as String?) ?? userName;
      userEmail = (profile['email'] as String?) ?? userEmail;
      userTier = (profile['tier'] as String?) ?? userTier;
      final pn = (profile['phone_number'] as String?) ?? '';
      if (pn.isNotEmpty) {
        phoneNumber = pn;
        profileCompleted = true;
      }
      final c = (profile['city'] as String?) ?? '';
      if (c.isNotEmpty) city = c;
      final addr = (profile['shipping_address'] as String?) ?? '';
      if (addr.isNotEmpty) {
        shippingAddress = addr;
        profileCompleted = true;
      }
      paymentSummary =
          (profile['payment_summary'] as String?) ?? paymentSummary;
      final wb = profile['wallet_balance'];
      if (wb is num) walletBalance = wb.toDouble();
    }

    final savedIds = await NShopSupabaseService.fetchWishlistProductIds();
    if (savedIds.isNotEmpty) {
      _wishlistIds
        ..clear()
        ..addAll(savedIds);
    }

    final userDbOrders = await NShopSupabaseService.fetchUserOrders(
      userId: user.id,
      email: userEmail,
    );
    for (final row in userDbOrders) {
      final orderNum = row['order_number'] as String?;
      if (orderNum == null) continue;
      final already = _orders.any((o) => o.orderNumber == orderNum);
      if (!already) {
        final st = (row['status_label'] as String?) ?? 'CONFIRMED';
        _orders.add(
          OrderRecord(
            orderNumber: orderNum,
            statusLabel: st,
            etaLabel: (row['eta_label'] as String?) ?? 'Arriving in 2 Days',
            total: ((row['total'] as num?) ?? 0).toDouble(),
            productName: (row['product_name'] as String?) ?? 'NShop Watch',
            variantLabel: (row['variant_label'] as String?) ?? '',
            imageAsset: (row['image_asset'] as String?) ??
                'assets/images/watch_01_chrono38.png',
            productId: (row['product_id'] as String?) ?? 'chrono-38',
            isActive: (row['is_active'] as bool?) ??
                (st != 'DELIVERED' && st != 'CANCELLED'),
            paymentMethod: (row['payment_method'] as String?) ?? 'Razorpay',
            transactionId: (row['transaction_id'] as String?) ?? '',
            timeline: _buildTimelineForStatus(st),
          ),
        );
      }
    }

    final emailKey = userEmail.trim().toLowerCase();
    if (emailKey.isNotEmpty) {
      final acc = _accounts.putIfAbsent(
        emailKey,
        () => _UserAccount(
          name: userName,
          email: emailKey,
          password: '',
          tier: userTier,
        ),
      );
      acc.name = userName;
      acc.phone = phoneNumber;
      acc.shippingAddress = shippingAddress;
      acc.city = city;
      acc.profileCompleted = profileCompleted;
      final alreadyLogged = loginHistory.any((l) =>
          l.email.toLowerCase() == emailKey &&
          l.method == (isInitialSession ? 'Session Refresh' : 'Google / OAuth'));
      if (!alreadyLogged) {
        _recordLogin(
          name: userName,
          email: emailKey,
          method: isInitialSession ? 'Session Refresh' : 'Google / OAuth',
        );
      }
    }

    isSignedIn = true;
    notifyListeners();
  }

  List<BagItem> get bagItems => List.unmodifiable(_bagItems);
  List<OrderRecord> get orders => List.unmodifiable(_orders);
  bool get promoApplied => _promoApplied;
  String get promoCode => _promoCode;

  int get bagCount => _bagItems.fold<int>(0, (sum, item) => sum + item.quantity);

  double get bagSubtotal =>
      _bagItems.fold<double>(0, (sum, item) => sum + item.lineTotal);

  double get bagDiscount => _promoApplied ? bagSubtotal * _promoRate : 0.0;

  double get bagTotal => (bagSubtotal - bagDiscount).clamp(0, double.infinity);

  double get freeShippingThreshold => 15000.0;
  bool get hasFreeShipping =>
      bagSubtotal >= freeShippingThreshold || bagSubtotal == 0;

  int get unreadNotificationCount =>
      notifications.where((n) => !n.isRead).length;

  List<Product> get wishlistProducts =>
      products.where((p) => _wishlistIds.contains(p.id)).toList();

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  Product? getById(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Validates new account inputs before sending email verification.
  String? validateNewAccount({
    required String name,
    required String email,
    required String password,
  }) {
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();
    if (cleanName.isEmpty) return 'Please enter your full name.';
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      return 'Please enter a valid email address.';
    }
    if (password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (_accounts.containsKey(cleanEmail)) {
      return 'An account with this email already exists. Try signing in.';
    }
    return null;
  }

  /// Validates and creates a new account, signing the user in immediately.
  String? createAccount({
    required String name,
    required String email,
    required String password,
  }) {
    final err = validateNewAccount(
      name: name,
      email: email,
      password: password,
    );
    if (err != null) return err;
    final cleanName = name.trim();
    final cleanEmail = email.trim().toLowerCase();

    final account = _UserAccount(
      name: cleanName,
      email: cleanEmail,
      password: password,
      tier: 'TIER 1',
    );
    _accounts[cleanEmail] = account;
    userName = account.name;
    userEmail = account.email;
    userTier = account.tier;
    isSignedIn = true;
    profileCompleted = false;
    currentTabIndex = 0;

    notifications.insert(
      0,
      AppNotification(
        id: 'welcome-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Welcome to $brandName, $cleanName',
        body: 'Your member account is active. Use WELCOME15 for 15% off.',
        timeAgo: 'Just now',
        icon: Icons.verified_outlined,
        tone: NotificationTone.primary,
      ),
    );
    NShopSupabaseService.signUpWithEmail(
      name: cleanName,
      email: cleanEmail,
      password: password,
    );
    _recordLogin(name: cleanName, email: cleanEmail, method: 'Email Sign-Up');
    _saveCurrentAccountSnapshot();
    notifyListeners();
    return null;
  }

  void _saveCurrentAccountSnapshot() {
    final key = userEmail.trim().toLowerCase();
    if (key.isEmpty) return;
    final account = _accounts[key];
    if (account == null) return;
    account.name = userName;
    account.phone = phoneNumber;
    account.shippingAddress = shippingAddress;
    account.shortAddress = shortAddress;
    account.city = city;
    account.paymentSummary = paymentSummary;
    account.walletBalance = walletBalance;
    account.profileCompleted = profileCompleted;
    account.orders = List<OrderRecord>.from(_orders);
    account.wishlistIds = Set<String>.from(_wishlistIds);
    account.bagItems = _bagItems
        .map((b) => BagItem(
              product: b.product,
              colorway: b.colorway,
              size: b.size,
              quantity: b.quantity,
            ))
        .toList();
    account.notifications = List<AppNotification>.from(notifications);
  }

  void _restoreAccountSnapshot(_UserAccount account) {
    userName = account.name;
    userEmail = account.email;
    userTier = account.tier;
    phoneNumber = account.phone;
    shippingAddress = account.shippingAddress;
    shortAddress = account.shortAddress;
    city = account.city;
    paymentSummary = account.paymentSummary;
    walletBalance = account.walletBalance;
    profileCompleted = account.profileCompleted;
    _orders
      ..clear()
      ..addAll(account.orders);
    _wishlistIds
      ..clear()
      ..addAll(account.wishlistIds);
    _bagItems
      ..clear()
      ..addAll(account.bagItems.map((b) => BagItem(
            product: b.product,
            colorway: b.colorway,
            size: b.size,
            quantity: b.quantity,
          )));
    notifications
      ..clear()
      ..addAll(account.notifications);
  }

  /// Validates credentials and signs the user in, restoring saved details & orders.
  String? signIn({
    required String email,
    required String password,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Please enter a valid email address.';
    }
    if (password.isEmpty) {
      return 'Please enter your password.';
    }
    final account = _accounts[cleanEmail];
    if (account == null) {
      return 'No account found for $cleanEmail. Switch to Create account.';
    }
    if (account.password != password) {
      return 'Incorrect password. Please try again.';
    }
    _restoreAccountSnapshot(account);
    isSignedIn = true;
    currentTabIndex = 0;
    _recordLogin(name: account.name, email: account.email, method: 'Email Sign-In');
    NShopSupabaseService.signInWithEmail(
      email: cleanEmail,
      password: password,
    );
    notifyListeners();
    return null;
  }

  /// Cross-device sign-in: checks local memory first, then Supabase Auth + DB.
  Future<String?> signInAsync({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Please enter a valid email address.';
    }
    if (password.isEmpty) {
      return 'Please enter your password.';
    }
    final localAcc = _accounts[cleanEmail];
    if (localAcc != null) {
      return signIn(email: cleanEmail, password: password);
    }
    if (NShopSupabaseService.isReady) {
      final err = await NShopSupabaseService.signInWithEmail(
        email: cleanEmail,
        password: password,
      );
      if (err == null && NShopSupabaseService.currentUser != null) {
        await _hydrateFromSupabaseUser(NShopSupabaseService.currentUser!);
        profileCompleted = true;
        notifyListeners();
        return null;
      }
      if (err != null) return err;
    }
    return 'No account found for $cleanEmail. Switch to Create account.';
  }

  Future<String?> signInWithGoogle() async {
    if (NShopSupabaseService.isReady) {
      final err = await NShopSupabaseService.signInWithGoogle();
      if (err != null) return err;
      return null;
    }
    isSignedIn = true;
    profileCompleted = false;
    currentTabIndex = 0;
    notifyListeners();
    return null;
  }

  /// Saves post-login profile details (name, phone, address, city).
  void completeProfileDetails({
    required String name,
    required String phone,
    required String address,
    required String cityValue,
  }) {
    if (name.trim().isNotEmpty) userName = name.trim();
    if (phone.trim().isNotEmpty) phoneNumber = phone.trim();
    if (address.trim().isNotEmpty) {
      shippingAddress = address.trim();
      final parts = shippingAddress.split(',');
      shortAddress = parts.length >= 2
          ? '${parts[0].trim()}, ${parts[1].trim()}'
          : shippingAddress;
    }
    if (cityValue.trim().isNotEmpty) city = cityValue.trim();
    profileCompleted = true;
    _saveCurrentAccountSnapshot();

    NShopSupabaseService.syncProfile(
      fullName: userName,
      phoneNumber: phoneNumber,
      shippingAddress: shippingAddress,
      city: city,
      paymentSummary: paymentSummary,
      walletBalance: walletBalance,
    );
    notifyListeners();
  }

  String? resetPassword({
    required String email,
    required String newPassword,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    if (newPassword.length < 6) {
      return 'New password must be at least 6 characters.';
    }
    final account = _accounts[cleanEmail];
    if (account != null) {
      account.password = newPassword;
    } else {
      _accounts[cleanEmail] = _UserAccount(
        name: cleanEmail.split('@').first,
        email: cleanEmail,
        password: newPassword,
        tier: 'TIER 1',
      );
    }
    notifyListeners();
    return null;
  }

  void signOut() {
    if (userEmail.isNotEmpty) {
      _recordLogin(
        name: userName,
        email: userEmail,
        method: 'User Logout',
      );
    }
    _saveCurrentAccountSnapshot();
    isSignedIn = false;
    profileCompleted = false;
    userName = '';
    userEmail = '';
    phoneNumber = '';
    shippingAddress = '';
    shortAddress = '';
    city = '';
    _orders.clear();
    _wishlistIds.clear();
    _bagItems.clear();
    notifications.clear();
    currentTabIndex = 0;
    NShopSupabaseService.signOut();
    notifyListeners();
  }

  /// Signs into the Admin Catalog & Pricing Console.
  String? signInAsAdmin({
    required String email,
    required String password,
  }) {
    if (email.trim().toLowerCase() != adminEmail) {
      return 'Invalid admin email.';
    }
    if (password != adminPassword) {
      return 'Invalid admin password.';
    }
    isAdmin = true;
    _recordLogin(
      name: 'Admin Studio',
      email: adminEmail,
      method: 'Admin Login',
    );
    refreshAdminUsersFromSupabase();
    notifyListeners();
    return null;
  }

  final List<AdminOrderRecord> _supabaseAdminOrders = [];

  Future<void> refreshAdminUsersFromSupabase() async {
    final rows = await NShopSupabaseService.fetchAllProfiles();
    for (final row in rows) {
      final email = (row['email'] as String?)?.trim().toLowerCase() ?? '';
      if (email.isEmpty) continue;
      final acc = _accounts.putIfAbsent(
        email,
        () => _UserAccount(
          name: (row['full_name'] as String?) ?? email.split('@').first,
          email: email,
          password: '',
          tier: (row['tier'] as String?) ?? 'TIER 1',
        ),
      );
      acc.name = (row['full_name'] as String?) ?? acc.name;
      acc.phone = (row['phone_number'] as String?) ?? acc.phone;
      acc.city = (row['city'] as String?) ?? acc.city;
      acc.shippingAddress =
          (row['shipping_address'] as String?) ?? acc.shippingAddress;
      if (acc.phone.isNotEmpty || acc.shippingAddress.isNotEmpty) {
        acc.profileCompleted = true;
      }
    }

    final dbOrders = await NShopSupabaseService.fetchAllOrders();
    _supabaseAdminOrders.clear();
    for (final row in dbOrders) {
      final orderNum = row['order_number'] as String?;
      if (orderNum == null) continue;
      final custEmail =
          (row['customer_email'] as String?)?.trim().toLowerCase() ?? '';
      final custName = (row['customer_name'] as String?) ??
          (custEmail.isNotEmpty ? custEmail.split('@').first : 'Member');
      final custPhone = (row['phone_number'] as String?) ?? '';
      final custAddr = (row['shipping_address'] as String?) ?? '';
      final st = (row['status_label'] as String?) ?? 'CONFIRMED';
      final rec = OrderRecord(
        orderNumber: orderNum,
        statusLabel: st,
        etaLabel: (row['eta_label'] as String?) ?? 'Arriving in 2 Days',
        total: ((row['total'] as num?) ?? 0).toDouble(),
        productName: (row['product_name'] as String?) ?? 'NShop Watch',
        variantLabel: (row['variant_label'] as String?) ?? '',
        imageAsset: (row['image_asset'] as String?) ??
            'assets/images/watch_01_chrono38.png',
        productId: (row['product_id'] as String?) ?? 'chrono-38',
        isActive: (row['is_active'] as bool?) ??
            (st != 'DELIVERED' && st != 'CANCELLED'),
        paymentMethod: (row['payment_method'] as String?) ?? 'Razorpay',
        transactionId: (row['transaction_id'] as String?) ?? '',
        timeline: _buildTimelineForStatus(st),
      );
      _supabaseAdminOrders.add(
        AdminOrderRecord(
          order: rec,
          customerName: custName,
          customerEmail: custEmail,
          phone: custPhone,
          shippingAddress: custAddr,
        ),
      );
      if (custEmail.isNotEmpty) {
        final acc = _accounts.putIfAbsent(
          custEmail,
          () => _UserAccount(
            name: custName,
            email: custEmail,
            password: '',
            tier: 'TIER 1',
          ),
        );
        if (custPhone.isNotEmpty) acc.phone = custPhone;
        if (custAddr.isNotEmpty) acc.shippingAddress = custAddr;
        if (!acc.orders.any((o) => o.orderNumber == orderNum)) {
          acc.orders.add(rec);
        }
      }
    }

    final dbLogs = await NShopSupabaseService.fetchActivityLogs();
    if (dbLogs.isNotEmpty) {
      loginHistory.clear();
      for (final log in dbLogs) {
        final createdAt = (log['created_at'] as String?) ?? '';
        final timePart = createdAt.length >= 16
            ? createdAt.substring(11, 16)
            : 'Recent';
        final details = (log['details'] as String?) ?? '';
        final eventType = (log['event_type'] as String?) ?? 'Activity';
        loginHistory.add(
          AdminLoginEvent(
            name: (log['user_name'] as String?) ?? 'Member',
            email: (log['user_email'] as String?) ?? '',
            method: details.isNotEmpty && details != 'Session event'
                ? '$eventType · $details'
                : eventType,
            timestampLabel: timePart,
          ),
        );
      }
    }
    notifyListeners();
  }

  Future<bool> enablePushNotifications() async {
    final ok = await NShopNotificationService.requestPermission();
    pushNotificationsEnabled = ok;
    notifyListeners();
    return ok;
  }

  void signOutAdmin() {
    isAdmin = false;
    notifyListeners();
  }

  void updateShippingAddress({
    required String name,
    required String fullAddress,
    String? phone,
  }) {
    if (name.trim().isNotEmpty) userName = name.trim();
    if (phone != null && phone.trim().isNotEmpty) phoneNumber = phone.trim();
    if (fullAddress.trim().isNotEmpty) {
      shippingAddress = fullAddress.trim();
      final parts = shippingAddress.split(',');
      shortAddress = parts.length >= 2
          ? '${parts[0].trim()}, ${parts[1].trim()}'
          : shippingAddress;
    }
    NShopSupabaseService.syncProfile(
      fullName: userName,
      phoneNumber: phoneNumber,
      shippingAddress: shippingAddress,
      city: city,
      paymentSummary: paymentSummary,
      walletBalance: walletBalance,
    );
    notifyListeners();
  }

  void updatePaymentSummary(String summary) {
    paymentSummary = summary;
    NShopSupabaseService.syncProfile(
      fullName: userName,
      phoneNumber: phoneNumber,
      shippingAddress: shippingAddress,
      city: city,
      paymentSummary: paymentSummary,
      walletBalance: walletBalance,
    );
    notifyListeners();
  }

  void setTab(int index) {
    if (currentTabIndex == index) return;
    currentTabIndex = index;
    notifyListeners();
  }

  void toggleWishlist(String productId) {
    final bool liked;
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
      liked = false;
    } else {
      _wishlistIds.add(productId);
      liked = true;
    }
    NShopSupabaseService.syncWishlist(productId: productId, liked: liked);
    final prod = getById(productId);
    if (userEmail.isNotEmpty) {
      NShopSupabaseService.logActivity(
        userName: userName,
        userEmail: userEmail,
        eventType: liked ? 'Liked Watch' : 'Unliked Watch',
        details: prod?.name ?? productId,
      );
    }
    _saveCurrentAccountSnapshot();
    notifyListeners();
  }

  void clearWishlist() {
    _wishlistIds.clear();
    notifyListeners();
  }

  void addToBag(Product product, {String? colorway, String? size}) {
    final chosenColor = colorway ?? product.defaultColorway;
    final chosenSize = size ?? product.sizes.first;
    for (final item in _bagItems) {
      if (item.product.id == product.id &&
          item.colorway == chosenColor &&
          item.size == chosenSize) {
        item.quantity++;
        notifyListeners();
        return;
      }
    }
    _bagItems.add(
      BagItem(
        product: product,
        colorway: chosenColor,
        size: chosenSize,
      ),
    );
    notifyListeners();
  }

  void incrementQuantity(int index) {
    if (index < 0 || index >= _bagItems.length) return;
    _bagItems[index].quantity++;
    notifyListeners();
  }

  void decrementQuantity(int index) {
    if (index < 0 || index >= _bagItems.length) return;
    if (_bagItems[index].quantity > 1) {
      _bagItems[index].quantity--;
      notifyListeners();
    }
  }

  void removeBagItem(int index) {
    if (index < 0 || index >= _bagItems.length) return;
    _bagItems.removeAt(index);
    notifyListeners();
  }

  bool applyPromo(String code) {
    final normalized = code.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    final rate = couponCodes[normalized];
    if (rate != null) {
      _promoApplied = true;
      _promoCode = normalized;
      _promoRate = rate;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> applyPromoAsync(String code) async {
    if (applyPromo(code)) return true;
    if (NShopSupabaseService.isReady) {
      final dbCoupons = await NShopSupabaseService.fetchCoupons();
      if (dbCoupons.isNotEmpty) {
        couponCodes.addAll(dbCoupons);
        notifyListeners();
        return applyPromo(code);
      }
    }
    return false;
  }

  /// Admin: create or update a discount coupon code (1–100%).
  String? createCouponCode(String code, double discountPercent) {
    final clean = code.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    if (clean.length < 3) return 'Coupon code must be at least 3 characters.';
    if (discountPercent < 1 || discountPercent > 100) {
      return 'Discount must be between 1% and 100%.';
    }
    final rate = discountPercent / 100.0;
    couponCodes[clean] = rate;
    NShopSupabaseService.upsertCoupon(clean, rate);
    notifyListeners();
    return null;
  }

  void deleteCouponCode(String code) {
    final clean = code.trim().toUpperCase();
    couponCodes.remove(clean);
    if (_promoCode == clean) {
      _promoApplied = false;
      _promoCode = '';
      _promoRate = 0.0;
    }
    NShopSupabaseService.deleteCoupon(clean);
    notifyListeners();
  }

  void updateRazorpayKeyId(String keyId) {
    razorpayKeyId = keyId.trim();
    notifyListeners();
  }

  void removePromo() {
    _promoApplied = false;
    _promoCode = '';
    _promoRate = 0.0;
    notifyListeners();
  }

  String placeOrder({
    required double shippingFee,
    bool payWithWallet = false,
    String paymentMethod = 'Razorpay',
    String transactionId = '',
  }) {
    final totalPaid = bagTotal + shippingFee;
    if (payWithWallet && walletBalance >= totalPaid) {
      walletBalance -= totalPaid;
    }
    final newOrderNum = '#NS-${_nextOrderSeq++}';
    final effectiveTxnId =
        transactionId.isNotEmpty ? transactionId : 'TXN-${DateTime.now().millisecondsSinceEpoch}';
    if (_bagItems.isNotEmpty) {
      final first = _bagItems.first;
      final productSummary = _bagItems.length > 1
          ? '${first.product.name} + ${_bagItems.length - 1} more'
          : first.product.name;
      final variantSummary = '${first.colorway} · ${first.size}';
      final hostedImageUrl =
          'https://nshop.nuravteja.workers.dev/assets/${first.product.imageAsset}';
      _orders.insert(
        0,
        OrderRecord(
          orderNumber: newOrderNum,
          statusLabel: 'CONFIRMED',
          etaLabel: shippingFee > 0 ? 'Arriving Today' : 'Arriving in 2 Days',
          total: totalPaid,
          productName: productSummary,
          variantLabel: variantSummary,
          imageAsset: first.product.imageAsset,
          productId: first.product.id,
          isActive: true,
          paymentMethod: paymentMethod,
          transactionId: effectiveTxnId,
          timeline: const [
            OrderTimelineStep(
              label: 'Order confirmed',
              dateLabel: 'Today',
              isActive: true,
            ),
            OrderTimelineStep(
              label: 'Packing at Horology Atelier',
              dateLabel: 'Pending',
              isPending: true,
            ),
            OrderTimelineStep(
              label: 'Shipped via Express Courier',
              dateLabel: 'Pending',
              isPending: true,
            ),
            OrderTimelineStep(
              label: 'Delivered',
              dateLabel: 'Est. 2 days',
              isPending: true,
            ),
          ],
        ),
      );
      notifications.insert(
        0,
        AppNotification(
          id: 'order-$newOrderNum',
          title: 'Order $newOrderNum confirmed',
          body:
              'Your $brandName order (${formatInr(totalPaid)}) is being prepared.',
          timeAgo: 'Just now',
          icon: Icons.check_circle_outline_rounded,
          tone: NotificationTone.primary,
        ),
      );
      NShopNotificationService.notify(
        title: 'Order $newOrderNum Confirmed',
        body: '${first.product.name} (${formatInr(totalPaid)}) is being prepared.',
      );
      NShopSupabaseService.syncOrder(
        orderNumber: newOrderNum,
        statusLabel: 'CONFIRMED',
        etaLabel: shippingFee > 0 ? 'Arriving Today' : 'Arriving in 2 Days',
        total: totalPaid,
        productName: productSummary,
        variantLabel: variantSummary,
        imageAsset: first.product.imageAsset,
        productId: first.product.id,
        paymentMethod: paymentMethod,
        transactionId: effectiveTxnId,
        customerName: userName,
        customerEmail: userEmail,
        phoneNumber: phoneNumber,
        shippingAddress: shippingAddress,
      );
      NShopSupabaseService.logActivity(
        userName: userName,
        userEmail: userEmail,
        eventType: 'Order Placed',
        details: '$newOrderNum · $productSummary (${formatInr(totalPaid)})',
      );
      NShopSupabaseService.sendOrderConfirmationEmail(
        to: userEmail,
        customerName: userName,
        customerPhone: phoneNumber,
        orderNumber: newOrderNum,
        productName: productSummary,
        variantLabel: variantSummary,
        imageUrl: hostedImageUrl,
        total: totalPaid,
        discount: bagDiscount,
        couponCode: _promoCode,
        etaLabel: shippingFee > 0 ? 'Arriving Today' : 'Arriving in 2 Days',
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
        transactionId: effectiveTxnId,
        status: 'CONFIRMED',
      );
    }
    _bagItems.clear();
    _promoApplied = false;
    _promoCode = '';
    _promoRate = 0.0;
    _saveCurrentAccountSnapshot();
    notifyListeners();
    return newOrderNum;
  }

  void markNotificationRead(String id) {
    for (final n in notifications) {
      if (n.id == id) {
        n.isRead = true;
      }
    }
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (final n in notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void toggleDropEarlyAccess(bool value) {
    dropEarlyAccess = value;
    notifyListeners();
  }

  void toggleOrderSmsUpdates(bool value) {
    orderSmsUpdates = value;
    notifyListeners();
  }

  void toggleRestockAlerts(bool value) {
    restockAlerts = value;
    notifyListeners();
  }

  void toggleFaceIdSignIn(bool value) {
    faceIdSignIn = value;
    notifyListeners();
  }

  final List<AdminLoginEvent> loginHistory = [];

  void _recordLogin({
    required String name,
    required String email,
    required String method,
  }) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    loginHistory.insert(
      0,
      AdminLoginEvent(
        name: name.isNotEmpty ? name : email.split('@').first,
        email: email,
        method: method,
        timestampLabel: 'Today · $hh:$mm',
      ),
    );
    NShopSupabaseService.logActivity(
      userName: name.isNotEmpty ? name : email.split('@').first,
      userEmail: email,
      eventType: method,
      details: 'Session event',
    );
  }

  List<AdminCustomerRecord> get adminCustomers {
    _saveCurrentAccountSnapshot();
    final list = _accounts.values.map((a) {
      final spent = a.orders.fold<double>(0, (sum, o) => sum + o.total);
      return AdminCustomerRecord(
        name: a.name,
        email: a.email,
        phone: a.phone,
        city: a.city,
        shippingAddress: a.shippingAddress,
        tier: a.tier,
        orderCount: a.orders.length,
        totalSpent: spent,
      );
    }).toList();
    if (isSignedIn &&
        userEmail.isNotEmpty &&
        !_accounts.containsKey(userEmail.trim().toLowerCase())) {
      final spent = _orders.fold<double>(0, (sum, o) => sum + o.total);
      list.insert(
        0,
        AdminCustomerRecord(
          name: userName,
          email: userEmail,
          phone: phoneNumber,
          city: city,
          shippingAddress: shippingAddress,
          tier: userTier,
          orderCount: _orders.length,
          totalSpent: spent,
        ),
      );
    }
    return list;
  }

  List<AdminOrderRecord> get adminAllOrders {
    _saveCurrentAccountSnapshot();
    final results = <AdminOrderRecord>[];
    final seen = <String>{};
    for (final o in _orders) {
      seen.add(o.orderNumber);
      results.add(
        AdminOrderRecord(
          order: o,
          customerName: userName.isNotEmpty ? userName : 'Member',
          customerEmail: userEmail,
          phone: phoneNumber,
          shippingAddress: shippingAddress,
        ),
      );
    }
    for (final r in _supabaseAdminOrders) {
      if (seen.add(r.order.orderNumber)) {
        results.add(r);
      }
    }
    for (final a in _accounts.values) {
      for (final o in a.orders) {
        if (seen.add(o.orderNumber)) {
          results.add(
            AdminOrderRecord(
              order: o,
              customerName: a.name,
              customerEmail: a.email,
              phone: a.phone,
              shippingAddress: a.shippingAddress,
            ),
          );
        }
      }
    }
    return results;
  }

  double get adminTotalRevenue =>
      adminAllOrders.fold<double>(0, (sum, r) => sum + r.order.total);

  List<OrderTimelineStep> _buildTimelineForStatus(String status) {
    final s = status.toUpperCase();
    if (s == 'CANCELLED') {
      return const [
        OrderTimelineStep(label: 'Order confirmed', dateLabel: 'Done'),
        OrderTimelineStep(
          label: 'Order cancelled',
          dateLabel: 'Cancelled',
          isActive: true,
        ),
      ];
    }
    final stepIdx = switch (s) {
      'PACKING' => 1,
      'SHIPPED' => 2,
      'DELIVERED' => 3,
      _ => 0,
    };
    return [
      OrderTimelineStep(
        label: 'Order confirmed',
        dateLabel: 'Done',
        isActive: stepIdx == 0,
      ),
      OrderTimelineStep(
        label: 'Packing at Horology Atelier',
        dateLabel: stepIdx >= 1 ? 'Done' : 'Pending',
        isActive: stepIdx == 1,
        isPending: stepIdx < 1,
      ),
      OrderTimelineStep(
        label: 'Shipped via Express Courier',
        dateLabel: stepIdx >= 2 ? 'In transit' : 'Pending',
        isActive: stepIdx == 2,
        isPending: stepIdx < 2,
      ),
      OrderTimelineStep(
        label: 'Delivered',
        dateLabel: stepIdx >= 3 ? 'Delivered' : 'Est. 2 days',
        isActive: stepIdx == 3,
        isPending: stepIdx < 3,
      ),
    ];
  }

  String _etaForStatus(String status, String fallback) {
    return switch (status.toUpperCase()) {
      'PACKING' => 'Packing at Atelier',
      'SHIPPED' => 'Shipped · Express Courier',
      'DELIVERED' => 'Delivered',
      'CANCELLED' => 'Cancelled',
      _ => fallback,
    };
  }

  void cancelOrder(String orderNumber) =>
      updateOrderStatus(orderNumber, 'CANCELLED');

  void updateOrderStatus(String orderNumber, String newStatus) {
    final normalized = newStatus.toUpperCase();
    final timeline = _buildTimelineForStatus(normalized);
    OrderRecord? updatedOrder;
    String targetEmail = userEmail;
    String targetName = userName;
    String targetAddress = shippingAddress;

    for (var i = 0; i < _orders.length; i++) {
      if (_orders[i].orderNumber == orderNumber) {
        final old = _orders[i];
        updatedOrder = OrderRecord(
          orderNumber: old.orderNumber,
          statusLabel: normalized,
          etaLabel: _etaForStatus(normalized, old.etaLabel),
          total: old.total,
          productName: old.productName,
          variantLabel: old.variantLabel,
          imageAsset: old.imageAsset,
          productId: old.productId,
          isActive: normalized != 'DELIVERED' && normalized != 'CANCELLED',
          paymentMethod: old.paymentMethod,
          timeline: timeline,
        );
        _orders[i] = updatedOrder;
      }
    }
    for (final a in _accounts.values) {
      for (var i = 0; i < a.orders.length; i++) {
        if (a.orders[i].orderNumber == orderNumber) {
          final old = a.orders[i];
          updatedOrder ??= OrderRecord(
            orderNumber: old.orderNumber,
            statusLabel: normalized,
            etaLabel: _etaForStatus(normalized, old.etaLabel),
            total: old.total,
            productName: old.productName,
            variantLabel: old.variantLabel,
            imageAsset: old.imageAsset,
            productId: old.productId,
            isActive: normalized != 'DELIVERED' && normalized != 'CANCELLED',
            paymentMethod: old.paymentMethod,
            timeline: timeline,
          );
          a.orders[i] = updatedOrder;
          targetEmail = a.email;
          targetName = a.name;
          targetAddress = a.shippingAddress;
        }
      }
    }

    if (updatedOrder != null) {
      notifications.insert(
        0,
        AppNotification(
          id: 'status-$orderNumber-${DateTime.now().millisecondsSinceEpoch}',
          title: 'Order $orderNumber: $normalized',
          body: normalized == 'DELIVERED'
              ? '${updatedOrder.productName} has been delivered.'
              : '${updatedOrder.productName} status updated to $normalized.',
          timeAgo: 'Just now',
          icon: normalized == 'DELIVERED'
              ? Icons.verified_outlined
              : Icons.local_shipping_outlined,
          tone: NotificationTone.primary,
        ),
      );
      NShopNotificationService.notify(
        title: 'Order $orderNumber · $normalized',
        body: normalized == 'DELIVERED'
            ? '${updatedOrder.productName} has been delivered.'
            : '${updatedOrder.productName} is now $normalized.',
      );
      NShopSupabaseService.updateOrderStatusInDb(
        orderNumber: updatedOrder.orderNumber,
        statusLabel: normalized,
        etaLabel: updatedOrder.etaLabel,
        isActive: updatedOrder.isActive,
      );
      NShopSupabaseService.logActivity(
        userName: targetName,
        userEmail: targetEmail,
        eventType: 'Order $normalized',
        details: '${updatedOrder.orderNumber} · ${updatedOrder.productName}',
      );
      if ((normalized == 'DELIVERED' || normalized == 'CANCELLED') &&
          targetEmail.isNotEmpty) {
        final hostedImageUrl =
            'https://nshop.nuravteja.workers.dev/assets/${updatedOrder.imageAsset}';
        NShopSupabaseService.sendOrderConfirmationEmail(
          to: targetEmail,
          customerName: targetName,
          customerPhone: phoneNumber,
          orderNumber: updatedOrder.orderNumber,
          productName: updatedOrder.productName,
          variantLabel: updatedOrder.variantLabel,
          imageUrl: hostedImageUrl,
          total: updatedOrder.total,
          etaLabel: normalized == 'CANCELLED' ? 'Cancelled' : 'Delivered',
          shippingAddress: targetAddress,
          paymentMethod: updatedOrder.paymentMethod,
          transactionId: updatedOrder.transactionId,
          status: normalized,
        );
      }
    }
    notifyListeners();
  }

  /// Admin: update any product details & price across all pages & bags.
  void updateProduct(Product updated) {
    final idx = products.indexWhere((p) => p.id == updated.id);
    if (idx == -1) return;
    final old = products[idx];
    products[idx] = updated;
    if (updated.price != old.price) {
      final isDrop = updated.price < old.price;
      final title = isDrop
          ? 'Price Drop · ${updated.name}'
          : 'Price Updated · ${updated.name}';
      final body =
          'Now ${formatInr(updated.price)} (was ${formatInr(old.price)}).';
      notifications.insert(
        0,
        AppNotification(
          id: 'price-${updated.id}-${DateTime.now().millisecondsSinceEpoch}',
          title: title,
          body: body,
          timeAgo: 'Just now',
          icon: isDrop ? Icons.trending_down_rounded : Icons.sell_outlined,
          tone: isDrop ? NotificationTone.secondary : NotificationTone.primary,
        ),
      );
      NShopNotificationService.notify(title: title, body: body);
    }
    for (var i = 0; i < _bagItems.length; i++) {
      if (_bagItems[i].product.id == updated.id) {
        _bagItems[i] = BagItem(
          product: updated,
          colorway: _bagItems[i].colorway,
          size: _bagItems[i].size,
          quantity: _bagItems[i].quantity,
        );
      }
    }
    for (final a in _accounts.values) {
      for (var i = 0; i < a.bagItems.length; i++) {
        if (a.bagItems[i].product.id == updated.id) {
          a.bagItems[i] = BagItem(
            product: updated,
            colorway: a.bagItems[i].colorway,
            size: a.bagItems[i].size,
            quantity: a.bagItems[i].quantity,
          );
        }
      }
    }
    NShopSupabaseService.upsertProductInDb(updated);
    notifyListeners();
  }

  /// Admin: delete a watch from catalog, wishlists, and bags.
  void deleteProduct(String productId) {
    products.removeWhere((p) => p.id == productId);
    _wishlistIds.remove(productId);
    _bagItems.removeWhere((b) => b.product.id == productId);
    for (final a in _accounts.values) {
      a.wishlistIds.remove(productId);
      a.bagItems.removeWhere((b) => b.product.id == productId);
    }
    NShopSupabaseService.deleteProductInDb(productId);
    notifyListeners();
  }

  /// Admin: update a watch's price and optional stock label across all pages & bags.
  void updateProductPrice(
    String productId,
    double newPrice, {
    String? stockLabel,
  }) {
    final idx = products.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    final old = products[idx];
    final nextStock = stockLabel ?? old.stockLabel;
    updateProduct(
      Product(
        id: old.id,
        sku: old.sku,
        name: old.name,
        subtitle: old.subtitle,
        category: old.category,
        defaultColorway: old.defaultColorway,
        price: newPrice,
        rating: old.rating,
        reviewCount: old.reviewCount,
        imageAsset: old.imageAsset,
        stockLabel: nextStock,
        isLowStock: nextStock.contains('LOW') || nextStock.contains('LIMITED'),
        colorways: old.colorways,
        sizes: old.sizes,
        materialsDescription: old.materialsDescription,
        shippingDescription: old.shippingDescription,
      ),
    );
  }

  /// Admin: add a new timepiece to the live catalog.
  void addProduct(Product product) {
    products.add(product);
    notifications.insert(
      0,
      AppNotification(
        id: 'new-${product.id}',
        title: 'New Arrival · ${product.name}',
        body: '${product.subtitle} · ${formatInr(product.price)}',
        timeAgo: 'Just now',
        icon: Icons.watch_outlined,
        tone: NotificationTone.primary,
      ),
    );
    NShopNotificationService.notify(
      title: 'New Arrival · ${product.name}',
      body: '${product.subtitle} · ${formatInr(product.price)}',
    );
    NShopSupabaseService.upsertProductInDb(product);
    notifyListeners();
  }
}

class NShopScope extends InheritedNotifier<NShopState> {
  const NShopScope({
    super.key,
    required NShopState state,
    required super.child,
  }) : super(notifier: state);

  static NShopState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<NShopScope>();
    assert(scope != null, 'NShopScope not found in widget tree');
    return scope!.notifier!;
  }
}
