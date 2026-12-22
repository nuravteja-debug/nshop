import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/nshop_models.dart';
import '../services/supabase_service.dart';
import '../theme/nshop_theme.dart';

class _UserAccount {
  _UserAccount({
    required this.name,
    required this.email,
    required this.password,
    required this.tier,
    this.phone = '',
  });

  String name;
  final String email;
  String password;
  final String tier;
  String phone;
}

class NShopState extends ChangeNotifier {
  static const String brandName = 'NShop Horology';

  NShopState() {
    _accounts['maya@nshop.studio'] = _UserAccount(
      name: 'Maya Lin',
      email: 'maya@nshop.studio',
      password: 'nshop-member-26',
      tier: 'TIER 2',
      phone: '+1 (415) 555-0194',
    );
    _bagItems.addAll([
      BagItem(
        product: products[0],
        colorway: products[0].defaultColorway,
        size: products[0].sizes.first,
        quantity: 1,
      ),
      BagItem(
        product: products[1],
        colorway: products[1].defaultColorway,
        size: products[1].sizes.first,
        quantity: 1,
      ),
    ]);
    _authSub = NShopSupabaseService.authStateChanges?.listen(_handleAuthChange);
    final current = NShopSupabaseService.currentUser;
    if (current != null) {
      _hydrateFromSupabaseUser(current);
    }
  }

  StreamSubscription<AuthState>? _authSub;
  final Map<String, _UserAccount> _accounts = {};

