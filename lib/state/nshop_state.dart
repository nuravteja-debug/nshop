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
  });

  String name;
  final String email;
  String password;
  final String tier;
}

class NShopState extends ChangeNotifier {
  NShopState() {
    _accounts['maya@nshop.studio'] = _UserAccount(
      name: 'Maya Lin',
      email: 'maya@nshop.studio',
      password: 'nshop-member-26',
      tier: 'TIER 2',
    );
    _bagItems.addAll([
      BagItem(
        product: products[0],
        colorway: 'Forest / Cream',
        size: 'US 9',
        quantity: 1,
      ),
      BagItem(
        product: products[1],
        colorway: 'Matte Olive',
        size: 'One Size',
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

  final Map<String, _UserAccount> _accounts = {};

  final List<Product> products = const [
    Product(
      id: 'runner-01',
      sku: 'NS-RUN-01',
      name: 'Runner 01',
      subtitle: 'Suede & ballistic mesh trail runner',
      category: ProductCategory.footwear,
      defaultColorway: 'Forest / Cream',
      price: 185,
      rating: 4.9,
      reviewCount: 142,
      imageAsset: 'assets/images/product_sneaker_forest.jpg',
      stockLabel: 'IN STOCK',
      isLowStock: false,
      colorways: [
        ColorwayOption(name: 'Forest / Cream', color: NShopColors.primary),
        ColorwayOption(name: 'Burnt Terracotta', color: NShopColors.secondary),
        ColorwayOption(name: 'Obsidian Ink', color: NShopColors.onSurface),
      ],
      sizes: ['US 8', 'US 8.5', 'US 9', 'US 9.5', 'US 10', 'US 11'],
      materialsDescription:
          'Water-repellent Italian suede overlays paired with breathable ripstop mesh and a dual-density Vibram outsole.',
      shippingDescription:
          'Complimentary 2-day express courier on orders over \$150. Free 30-day returns in original packaging.',
    ),
    Product(
      id: 'studio-anc',
      sku: 'NS-AUD-02',
      name: 'Studio ANC',
      subtitle: 'Wireless active noise-canceling headphones',
      category: ProductCategory.audio,
      defaultColorway: 'Matte Olive',
      price: 290,
      rating: 4.8,
      reviewCount: 98,
      imageAsset: 'assets/images/product_headphones_olive.jpg',
      stockLabel: 'IN STOCK',
      isLowStock: false,
      colorways: [
        ColorwayOption(name: 'Matte Olive', color: NShopColors.primaryContainer),
        ColorwayOption(name: 'Obsidian Ink', color: NShopColors.onSurface),
        ColorwayOption(name: 'Warm Cream', color: NShopColors.surfaceDim),
      ],
      sizes: ['One Size'],
      materialsDescription:
          'Anodized aluminum yokes, memory-foam lambskin earpads, and custom 40mm beryllium drivers with 42-hour battery life.',
      shippingDescription:
          'Complimentary 2-day express courier on orders over \$150. Includes molded felt travel case.',
    ),
    Product(
      id: 'field-shell',
      sku: 'NS-OUT-03',
      name: 'Field Shell',
      subtitle: '3-layer seam-sealed technical jacket',
      category: ProductCategory.outerwear,
      defaultColorway: 'Terracotta',
      price: 240,
      rating: 4.9,
      reviewCount: 64,
      imageAsset: 'assets/images/product_jacket_terracotta.jpg',
      stockLabel: 'LOW STOCK · M',
      isLowStock: true,
      colorways: [
        ColorwayOption(name: 'Terracotta', color: NShopColors.secondary),
        ColorwayOption(name: 'Forest Emerald', color: NShopColors.primary),
        ColorwayOption(name: 'Obsidian Ink', color: NShopColors.onSurface),
      ],
      sizes: ['XS', 'S', 'M', 'L', 'XL'],
      materialsDescription:
          'Japanese 3-layer recycled nylon ripstop with 20,000mm waterproof membrane and matte AquaGuard zippers.',
      shippingDescription:
          'Complimentary 2-day express courier on orders over \$150. Free 30-day returns in original packaging.',
    ),
    Product(
      id: 'chrono-38',
      sku: 'NS-TIM-04',
      name: 'Chrono 38',
      subtitle: '38mm brushed steel field chronograph',
      category: ProductCategory.carry,
      defaultColorway: 'Brushed Steel',
      price: 320,
      rating: 4.9,
      reviewCount: 51,
      imageAsset: 'assets/images/product_watch_steel.jpg',
      stockLabel: 'IN STOCK',
      isLowStock: false,
      colorways: [
        ColorwayOption(name: 'Brushed Steel', color: NShopColors.outline),
        ColorwayOption(name: 'Forest Dial', color: NShopColors.primary),
      ],
      sizes: ['38mm'],
      materialsDescription:
          '316L brushed stainless steel case, anti-reflective sapphire crystal, and Swiss-regulated quartz movement.',
      shippingDescription:
          'Complimentary 2-day express courier with insured signature delivery.',
    ),
  ];

  // Wishlist (Studio ANC, Field Shell, Chrono 38 initially saved)
  final Set<String> _wishlistIds = {'studio-anc', 'field-shell', 'chrono-38'};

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
      total: 290,
      productName: 'Studio ANC',
      variantLabel: 'Matte Olive · Qty 1',
      imageAsset: 'assets/images/product_headphones_olive.jpg',
      productId: 'studio-anc',
      isActive: true,
      timeline: [
        OrderTimelineStep(label: 'Order confirmed', dateLabel: 'Dec 19'),
        OrderTimelineStep(label: 'Packed at SF Studio', dateLabel: 'Dec 20'),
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
      total: 185,
      productName: 'Runner 01',
      variantLabel: 'Forest / Cream · US 9',
      imageAsset: 'assets/images/product_sneaker_forest.jpg',
      productId: 'runner-01',
      isActive: false,
    ),
  ];

  final List<AppNotification> notifications = [
    AppNotification(
      id: 'n1',
      title: 'Drop 04 Early Access',
      body: 'Runner 01 in Forest / Cream is live for Tier 2 members.',
      timeAgo: '12m ago',
      icon: Icons.bolt_rounded,
      tone: NotificationTone.secondary,
    ),
    AppNotification(
      id: 'n2',
      title: 'Order #NS-4092 in transit',
      body: 'Studio ANC departed the San Francisco hub. Estimated arrival Thursday.',
      timeAgo: '3h ago',
      icon: Icons.local_shipping_outlined,
      tone: NotificationTone.primary,
    ),
    AppNotification(
      id: 'n3',
      title: 'Field Shell restocked',
      body: 'Size M in Burnt Terracotta is back in stock for a limited run.',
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
  String userName = 'Maya Lin';
  String userEmail = 'maya@nshop.studio';
  String userTier = 'TIER 2';
  String shippingAddress = '742 Valencia St, Apt 4B, San Francisco, CA 94110';
  String shortAddress = '742 Valencia St, San Francisco';
  String paymentSummary = 'Apple Pay ·••• 4242';
  double walletBalance = 620.00;

  // Shell navigation index (0: Home, 1: Drops, 2: Saved, 3: Settings)
  int currentTabIndex = 0;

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
  bool get hasFreeShipping => bagSubtotal >= freeShippingThreshold || bagSubtotal == 0;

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
    currentTabIndex = 0;

    notifications.insert(
      0,
      AppNotification(
        id: 'welcome-${DateTime.now().millisecondsSinceEpoch}',
        title: 'Welcome to NShop, $cleanName',
        body: 'Your member account is active. Use WELCOME15 for 15% off Drop 04.',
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
    isSignedIn = true;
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
    currentTabIndex = 0;
    notifyListeners();
    return null;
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
    currentTabIndex = 0;
    NShopSupabaseService.signOut();
    notifyListeners();
  }

  void updateShippingAddress({
    required String name,
    required String fullAddress,
  }) {
    if (name.trim().isNotEmpty) userName = name.trim();
    if (fullAddress.trim().isNotEmpty) {
      shippingAddress = fullAddress.trim();
      final parts = shippingAddress.split(',');
      shortAddress = parts.length >= 2
          ? '${parts[0].trim()}, ${parts[1].trim()}'
          : shippingAddress;
    }
    NShopSupabaseService.syncProfile(
      fullName: userName,
      shippingAddress: shippingAddress,
      paymentSummary: paymentSummary,
      walletBalance: walletBalance,
    );
    notifyListeners();
  }

  void updatePaymentSummary(String summary) {
    paymentSummary = summary;
    NShopSupabaseService.syncProfile(
      fullName: userName,
      shippingAddress: shippingAddress,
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
    final chosenSize =
        size ?? (product.sizes.contains('US 9') ? 'US 9' : product.sizes.first);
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
              label: 'Packing at SF Studio',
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
          body: 'Your Drop 04 order (\$${totalPaid.toStringAsFixed(2)}) is being packed.',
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
