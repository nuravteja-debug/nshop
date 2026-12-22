import 'package:flutter/material.dart';
import '../models/nshop_models.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';

class NShopAdminScreen extends StatefulWidget {
  const NShopAdminScreen({super.key});

  @override
  State<NShopAdminScreen> createState() => _NShopAdminScreenState();
}

class _NShopAdminScreenState extends State<NShopAdminScreen> {
  final _adminEmailCtrl = TextEditingController();
  final _adminPasswordCtrl = TextEditingController();
  final _couponCodeCtrl = TextEditingController();
  final _couponPercentCtrl = TextEditingController(text: '20');
  final _razorpayKeyCtrl = TextEditingController();
  String? _adminError;
  bool _obscureAdminPw = true;
  int _adminTab = 0; // 0: Catalog, 1: Orders, 2: Coupons & API, 3: Logins

  @override
  void dispose() {
    _adminEmailCtrl.dispose();
    _adminPasswordCtrl.dispose();
    _couponCodeCtrl.dispose();
    _couponPercentCtrl.dispose();
    _razorpayKeyCtrl.dispose();
    super.dispose();
  }

  static const List<String> _studioImages = [
    'assets/images/watch_01_chrono38.png',
    'assets/images/watch_02_meridian40.png',
    'assets/images/watch_03_apex36.png',
    'assets/images/watch_04_solstice37.png',
    'assets/images/watch_05_atelier.png',
    'assets/images/watch_06_valencia.png',
    'assets/images/watch_07_scout38.png',
    'assets/images/watch_08_monolith36.png',
    'assets/images/watch_09_nordic41.png',
    'assets/images/watch_10_horizon40.png',
  ];