  final List<Product> products = const [
    Product(
      id: 'chrono-38',
      sku: 'NH-CHR-01',
      name: 'Chrono 38',
      subtitle: '38mm brushed steel field chronograph',
      category: ProductCategory.chronograph,
      defaultColorway: 'Brushed Steel',
      price: 320,
      rating: 4.9,
      reviewCount: 142,
      imageAsset: 'assets/images/product_watch_steel.jpg',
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
    Product(
      id: 'meridian-40',
      sku: 'NH-AUT-02',
      name: 'Meridian 40',
      subtitle: '40mm automatic GMT exhibition caseback',
      category: ProductCategory.automatic,
      defaultColorway: 'Forest Dial',
      price: 480,
      rating: 4.9,
      reviewCount: 98,
      imageAsset: 'assets/images/product_watch_steel.jpg',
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
    Product(
      id: 'apex-field-36',
      sku: 'NH-FLD-03',
      name: 'Apex Field 36',
      subtitle: '36mm bead-blasted titanium field watch',
      category: ProductCategory.field,
      defaultColorway: 'Titanium Matte',
      price: 265,
      rating: 4.8,
      reviewCount: 114,
      imageAsset: 'assets/images/product_watch_steel.jpg',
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
    Product(
      id: 'solstice-dress',
      sku: 'NH-DRS-04',
      name: 'Solstice 37',
      subtitle: '37mm ultra-thin dress timepiece',
      category: ProductCategory.dress,
      defaultColorway: 'Warm Cream',
      price: 390,
      rating: 4.9,
      reviewCount: 76,
      imageAsset: 'assets/images/product_watch_steel.jpg',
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
    Product(
      id: 'atelier-chrono',
      sku: 'NH-CHR-05',
      name: 'Atelier Chrono',
      subtitle: '39mm bicompax tachymeter chronograph',
      category: ProductCategory.chronograph,
      defaultColorway: 'Obsidian Dial',
      price: 450,
      rating: 4.9,
      reviewCount: 64,
      imageAsset: 'assets/images/product_watch_steel.jpg',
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
    Product(
      id: 'valencia-auto',
      sku: 'NH-AUT-06',
      name: 'Valencia Auto',
      subtitle: '39mm textured dial automatic',
      category: ProductCategory.automatic,
      defaultColorway: 'Emerald Sunburst',
      price: 520,
      rating: 5.0,
      reviewCount: 53,
      imageAsset: 'assets/images/product_watch_steel.jpg',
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
    Product(
      id: 'scout-gmt-38',
      sku: 'NH-FLD-07',
      name: 'Scout 38',
      subtitle: '38mm 24-hour bezel expedition watch',
      category: ProductCategory.field,
      defaultColorway: 'Slate Steel',
      price: 310,
      rating: 4.8,
      reviewCount: 89,
      imageAsset: 'assets/images/product_watch_steel.jpg',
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
    Product(
      id: 'monolith-36',
      sku: 'NH-DRS-08',
      name: 'Monolith 36',
      subtitle: '36mm integrated bracelet dress watch',
      category: ProductCategory.dress,
      defaultColorway: 'Satin Silver',
      price: 410,
      rating: 4.9,
      reviewCount: 47,
      imageAsset: 'assets/images/product_watch_steel.jpg',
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
    Product(
      id: 'nordic-chrono',
      sku: 'NH-CHR-09',
      name: 'Nordic 41',
      subtitle: '41mm panda dial racing chronograph',
      category: ProductCategory.chronograph,
      defaultColorway: 'Cream / Ink',
      price: 435,
      rating: 4.9,
      reviewCount: 71,
      imageAsset: 'assets/images/product_watch_steel.jpg',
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
    Product(
      id: 'horizon-auto',
      sku: 'NH-AUT-10',
      name: 'Horizon 40',
      subtitle: '40mm power-reserve automatic',
      category: ProductCategory.automatic,
      defaultColorway: 'Brushed Steel',
      price: 560,
      rating: 5.0,
      reviewCount: 39,
      imageAsset: 'assets/images/product_watch_steel.jpg',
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

  // Wishlist (3 watches initially saved)
  final Set<String> _wishlistIds = {
    'meridian-40',
    'solstice-dress',
    'valencia-auto',
  };

  final List<BagItem> _bagItems = [];
  bool _promoApplied = false;
  String _promoCode = '';
  double _promoRate = 0.0;
  int _nextOrderSeq = 4093;

  final List<OrderRecord> _orders = [
    const OrderRecord(
      orderNumber: '#NS-4092',
      statusLabel: 'IN TRANSIT',
      etaLabel: 'Arriving Thursday by 6:00 PM',
      total: 480,
      productName: 'Meridian 40',
      variantLabel: 'Forest Dial · 40mm',
      imageAsset: 'assets/images/product_watch_steel.jpg',
      productId: 'meridian-40',
      isActive: true,
      timeline: [
        OrderTimelineStep(label: 'Order confirmed', dateLabel: 'Dec 19'),
        OrderTimelineStep(label: 'Regulated at SF Studio', dateLabel: 'Dec 20'),
        OrderTimelineStep(
          label: 'Out with Express Courier',
          dateLabel: 'Dec 21',
          isActive: true,
        ),
        OrderTimelineStep(
          label: 'Delivered',
          dateLabel: 'Est. Thu',
          isPending: true,
        ),
      ],
    ),
    const OrderRecord(
      orderNumber: '#NS-3981',
      statusLabel: 'DELIVERED · NOV 14',
      etaLabel: 'Delivered',
      total: 320,
      productName: 'Chrono 38',
      variantLabel: 'Brushed Steel · 38mm',
      imageAsset: 'assets/images/product_watch_steel.jpg',
      productId: 'chrono-38',
      isActive: false,
    ),
  ];

  final List<AppNotification> notifications = [
    AppNotification(
      id: 'n1',
      title: 'Edition 01 · 10 Watches Live',
      body: 'NShop Horology Edition 01 is now open for Tier 2 members.',
      timeAgo: '12m ago',
      icon: Icons.watch_outlined,
      tone: NotificationTone.secondary,
    ),
    AppNotification(
      id: 'n2',
      title: 'Order #NS-4092 in transit',
      body: 'Meridian 40 departed the San Francisco studio. Estimated arrival Thursday.',
      timeAgo: '3h ago',
      icon: Icons.local_shipping_outlined,
      tone: NotificationTone.primary,
    ),
    AppNotification(
      id: 'n3',
      title: 'Valencia Auto numbered run',
      body: 'Only 50 numbered pieces crafted in Emerald Sunburst.',
      timeAgo: 'Yesterday',
      icon: Icons.inventory_2_outlined,
      tone: NotificationTone.neutral,
      isRead: true,
    ),
  ];

  // Settings toggles
  bool dropEarlyAccess = true;
  bool orderSmsUpdates = true;
  bool restockAlerts = false;
  bool faceIdSignIn = true;

  // User profile & wallet
  bool isSignedIn = false;
  bool profileCompleted = false;
  String userName = 'Maya Lin';
  String userEmail = 'maya@nshop.studio';
  String phoneNumber = '+1 (415) 555-0194';
  String userTier = 'TIER 2';
  String shippingAddress = '742 Valencia St, Apt 4B, San Francisco, CA 94110';
  String city = 'San Francisco, CA';
  String shortAddress = '742 Valencia St, San Francisco';
  String paymentSummary = 'Apple Pay ·••• 4242';
  double walletBalance = 620.00;

  // Shell navigation index (0: Home, 1: Drops, 2: Saved, 3: Settings)
  int currentTabIndex = 0;

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  void _handleAuthChange(AuthState authState) {
    final user = authState.session?.user;
    if (user != null &&
        (authState.event == AuthChangeEvent.signedIn ||
            authState.event == AuthChangeEvent.initialSession)) {
      _hydrateFromSupabaseUser(user);
    } else if (authState.event == AuthChangeEvent.signedOut) {
      isSignedIn = false;
      profileCompleted = false;
      notifyListeners();
    }
  }

  Future<void> _hydrateFromSupabaseUser(User user) async {
    final meta = user.userMetadata ?? const <String, dynamic>{};
    userEmail = user.email ?? userEmail;
    userName = (meta['full_name'] as String?) ??
        (meta['name'] as String?) ??
        userEmail.split('@').first;
    isSignedIn = true;
    notifyListeners();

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
      shippingAddress =
          (profile['shipping_address'] as String?) ?? shippingAddress;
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

  double get freeShippingThreshold => 150.0;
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

  /// Validates and creates a new account, signing the user in immediately.
  String? createAccount({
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
    notifyListeners();
    return null;
  }

  /// Validates credentials and signs the user in.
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
    userName = account.name;
    userEmail = account.email;
    userTier = account.tier;
    if (account.phone.isNotEmpty) phoneNumber = account.phone;
    isSignedIn = true;
    profileCompleted = false;
    currentTabIndex = 0;
    NShopSupabaseService.signInWithEmail(
      email: cleanEmail,
      password: password,
    );
    notifyListeners();
    return null;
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
    isSignedIn = false;
    profileCompleted = false;
    currentTabIndex = 0;
    NShopSupabaseService.signOut();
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
    final normalized = code.trim().toUpperCase();
    if (normalized == 'DROP10' || normalized.isEmpty) {
      _promoApplied = true;
      _promoCode = 'DROP10';
      _promoRate = 0.10;
      notifyListeners();
      return true;
    }
    if (normalized == 'WELCOME15') {
      _promoApplied = true;
      _promoCode = 'WELCOME15';
      _promoRate = 0.15;
      notifyListeners();
      return true;
    }
    return false;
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
  }) {
    final totalPaid = bagTotal + shippingFee;
    if (payWithWallet && walletBalance >= totalPaid) {
      walletBalance -= totalPaid;
    }
    final newOrderNum = '#NS-${_nextOrderSeq++}';
    if (_bagItems.isNotEmpty) {
      final first = _bagItems.first;
      _orders.insert(
        0,
        OrderRecord(
          orderNumber: newOrderNum,
          statusLabel: 'CONFIRMED',
          etaLabel: shippingFee > 0 ? 'Arriving Today' : 'Arriving in 2 Days',
          total: totalPaid,
          productName: _bagItems.length > 1
              ? '${first.product.name} + ${_bagItems.length - 1} more'
              : first.product.name,
          variantLabel: '${first.colorway} · ${first.size}',
          imageAsset: first.product.imageAsset,
          productId: first.product.id,
          isActive: true,
          timeline: const [
            OrderTimelineStep(
              label: 'Order confirmed',
              dateLabel: 'Today',
              isActive: true,
            ),
            OrderTimelineStep(
              label: 'Regulated at SF Studio',
              dateLabel: 'Pending',
              isPending: true,
            ),
            OrderTimelineStep(
              label: 'Out with Express Courier',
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
              'Your $brandName order (\$${totalPaid.toStringAsFixed(2)}) is being prepared.',
          timeAgo: 'Just now',
          icon: Icons.check_circle_outline_rounded,
          tone: NotificationTone.primary,
        ),
      );
      NShopSupabaseService.syncOrder(
        orderNumber: newOrderNum,
        statusLabel: 'CONFIRMED',
        etaLabel: shippingFee > 0 ? 'Arriving Today' : 'Arriving in 2 Days',
        total: totalPaid,
        productName: _bagItems.length > 1
            ? '${first.product.name} + ${_bagItems.length - 1} more'
            : first.product.name,
        variantLabel: '${first.colorway} · ${first.size}',
        imageAsset: first.product.imageAsset,
        productId: first.product.id,
      );
      NShopSupabaseService.sendOrderConfirmationEmail(
        to: userEmail,
        customerName: userName,
        orderNumber: newOrderNum,
        productName: _bagItems.length > 1
            ? '${first.product.name} + ${_bagItems.length - 1} more'
            : first.product.name,
        variantLabel: '${first.colorway} · ${first.size}',
        total: totalPaid,
        etaLabel: shippingFee > 0 ? 'Arriving Today' : 'Arriving in 2 Days',
        shippingAddress: shippingAddress,
      );
    }
    _bagItems.clear();
    _promoApplied = false;
    _promoCode = '';
    _promoRate = 0.0;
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