  void _showEditProductSheet(Product product) {
    final state = NShopScope.of(context);
    final nameCtrl = TextEditingController(text: product.name);
    final subtitleCtrl = TextEditingController(text: product.subtitle);
    final skuCtrl = TextEditingController(text: product.sku);
    final colorwayCtrl = TextEditingController(text: product.defaultColorway);
    final priceCtrl =
        TextEditingController(text: product.price.toStringAsFixed(0));
    final sizesCtrl = TextEditingController(text: product.sizes.join(', '));
    final materialsCtrl =
        TextEditingController(text: product.materialsDescription);
    ProductCategory selectedCategory = product.category;
    String selectedImage = product.imageAsset;
    String selectedStock = product.stockLabel;
    final stockOptions = [
      'IN STOCK',
      'LOW STOCK',
      'LIMITED',
      'EDITION 01',
      'OUT OF STOCK',
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: NShopColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(NShopSpacing.radiusLg),
        ),
        side: BorderSide(
          color: NShopColors.onSurface,
          width: NShopSpacing.borderWidth,
        ),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          expand: false,
          builder: (ctx, scrollCtrl) => SingleChildScrollView(
            controller: scrollCtrl,
            padding: EdgeInsets.fromLTRB(
              NShopSpacing.pageMargin,
              NShopSpacing.gutterLg,
              NShopSpacing.pageMargin,
              MediaQuery.viewInsetsOf(ctx).bottom + NShopSpacing.gutterXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Edit ${product.name}', style: NShopTextStyles.headlineSm),
                const SizedBox(height: 4),
                Text(
                  'Modify any watch details or pricing across the entire website.',
                  style: NShopTextStyles.bodySm,
                ),
                const SizedBox(height: NShopSpacing.gutterLg),
                Text('Studio watch image', style: NShopTextStyles.labelMd),
                const SizedBox(height: NShopSpacing.gutterXs),
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _studioImages.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: NShopSpacing.gutterSm),
                    itemBuilder: (_, i) {
                      final path = _studioImages[i];
                      final active = path == selectedImage;
                      return GestureDetector(
                        onTap: () => setSheetState(() => selectedImage = path),
                        child: Container(
                          width: 72,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: NShopColors.surfaceContainerLow,
                            borderRadius:
                                BorderRadius.circular(NShopSpacing.radius),
                            border: Border.all(
                              color: active
                                  ? NShopColors.primary
                                  : NShopColors.outlineVariant,
                              width: active ? 2.5 : NShopSpacing.borderWidth,
                            ),
                          ),
                          child: Image.asset(path, fit: BoxFit.contain),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: NShopSpacing.gutterMd),
                Text('Watch name', style: NShopTextStyles.labelMd),
                const SizedBox(height: NShopSpacing.gutterXs),
                TextField(controller: nameCtrl),
                const SizedBox(height: NShopSpacing.gutterMd),
                Text('Subtitle', style: NShopTextStyles.labelMd),
                const SizedBox(height: NShopSpacing.gutterXs),
                TextField(controller: subtitleCtrl),
                const SizedBox(height: NShopSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SKU', style: NShopTextStyles.labelMd),
                          const SizedBox(height: NShopSpacing.gutterXs),
                          TextField(controller: skuCtrl),
                        ],
                      ),
                    ),
                    const SizedBox(width: NShopSpacing.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Price (INR ₹)', style: NShopTextStyles.labelMd),
                          const SizedBox(height: NShopSpacing.gutterXs),
                          TextField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            style: NShopTextStyles.monoMd,
                            decoration: const InputDecoration(prefixText: '₹ '),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: NShopSpacing.gutterMd),
                Text('Category', style: NShopTextStyles.labelMd),
                const SizedBox(height: NShopSpacing.gutterXs),
                Wrap(
                  spacing: NShopSpacing.gutterSm,
                  runSpacing: NShopSpacing.gutterSm,
                  children: ProductCategory.values
                      .where((c) => c != ProductCategory.all)
                      .map((cat) {
                    final active = cat == selectedCategory;
                    return ChoiceChip(
                      label: Text(cat.label, style: NShopTextStyles.labelMd),
                      selected: active,
                      selectedColor: NShopColors.primaryContainer,
                      onSelected: (_) =>
                          setSheetState(() => selectedCategory = cat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: NShopSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Colorway', style: NShopTextStyles.labelMd),
                          const SizedBox(height: NShopSpacing.gutterXs),
                          TextField(controller: colorwayCtrl),
                        ],
                      ),
                    ),
                    const SizedBox(width: NShopSpacing.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Case sizes', style: NShopTextStyles.labelMd),
                          const SizedBox(height: NShopSpacing.gutterXs),
                          TextField(controller: sizesCtrl),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: NShopSpacing.gutterMd),
                Text('Stock badge', style: NShopTextStyles.labelMd),
                const SizedBox(height: NShopSpacing.gutterXs),
                Wrap(
                  spacing: NShopSpacing.gutterSm,
                  runSpacing: NShopSpacing.gutterSm,
                  children: stockOptions.map((opt) {
                    final active = selectedStock == opt;
                    return ChoiceChip(
                      label: Text(opt, style: NShopTextStyles.labelSm),
                      selected: active,
                      selectedColor: NShopColors.primaryContainer,
                      onSelected: (_) =>
                          setSheetState(() => selectedStock = opt),
                    );
                  }).toList(),
                ),
                const SizedBox(height: NShopSpacing.gutterMd),
                Text('Materials & craft', style: NShopTextStyles.labelMd),
                const SizedBox(height: NShopSpacing.gutterXs),
                TextField(controller: materialsCtrl, maxLines: 2),
                const SizedBox(height: NShopSpacing.gutterLg),
                NShopPrimaryButton(
                  label: 'Save product changes',
                  onTap: () {
                    final name = nameCtrl.text.trim();
                    final parsed = double.tryParse(priceCtrl.text.trim());
                    if (name.isEmpty) {
                      showNShopToast(context, 'Enter a watch name');
                      return;
                    }
                    if (parsed == null || parsed < 0) {
                      showNShopToast(context, 'Enter a valid custom price in INR');
                      return;
                    }
                    final sizes = sizesCtrl.text
                        .split(',')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty)
                        .toList();
                    state.updateProduct(
                      Product(
                        id: product.id,
                        sku: skuCtrl.text.trim().isEmpty
                            ? product.sku
                            : skuCtrl.text.trim(),
                        name: name,
                        subtitle: subtitleCtrl.text.trim().isEmpty
                            ? product.subtitle
                            : subtitleCtrl.text.trim(),
                        category: selectedCategory,
                        defaultColorway: colorwayCtrl.text.trim().isEmpty
                            ? product.defaultColorway
                            : colorwayCtrl.text.trim(),
                        price: parsed,
                        rating: product.rating,
                        reviewCount: product.reviewCount,
                        imageAsset: selectedImage,
                        stockLabel: selectedStock,
                        isLowStock: selectedStock.contains('LOW') ||
                            selectedStock.contains('LIMITED'),
                        colorways: product.colorways,
                        sizes: sizes.isEmpty ? product.sizes : sizes,
                        materialsDescription: materialsCtrl.text.trim(),
                        shippingDescription: product.shippingDescription,
                      ),
                    );
                    Navigator.pop(ctx);
                    showNShopToast(
                      context,
                      'Updated $name (${formatInr(parsed)})',
                      icon: Icons.check_circle_outline_rounded,
                    );
                  },
                ),
                const SizedBox(height: NShopSpacing.gutterSm),
                NShopSecondaryButton(
                  label: 'Delete product',
                  leadingIcon: Icons.delete_outline_rounded,
                  onTap: () {
                    state.deleteProduct(product.id);
                    Navigator.pop(ctx);
                    showNShopToast(
                      context,
                      'Removed ${product.name} from catalog',
                      icon: Icons.delete_outline_rounded,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddProductSheet() {
    final state = NShopScope.of(context);
    final nameCtrl = TextEditingController();
    final subtitleCtrl = TextEditingController();
    final skuCtrl = TextEditingController(
      text: 'NH-ED1-${(state.products.length + 1).toString().padLeft(2, '0')}',
    );
    final colorwayCtrl = TextEditingController(text: 'Brushed Steel');
    final priceCtrl = TextEditingController(text: '38000');
    final sizesCtrl = TextEditingController(text: '40mm, 42mm');
    final materialsCtrl = TextEditingController(
      text: '316L stainless steel case, sapphire crystal, and regulated automatic movement.',
    );
    ProductCategory selectedCategory = ProductCategory.automatic;
    String selectedImage = _studioImages.first;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: NShopColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(NShopSpacing.radiusLg),
        ),
        side: BorderSide(
          color: NShopColors.onSurface,
          width: NShopSpacing.borderWidth,
        ),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.55,
          maxChildSize: 0.95,
          expand: false,
          builder: (ctx, scrollCtrl) => SingleChildScrollView(
            controller: scrollCtrl,
            padding: EdgeInsets.fromLTRB(
              NShopSpacing.pageMargin,
              NShopSpacing.gutterLg,
              NShopSpacing.pageMargin,
              MediaQuery.viewInsetsOf(ctx).bottom + NShopSpacing.gutterXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Add new timepiece', style: NShopTextStyles.headlineSm),
                const SizedBox(height: 4),
                Text(
                  'Adds directly to the live NShop Horology catalog.',
                  style: NShopTextStyles.bodySm,
                ),
                const SizedBox(height: NShopSpacing.gutterLg),
                Text('Studio watch image', style: NShopTextStyles.labelMd),
                const SizedBox(height: NShopSpacing.gutterXs),
                SizedBox(
                  height: 76,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _studioImages.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: NShopSpacing.gutterSm),
                    itemBuilder: (_, i) {
                      final path = _studioImages[i];
                      final active = path == selectedImage;
                      return GestureDetector(
                        onTap: () => setSheetState(() => selectedImage = path),
                        child: Container(
                          width: 72,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: NShopColors.surfaceContainerLow,
                            borderRadius:
                                BorderRadius.circular(NShopSpacing.radius),
                            border: Border.all(
                              color: active
                                  ? NShopColors.primary
                                  : NShopColors.outlineVariant,
                              width: active ? 2.5 : NShopSpacing.borderWidth,
                            ),
                          ),
                          child: Image.asset(path, fit: BoxFit.contain),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: NShopSpacing.gutterMd),
                Text('Watch name', style: NShopTextStyles.labelMd),
                const SizedBox(height: NShopSpacing.gutterXs),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(hintText: 'e.g. Chronos 42'),
                ),
                const SizedBox(height: NShopSpacing.gutterMd),
                Text('Subtitle', style: NShopTextStyles.labelMd),
                const SizedBox(height: NShopSpacing.gutterXs),
                TextField(
                  controller: subtitleCtrl,
                  decoration: const InputDecoration(
                    hintText: 'e.g. 42mm ceramic bezel automatic',
                  ),
                ),
                const SizedBox(height: NShopSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SKU', style: NShopTextStyles.labelMd),
                          const SizedBox(height: NShopSpacing.gutterXs),
                          TextField(controller: skuCtrl),
                        ],
                      ),
                    ),
                    const SizedBox(width: NShopSpacing.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Price (INR ₹)', style: NShopTextStyles.labelMd),
                          const SizedBox(height: NShopSpacing.gutterXs),
                          TextField(
                            controller: priceCtrl,
                            keyboardType: TextInputType.number,
                            style: NShopTextStyles.monoMd,
                            decoration: const InputDecoration(prefixText: '₹ '),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: NShopSpacing.gutterMd),
                Text('Category', style: NShopTextStyles.labelMd),
                const SizedBox(height: NShopSpacing.gutterXs),
                Wrap(
                  spacing: NShopSpacing.gutterSm,
                  runSpacing: NShopSpacing.gutterSm,
                  children: ProductCategory.values
                      .where((c) => c != ProductCategory.all)
                      .map((cat) {
                    final active = cat == selectedCategory;
                    return ChoiceChip(
                      label: Text(cat.label, style: NShopTextStyles.labelMd),
                      selected: active,
                      selectedColor: NShopColors.primaryContainer,
                      onSelected: (_) =>
                          setSheetState(() => selectedCategory = cat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: NShopSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Colorway', style: NShopTextStyles.labelMd),
                          const SizedBox(height: NShopSpacing.gutterXs),
                          TextField(controller: colorwayCtrl),
                        ],
                      ),
                    ),
                    const SizedBox(width: NShopSpacing.gutterMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Case sizes', style: NShopTextStyles.labelMd),
                          const SizedBox(height: NShopSpacing.gutterXs),
                          TextField(controller: sizesCtrl),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: NShopSpacing.gutterMd),
                Text('Materials & craft', style: NShopTextStyles.labelMd),
                const SizedBox(height: NShopSpacing.gutterXs),
                TextField(controller: materialsCtrl, maxLines: 2),
                const SizedBox(height: NShopSpacing.gutterLg),
                NShopPrimaryButton(
                  label: 'Add product to catalog',
                  leadingIcon: Icons.add_rounded,
                  onTap: () {
                    final name = nameCtrl.text.trim();
                    final parsedPrice = double.tryParse(priceCtrl.text.trim());
                    if (name.isEmpty) {
                      showNShopToast(context, 'Enter a watch name');
                      return;
                    }
                    if (parsedPrice == null || parsedPrice < 0) {
                      showNShopToast(context, 'Enter a valid custom price in INR');
                      return;
                    }
                    final id = name
                        .toLowerCase()
                        .replaceAll(RegExp(r'[^a-z0-9]+'), '-');
                    final sizes = sizesCtrl.text
                        .split(',')
                        .map((s) => s.trim())
                        .where((s) => s.isNotEmpty)
                        .toList();
                    state.addProduct(
                      Product(
                        id: '$id-${DateTime.now().millisecondsSinceEpoch}',
                        sku: skuCtrl.text.trim().isEmpty
                            ? 'NH-ED1-NEW'
                            : skuCtrl.text.trim(),
                        name: name,
                        subtitle: subtitleCtrl.text.trim().isEmpty
                            ? 'Edition 01 studio timepiece'
                            : subtitleCtrl.text.trim(),
                        category: selectedCategory,
                        defaultColorway: colorwayCtrl.text.trim().isEmpty
                            ? 'Brushed Steel'
                            : colorwayCtrl.text.trim(),
                        price: parsedPrice,
                        rating: 5.0,
                        reviewCount: 1,
                        imageAsset: selectedImage,
                        stockLabel: 'NEW ARRIVAL',
                        isLowStock: false,
                        colorways: [
                          ColorwayOption(
                            name: colorwayCtrl.text.trim().isEmpty
                                ? 'Brushed Steel'
                                : colorwayCtrl.text.trim(),
                            color: NShopColors.primary,
                          ),
                        ],
                        sizes: sizes.isEmpty ? ['40mm'] : sizes,
                        materialsDescription: materialsCtrl.text.trim(),
                        shippingDescription:
                            'Insured 2-day express courier with presentation box.',
                      ),
                    );
                    Navigator.pop(ctx);
                    showNShopToast(
                      context,
                      'Added $name (${formatInr(parsedPrice)})',
                      icon: Icons.check_circle_outline_rounded,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final products = state.products;

    if (!state.isAdmin) {
      return Scaffold(
        backgroundColor: NShopColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              NShopContextualBar(
                title: Text(
                  'Admin Studio Login',
                  style: NShopTextStyles.headlineSm,
                ),
              ),
              Expanded(
                child: NShopResponsiveFrame(
                  maxWidth: 460,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(NShopSpacing.pageMargin),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(NShopSpacing.gutterLg),
                          decoration: BoxDecoration(
                            color: NShopColors.primary,
                            borderRadius:
                                BorderRadius.circular(NShopSpacing.radius),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'RESTRICTED ACCESS',
                                style: NShopTextStyles.labelSm.copyWith(
                                  color: NShopColors.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'NShop Catalog & Pricing Admin',
                                style: NShopTextStyles.headlineSm.copyWith(
                                  color: NShopColors.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterXl),
                        Text('Admin email', style: NShopTextStyles.labelMd),
                        const SizedBox(height: NShopSpacing.gutterXs),
                        TextField(
                          controller: _adminEmailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.admin_panel_settings_outlined,
                                size: 20),
                            hintText: 'admin@nshop.studio',
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterLg),
                        Text('Admin password', style: NShopTextStyles.labelMd),
                        const SizedBox(height: NShopSpacing.gutterXs),
                        TextField(
                          controller: _adminPasswordCtrl,
                          obscureText: _obscureAdminPw,
                          decoration: InputDecoration(
                            prefixIcon:
                                const Icon(Icons.lock_outline_rounded, size: 20),
                            hintText: 'Enter admin password',
                            suffixIcon: IconButton(
                              onPressed: () => setState(
                                  () => _obscureAdminPw = !_obscureAdminPw),
                              icon: Icon(
                                _obscureAdminPw
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        if (_adminError != null) ...[
                          const SizedBox(height: NShopSpacing.gutterMd),
                          Text(
                            _adminError!,
                            style: NShopTextStyles.bodySm.copyWith(
                              color: NShopColors.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: NShopSpacing.gutterXl),
                        NShopPrimaryButton(
                          label: 'Sign in to Admin Studio',
                          leadingIcon: Icons.login_rounded,
                          onTap: () {
                            final err = state.signInAsAdmin(
                              email: _adminEmailCtrl.text,
                              password: _adminPasswordCtrl.text,
                            );
                            if (err != null) {
                              setState(() => _adminError = err);
                            } else {
                              setState(() => _adminError = null);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final customers = state.adminCustomers;
    final allOrders = state.adminAllOrders;
    final logins = state.loginHistory;

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            NShopContextualBar(
              title: Text(
                'Admin · Studio Console',
                style: NShopTextStyles.headlineSm,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  NShopIconButton(
                    icon: Icons.refresh_rounded,
                    tooltip: 'Refresh from database',
                    onTap: () async {
                      await state.refreshAdminUsersFromSupabase();
                      if (!context.mounted) return;
                      showNShopToast(context, 'Admin data synced from database');
                    },
                  ),
                  const SizedBox(width: NShopSpacing.gutterSm),
                  GestureDetector(
                    onTap: state.signOutAdmin,
                    child: Text(
                      'Lock',
                      style: NShopTextStyles.labelMd.copyWith(
                        color: NShopColors.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: NShopResponsiveFrame(
                maxWidth: 920,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(NShopSpacing.pageMargin),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Admin KPI Strip
                      Wrap(
                        spacing: NShopSpacing.gutterSm,
                        runSpacing: NShopSpacing.gutterSm,
                        children: [
                          _AdminKpiCard(
                            label: 'REVENUE',
                            value: formatInr(state.adminTotalRevenue),
                          ),
                          _AdminKpiCard(
                            label: 'ORDERS',
                            value: '${allOrders.length}',
                          ),
                          _AdminKpiCard(
                            label: 'USERS',
                            value: '${customers.length}',
                          ),
                          _AdminKpiCard(
                            label: 'LOGINS',
                            value: '${logins.length}',
                          ),
                        ],
                      ),

                      const SizedBox(height: NShopSpacing.gutterLg),

                      // Admin Section Tabs
                      Row(
                        children: [
                          _AdminTabChip(
                            label: 'Catalog',
                            selected: _adminTab == 0,
                            onTap: () => setState(() => _adminTab = 0),
                          ),
                          const SizedBox(width: NShopSpacing.gutterXs),
                          _AdminTabChip(
                            label: 'Orders (${allOrders.length})',
                            selected: _adminTab == 1,
                            onTap: () {
                              setState(() => _adminTab = 1);
                              state.refreshAdminUsersFromSupabase();
                            },
                          ),
                          const SizedBox(width: NShopSpacing.gutterXs),
                          _AdminTabChip(
                            label: 'Coupons & API',
                            selected: _adminTab == 2,
                            onTap: () => setState(() => _adminTab = 2),
                          ),
                          const SizedBox(width: NShopSpacing.gutterXs),
                          _AdminTabChip(
                            label: 'Logins (${logins.length})',
                            selected: _adminTab == 3,
                            onTap: () {
                              setState(() => _adminTab = 3);
                              state.refreshAdminUsersFromSupabase();
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: NShopSpacing.gutterLg),

                      if (_adminTab == 0) ...[
                        // Admin Action Banner
                        Container(
                          padding: const EdgeInsets.all(NShopSpacing.gutterLg),
                          decoration: BoxDecoration(
                            color: NShopColors.primary,
                            borderRadius:
                                BorderRadius.circular(NShopSpacing.radius),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'CATALOG STUDIO',
                                      style: NShopTextStyles.labelSm.copyWith(
                                        color: NShopColors.onPrimaryContainer,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Price & product updates sync to all pages',
                                      style: NShopTextStyles.titleMd.copyWith(
                                        color: NShopColors.onPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: NShopSpacing.gutterMd),
                              NShopPressScale(
                                onTap: _showAddProductSheet,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: NShopSpacing.gutterLg,
                                    vertical: NShopSpacing.gutterSm + 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: NShopColors.surfaceContainerLowest,
                                    borderRadius: BorderRadius.circular(
                                        NShopSpacing.radius),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.add_rounded,
                                        size: 18,
                                        color: NShopColors.primary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Add watch',
                                        style: NShopTextStyles.labelMd.copyWith(
                                          color: NShopColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterXl),
                        Text(
                          'INVENTORY PRICING (${products.length})',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterMd),
                        ...products.map((p) {
                          return Padding(
                            padding: const EdgeInsets.only(
                                bottom: NShopSpacing.gutterSm),
                            child: Container(
                              padding:
                                  const EdgeInsets.all(NShopSpacing.gutterMd),
                              decoration: BoxDecoration(
                                color: NShopColors.surfaceContainerLowest,
                                borderRadius:
                                    BorderRadius.circular(NShopSpacing.radius),
                                border: Border.all(
                                  color: NShopColors.outlineVariant,
                                  width: NShopSpacing.borderWidth,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: NShopColors.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(
                                          NShopSpacing.radiusSm),
                                    ),
                                    child: Image.asset(
                                      p.imageAsset,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterMd),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(p.name,
                                            style: NShopTextStyles.titleMd),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${p.sku} · ${p.category.label} · ${p.stockLabel}',
                                          style: NShopTextStyles.bodySm,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterSm),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        formatInr(p.price),
                                        style: NShopTextStyles.monoMd,
                                      ),
                                      const SizedBox(height: 4),
                                      NShopPressScale(
                                        onTap: () => _showEditProductSheet(p),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: NShopSpacing.gutterSm,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                NShopColors.surfaceContainerLow,
                                            borderRadius: BorderRadius.circular(
                                                NShopSpacing.radiusSm),
                                            border: Border.all(
                                              color: NShopColors.onSurface,
                                            ),
                                          ),
                                          child: Text(
                                            'Edit product',
                                            style: NShopTextStyles.labelSm,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ] else if (_adminTab == 1) ...[
                        Text(
                          'CUSTOMER ORDERS (${allOrders.length})',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterMd),
                        if (allOrders.isEmpty)
                          Container(
                            padding:
                                const EdgeInsets.all(NShopSpacing.gutterXl),
                            decoration: BoxDecoration(
                              color: NShopColors.surfaceContainerLow,
                              borderRadius:
                                  BorderRadius.circular(NShopSpacing.radius),
                              border:
                                  Border.all(color: NShopColors.outlineVariant),
                            ),
                            child: Text(
                              'No orders placed yet. Orders placed by customers appear here with delivery details.',
                              textAlign: TextAlign.center,
                              style: NShopTextStyles.bodyMd,
                            ),
                          )
                        else
                          ...allOrders.map((rec) {
                            final o = rec.order;
                            return Padding(
                              padding: const EdgeInsets.only(
                                  bottom: NShopSpacing.gutterMd),
                              child: Container(
                                padding:
                                    const EdgeInsets.all(NShopSpacing.gutterLg),
                                decoration: BoxDecoration(
                                  color: NShopColors.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(
                                      NShopSpacing.radius),
                                  border: Border.all(
                                    color: NShopColors.outlineVariant,
                                    width: NShopSpacing.borderWidth,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Order ${o.orderNumber}',
                                          style: NShopTextStyles.titleMd,
                                        ),
                                        Text(
                                          formatInr(o.total),
                                          style: NShopTextStyles.monoMd,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${o.productName} · ${o.variantLabel} · Paid via ${o.paymentMethod}',
                                      style: NShopTextStyles.bodyMd,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Customer: ${rec.customerName} (${rec.customerEmail})'
                                      '${rec.phone.isNotEmpty ? ' · ${rec.phone}' : ''}',
                                      style: NShopTextStyles.bodySm,
                                    ),
                                    if (rec.shippingAddress.isNotEmpty)
                                      Text(
                                        'Address: ${rec.shippingAddress}',
                                        style: NShopTextStyles.bodySm,
                                      ),
                                    const SizedBox(height: NShopSpacing.gutterSm),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        'CONFIRMED',
                                        'PACKING',
                                        'SHIPPED',
                                        'DELIVERED',
                                        'CANCELLED',
                                      ].map((st) {
                                        final active = o.statusLabel == st;
                                        return ChoiceChip(
                                          label: Text(st,
                                              style: NShopTextStyles.labelSm),
                                          selected: active,
                                          selectedColor: st == 'CANCELLED'
                                              ? NShopColors.errorContainer
                                              : NShopColors.primaryContainer,
                                          onSelected: (_) {
                                            state.updateOrderStatus(
                                                o.orderNumber, st);
                                            showNShopToast(
                                              context,
                                              (st == 'DELIVERED' ||
                                                      st == 'CANCELLED')
                                                  ? 'Order ${o.orderNumber} $st · Mail sent to ${rec.customerEmail}'
                                                  : 'Order ${o.orderNumber} updated to $st',
                                              icon: (st == 'DELIVERED' ||
                                                      st == 'CANCELLED')
                                                  ? Icons.mark_email_read_outlined
                                                  : Icons.local_shipping_outlined,
                                            );
                                          },
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                      ] else if (_adminTab == 2) ...[
                        // Create Coupon Code Card
                        Text(
                          'CREATE DISCOUNT COUPON',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterSm),
                        Container(
                          padding: const EdgeInsets.all(NShopSpacing.gutterLg),
                          decoration: BoxDecoration(
                            color: NShopColors.surfaceContainerLowest,
                            borderRadius:
                                BorderRadius.circular(NShopSpacing.radius),
                            border: Border.all(
                              color: NShopColors.outlineVariant,
                              width: NShopSpacing.borderWidth,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextField(
                                      controller: _couponCodeCtrl,
                                      textCapitalization:
                                          TextCapitalization.characters,
                                      style: NShopTextStyles.monoMd,
                                      decoration: const InputDecoration(
                                        labelText: 'Coupon code',
                                        hintText: 'VIP20',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterSm),
                                  Expanded(
                                    child: TextField(
                                      controller: _couponPercentCtrl,
                                      keyboardType: TextInputType.number,
                                      style: NShopTextStyles.monoMd,
                                      decoration: const InputDecoration(
                                        labelText: 'Discount %',
                                        hintText: '20',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: NShopSpacing.gutterMd),
                              NShopPrimaryButton(
                                label: 'Create coupon code',
                                leadingIcon: Icons.local_offer_outlined,
                                onTap: () {
                                  final pct = double.tryParse(
                                      _couponPercentCtrl.text.trim());
                                  if (pct == null) {
                                    showNShopToast(
                                        context, 'Enter valid discount %');
                                    return;
                                  }
                                  final err = state.createCouponCode(
                                      _couponCodeCtrl.text, pct);
                                  if (err != null) {
                                    showNShopToast(context, err);
                                    return;
                                  }
                                  final created =
                                      _couponCodeCtrl.text.trim().toUpperCase();
                                  _couponCodeCtrl.clear();
                                  showNShopToast(
                                    context,
                                    'Coupon $created (${pct.toStringAsFixed(0)}% OFF) active',
                                    icon: Icons.check_circle_outline_rounded,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterLg),
                        Text(
                          'ACTIVE COUPONS (${state.couponCodes.length})',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterSm),
                        ...state.couponCodes.entries.map((e) {
                          final pct = (e.value * 100).round();
                          return Padding(
                            padding: const EdgeInsets.only(
                                bottom: NShopSpacing.gutterXs),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: NShopSpacing.gutterMd,
                                vertical: NShopSpacing.gutterSm,
                              ),
                              decoration: BoxDecoration(
                                color: NShopColors.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(
                                    NShopSpacing.radius),
                                border: Border.all(
                                    color: NShopColors.outlineVariant),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Text(e.key,
                                          style: NShopTextStyles.monoMd),
                                      const SizedBox(
                                          width: NShopSpacing.gutterSm),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: NShopColors.primaryContainer,
                                          borderRadius: BorderRadius.circular(
                                              NShopSpacing.radiusFull),
                                        ),
                                        child: Text(
                                          '$pct% OFF',
                                          style: NShopTextStyles.labelSm
                                              .copyWith(
                                            color:
                                                NShopColors.onPrimaryContainer,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 18, color: NShopColors.error),
                                    onPressed: () {
                                      state.deleteCouponCode(e.key);
                                      showNShopToast(
                                          context, 'Removed coupon ${e.key}');
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: NShopSpacing.gutterXl),
                        // Razorpay API Key Setting in Admin
                        Text(
                          'RAZORPAY API KEY ID',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterSm),
                        Container(
                          padding: const EdgeInsets.all(NShopSpacing.gutterLg),
                          decoration: BoxDecoration(
                            color: NShopColors.surfaceContainerLowest,
                            borderRadius:
                                BorderRadius.circular(NShopSpacing.radius),
                            border: Border.all(
                              color: NShopColors.outlineVariant,
                              width: NShopSpacing.borderWidth,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                state.razorpayKeyId.isNotEmpty
                                    ? 'Active Key ID: ${state.razorpayKeyId}'
                                    : 'Using Supabase RAZORPAY_KEY_ID secret (or set below)',
                                style: NShopTextStyles.bodySm,
                              ),
                              const SizedBox(height: NShopSpacing.gutterSm),
                              TextField(
                                controller: _razorpayKeyCtrl,
                                style: NShopTextStyles.monoMd,
                                decoration: const InputDecoration(
                                  labelText: 'Razorpay Key ID',
                                  hintText: 'rzp_test_...',
                                ),
                              ),
                              const SizedBox(height: NShopSpacing.gutterMd),
                              NShopSecondaryButton(
                                label: 'Save Razorpay Key ID',
                                onTap: () {
                                  state.updateRazorpayKeyId(
                                      _razorpayKeyCtrl.text);
                                  showNShopToast(
                                    context,
                                    'Razorpay Key ID saved',
                                    icon: Icons.check_circle_outline_rounded,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        Text(
                          'REGISTERED ACCOUNTS (${customers.length})',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterMd),
                        if (customers.isEmpty)
                          Container(
                            padding:
                                const EdgeInsets.all(NShopSpacing.gutterLg),
                            decoration: BoxDecoration(
                              color: NShopColors.surfaceContainerLow,
                              borderRadius:
                                  BorderRadius.circular(NShopSpacing.radius),
                              border:
                                  Border.all(color: NShopColors.outlineVariant),
                            ),
                            child: Text(
                              'No customer accounts registered in this session yet.',
                              style: NShopTextStyles.bodyMd,
                            ),
                          )
                        else
                          ...customers.map((c) => Padding(
                                padding: const EdgeInsets.only(
                                    bottom: NShopSpacing.gutterSm),
                                child: Container(
                                  padding: const EdgeInsets.all(
                                      NShopSpacing.gutterMd),
                                  decoration: BoxDecoration(
                                    color: NShopColors.surfaceContainerLowest,
                                    borderRadius: BorderRadius.circular(
                                        NShopSpacing.radius),
                                    border: Border.all(
                                        color: NShopColors.outlineVariant),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(c.name,
                                              style: NShopTextStyles.titleMd),
                                          Text(
                                            '${c.orderCount} orders · ${formatInr(c.totalSpent)}',
                                            style: NShopTextStyles.monoMd,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${c.email}${c.phone.isNotEmpty ? ' · ${c.phone}' : ''}',
                                        style: NShopTextStyles.bodySm,
                                      ),
                                      if (c.shippingAddress.isNotEmpty ||
                                          c.city.isNotEmpty)
                                        Text(
                                          '${c.shippingAddress}${c.city.isNotEmpty ? ' · ${c.city}' : ''}',
                                          style: NShopTextStyles.bodySm,
                                        ),
                                    ],
                                  ),
                                ),
                              )),
                        const SizedBox(height: NShopSpacing.gutterXl),
                        Text(
                          'RECENT LOGIN ACTIVITY (${logins.length})',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterMd),
                        if (logins.isEmpty)
                          Container(
                            padding:
                                const EdgeInsets.all(NShopSpacing.gutterLg),
                            decoration: BoxDecoration(
                              color: NShopColors.surfaceContainerLow,
                              borderRadius:
                                  BorderRadius.circular(NShopSpacing.radius),
                              border:
                                  Border.all(color: NShopColors.outlineVariant),
                            ),
                            child: Text(
                              'No user logins recorded yet.',
                              style: NShopTextStyles.bodyMd,
                            ),
                          )
                        else
                          ...logins.map((l) => Padding(
                                padding: const EdgeInsets.only(
                                    bottom: NShopSpacing.gutterXs),
                                child: Container(
                                  padding: const EdgeInsets.all(
                                      NShopSpacing.gutterMd),
                                  decoration: BoxDecoration(
                                    color: NShopColors.surfaceContainerLowest,
                                    borderRadius: BorderRadius.circular(
                                        NShopSpacing.radius),
                                    border: Border.all(
                                        color: NShopColors.outlineVariant),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(l.name,
                                                style: NShopTextStyles.labelLg),
                                            Text(
                                              '${l.email} · ${l.method}',
                                              style: NShopTextStyles.bodySm,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        l.timestampLabel,
                                        style: NShopTextStyles.labelSm,
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminKpiCard extends StatelessWidget {
  const _AdminKpiCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 140),
      padding: const EdgeInsets.symmetric(
        horizontal: NShopSpacing.gutterMd,
        vertical: NShopSpacing.gutterSm + 2,
      ),
      decoration: BoxDecoration(
        color: NShopColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(NShopSpacing.radius),
        border: Border.all(
          color: NShopColors.outlineVariant,
          width: NShopSpacing.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: NShopTextStyles.labelSm.copyWith(
              color: NShopColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(value, style: NShopTextStyles.monoHeadlineSm),
        ],
      ),
    );
  }
}

class _AdminTabChip extends StatelessWidget {
  const _AdminTabChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: NShopPressScale(
        onTap: onTap,
        child: AnimatedContainer(
          duration: NShopMotion.stateChange,
          padding: const EdgeInsets.symmetric(vertical: NShopSpacing.gutterSm),
          decoration: BoxDecoration(
            color: selected
                ? NShopColors.primary
                : NShopColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(NShopSpacing.radius),
            border: Border.all(
              color: selected ? NShopColors.primary : NShopColors.outlineVariant,
              width: NShopSpacing.borderWidth,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: NShopTextStyles.labelMd.copyWith(
              color: selected ? NShopColors.onPrimary : NShopColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
