import 'package:flutter/material.dart';
import '../models/nshop_models.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'bag_screen.dart';
import 'checkout_screen.dart';
import 'login_screen.dart';

class NShopProductDetailScreen extends StatefulWidget {
  const NShopProductDetailScreen({
    super.key,
    required this.product,
    this.showBackButton = true,
    this.onBack,
  });

  final Product product;
  final bool showBackButton;
  final VoidCallback? onBack;

  @override
  State<NShopProductDetailScreen> createState() =>
      _NShopProductDetailScreenState();
}

class _NShopProductDetailScreenState extends State<NShopProductDetailScreen> {
  late String _selectedColorway;
  late String _selectedSize;
  bool _zoomed = false;
  bool _materialsExpanded = true;
  bool _shippingExpanded = false;
  bool _addedFeedback = false;

  @override
  void initState() {
    super.initState();
    _selectedColorway = widget.product.defaultColorway;
    _selectedSize = widget.product.sizes.contains('US 9')
        ? 'US 9'
        : widget.product.sizes.first;
  }

  void _showSizeGuideSheet() {
    showModalBottomSheet<void>(
      context: context,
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
      builder: (ctx) {
        const rows = [
          ('US 8', 'EU 41', '26.0 cm'),
          ('US 8.5', 'EU 42', '26.5 cm'),
          ('US 9', 'EU 42.5', '27.0 cm'),
          ('US 9.5', 'EU 43', '27.5 cm'),
          ('US 10', 'EU 44', '28.0 cm'),
          ('US 11', 'EU 45', '29.0 cm'),
        ];
        return Padding(
          padding: const EdgeInsets.all(NShopSpacing.pageMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Size guide', style: NShopTextStyles.headlineSm),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Text(
                'True to size · Free 30-day studio exchanges',
                style: NShopTextStyles.bodySm,
              ),
              const SizedBox(height: NShopSpacing.gutterMd),
              Container(
                decoration: BoxDecoration(
                  color: NShopColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(NShopSpacing.radius),
                  border: Border.all(
                    color: NShopColors.outlineVariant,
                    width: NShopSpacing.borderWidth,
                  ),
                ),
                child: Column(
                  children: rows.map((r) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: NShopSpacing.gutterLg,
                        vertical: NShopSpacing.gutterSm,
                      ),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: NShopColors.outlineVariant),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(r.$1, style: NShopTextStyles.labelSm),
                          Text(r.$2, style: NShopTextStyles.bodySm),
                          Text(r.$3, style: NShopTextStyles.monoMd),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: NShopSpacing.gutterLg),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final product = state.getById(widget.product.id) ?? widget.product;
    final isLiked = state.isWishlisted(product.id);

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Contextual Detail Header
            Container(
              decoration: const BoxDecoration(
                color: NShopColors.surface,
                border: Border(
                  bottom: BorderSide(
                    color: NShopColors.outlineVariant,
                    width: NShopSpacing.borderWidth,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: NShopSpacing.pageMargin,
                vertical: NShopSpacing.gutterMd,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (widget.showBackButton)
                    NShopIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Back to storefront',
                      onTap: widget.onBack ?? () => Navigator.of(context).pop(),
                    )
                  else
                    const SizedBox(width: 40),
                  Text(
                    'SKU ${product.sku}',
                    style: NShopTextStyles.labelSm.copyWith(
                      color: NShopColors.onSurfaceVariant,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      NShopIconButton(
                        icon: Icons.shopping_bag_outlined,
                        tooltip: 'View bag',
                        badgeCount: state.bagCount,
                        onTap: () => Navigator.of(context).push(
                          nshopRoute<void>(const NShopBagScreen()),
                        ),
                      ),
                      const SizedBox(width: NShopSpacing.gutterSm),
                      NShopHeartButton(
                        isLiked: isLiked,
                        size: 40,
                        iconSize: 20,
                        borderRadius: NShopSpacing.radius,
                        onTap: () {
                          if (!requireNShopLogin(context,
                              action: 'like timepieces')) {
                            return;
                          }
                          state.toggleWishlist(product.id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Scrollable Body (2-Column Website Layout on Wide Screens)
            Expanded(
              child: NShopResponsiveFrame(
                maxWidth: 1080,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 780;

                    final mediaCard = NShopStaggerEntrance(
                      index: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: NShopColors.surfaceContainerLow,
                          borderRadius:
                              BorderRadius.circular(NShopSpacing.radius),
                          border: Border.all(
                            color: NShopColors.onSurface,
                            width: NShopSpacing.borderWidth,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: [
                            AspectRatio(
                              aspectRatio: 1,
                              child: ClipRect(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Hero(
                                    tag: widget.onBack == null
                                        ? 'product-${product.id}'
                                        : 'shell-product-${product.id}',
                                    child: NShopHeroImage(
                                      assetPath: product.imageAsset,
                                      fit: BoxFit.contain,
                                      zoomed: _zoomed,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: NShopSpacing.gutterMd,
                              right: NShopSpacing.gutterMd,
                              bottom: NShopSpacing.gutterMd,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: NShopSpacing.gutterSm,
                                      vertical: NShopSpacing.gutterXs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: NShopColors.surfaceContainerLowest,
                                      borderRadius: BorderRadius.circular(
                                          NShopSpacing.radiusFull),
                                      border: Border.all(
                                        color: NShopColors.onSurface,
                                      ),
                                    ),
                                    child: Text(
                                      product.stockLabel,
                                      style: NShopTextStyles.labelSm,
                                    ),
                                  ),
                                  NShopPressScale(
                                    pressedScale: 0.92,
                                    onTap: () =>
                                        setState(() => _zoomed = !_zoomed),
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color:
                                            NShopColors.surfaceContainerLowest,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: NShopColors.onSurface,
                                        ),
                                      ),
                                      child: Icon(
                                        _zoomed
                                            ? Icons.zoom_out_rounded
                                            : Icons.zoom_in_rounded,
                                        size: 18,
                                        color: NShopColors.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );

                    final detailsColumn = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Title, Rating & Price
                        NShopStaggerEntrance(
                          index: 1,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: NShopTextStyles.headlineLg,
                                        ),
                                        const SizedBox(
                                            height: NShopSpacing.gutterXs),
                                        Text(
                                          product.subtitle,
                                          style: NShopTextStyles.bodyMd
                                              .copyWith(
                                            color: NShopColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterMd),
                                  Text(
                                    formatInr(product.price),
                                    style: NShopTextStyles.monoHeadlineMd,
                                  ),
                                ],
                              ),
                              const SizedBox(height: NShopSpacing.gutterSm),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 16,
                                    color: NShopColors.secondary,
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterXs),
                                  Text(
                                    '${product.rating}',
                                    style: NShopTextStyles.labelSm,
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterSm),
                                  Text(
                                    '(${product.reviewCount} verified reviews)',
                                    style: NShopTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: NShopSpacing.gutterXl),

                        // Colorway Selector
                        NShopStaggerEntrance(
                          index: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Colorway',
                                      style: NShopTextStyles.labelMd),
                                  Text(
                                    _selectedColorway,
                                    style: NShopTextStyles.bodySm,
                                  ),
                                ],
                              ),
                              const SizedBox(height: NShopSpacing.gutterSm),
                              Row(
                                children: product.colorways.map((c) {
                                  final selected = c.name == _selectedColorway;
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                        right: NShopSpacing.gutterMd),
                                    child: NShopPressScale(
                                      pressedScale: 0.92,
                                      onTap: () => setState(
                                          () => _selectedColorway = c.name),
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: selected
                                                ? NShopColors.onSurface
                                                : Colors.transparent,
                                            width: 2,
                                          ),
                                        ),
                                        child: Container(
                                          width: 34,
                                          height: 34,
                                          decoration: BoxDecoration(
                                            color: c.color,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: selected
                                                  ? NShopColors.onSurface
                                                  : NShopColors.outlineVariant,
                                              width: NShopSpacing.borderWidth,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: NShopSpacing.gutterXl),

                        // Size Selector Grid
                        NShopStaggerEntrance(
                          index: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Select case size',
                                      style: NShopTextStyles.labelMd),
                                  GestureDetector(
                                    onTap: _showSizeGuideSheet,
                                    child: Text(
                                      'Size guide',
                                      style: NShopTextStyles.labelMd.copyWith(
                                        color: NShopColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: NShopSpacing.gutterSm),
                              GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: product.sizes.length,
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: NShopSpacing.gutterSm,
                                  mainAxisSpacing: NShopSpacing.gutterSm,
                                  childAspectRatio: 2.3,
                                ),
                                itemBuilder: (context, index) {
                                  final size = product.sizes[index];
                                  final selected = size == _selectedSize;
                                  return NShopPressScale(
                                    pressedScale: 0.96,
                                    onTap: () =>
                                        setState(() => _selectedSize = size),
                                    child: AnimatedContainer(
                                      duration: NShopMotion.stateChange,
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? NShopColors.primary
                                            : NShopColors
                                                .surfaceContainerLowest,
                                        borderRadius: BorderRadius.circular(
                                            NShopSpacing.radius),
                                        border: Border.all(
                                          color: selected
                                              ? NShopColors.primary
                                              : NShopColors.outlineVariant,
                                          width: NShopSpacing.borderWidth,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        size,
                                        style: NShopTextStyles.labelSm.copyWith(
                                          color: selected
                                              ? NShopColors.onPrimary
                                              : NShopColors.onSurface,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: NShopSpacing.gutterXl),

                        // Expandable Spec Accordions
                        Container(
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: NShopColors.outlineVariant,
                                width: NShopSpacing.borderWidth,
                              ),
                            ),
                          ),
                          child: Column(
                            children: [
                              _SpecAccordion(
                                title: 'Materials & craft',
                                body: product.materialsDescription,
                                expanded: _materialsExpanded,
                                onToggle: () => setState(() =>
                                    _materialsExpanded = !_materialsExpanded),
                              ),
                              _SpecAccordion(
                                title: 'Shipping & returns',
                                body: product.shippingDescription,
                                expanded: _shippingExpanded,
                                onToggle: () => setState(() =>
                                    _shippingExpanded = !_shippingExpanded),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterLg),
                        // Atelier Authenticity & Warranty Strip
                        Container(
                          padding: const EdgeInsets.all(NShopSpacing.gutterMd),
                          decoration: BoxDecoration(
                            color: NShopColors.surfaceContainerLow,
                            borderRadius:
                                BorderRadius.circular(NShopSpacing.radius),
                            border: Border.all(
                              color: NShopColors.outlineVariant,
                              width: NShopSpacing.borderWidth,
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.verified_user_outlined,
                                size: 20,
                                color: NShopColors.primary,
                              ),
                              const SizedBox(width: NShopSpacing.gutterMd),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '2-Year Atelier Warranty',
                                      style: NShopTextStyles.labelMd,
                                    ),
                                    Text(
                                      'Individually numbered caseback · Insured courier',
                                      style: NShopTextStyles.bodySm,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterXl),
                        Text(
                          'MORE FROM EDITION 01',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterSm),
                        SizedBox(
                          height: 128,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: state.products
                                .where((p) => p.id != product.id)
                                .length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: NShopSpacing.gutterSm),
                            itemBuilder: (_, idx) {
                              final others = state.products
                                  .where((p) => p.id != product.id)
                                  .toList();
                              final other = others[idx];
                              return NShopPressScale(
                                onTap: () => Navigator.of(context).pushReplacement(
                                  nshopRoute<void>(
                                    NShopProductDetailScreen(product: other),
                                  ),
                                ),
                                child: Container(
                                  width: 148,
                                  padding: const EdgeInsets.all(
                                      NShopSpacing.gutterSm),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Center(
                                          child: Image.asset(
                                            other.imageAsset,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        other.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: NShopTextStyles.labelMd,
                                      ),
                                      Text(
                                        formatInr(other.price),
                                        style: NShopTextStyles.labelSm.copyWith(
                                          color: NShopColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        NShopSpacing.pageMargin,
                        NShopSpacing.gutterLg,
                        NShopSpacing.pageMargin,
                        NShopSpacing.gutterXl,
                      ),
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 5, child: mediaCard),
                                const SizedBox(width: NShopSpacing.section),
                                Expanded(flex: 6, child: detailsColumn),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                mediaCard,
                                const SizedBox(height: NShopSpacing.gutterXl),
                                detailsColumn,
                              ],
                            ),
                    );
                  },
                ),
              ),
            ),

            // Sticky Bottom Purchase Bar
            Container(
              decoration: const BoxDecoration(
                color: NShopColors.surfaceContainerLowest,
                border: Border(
                  top: BorderSide(
                    color: NShopColors.onSurface,
                    width: NShopSpacing.borderWidth,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: NShopSpacing.pageMargin,
                vertical: NShopSpacing.gutterMd,
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Total', style: NShopTextStyles.bodySm),
                      Text(
                        formatInr(product.price),
                        style: NShopTextStyles.monoHeadlineSm,
                      ),
                    ],
                  ),
                  const SizedBox(width: NShopSpacing.gutterMd),
                  Expanded(
                    child: NShopSecondaryButton(
                      label: _addedFeedback ? 'Added' : 'Add to bag',
                      leadingIcon: _addedFeedback
                          ? Icons.check_rounded
                          : Icons.shopping_bag_outlined,
                      onTap: () {
                        if (!requireNShopLogin(context,
                            action: 'add timepieces to your bag')) {
                          return;
                        }
                        state.addToBag(
                          product,
                          colorway: _selectedColorway,
                          size: _selectedSize,
                        );
                        setState(() => _addedFeedback = true);
                        showNShopToast(
                          context,
                          'Added ${product.name} ($_selectedSize) to bag',
                          actionLabel: 'View bag',
                          onAction: () => Navigator.of(context).push(
                            nshopRoute<void>(const NShopBagScreen()),
                          ),
                        );
                        Future.delayed(const Duration(milliseconds: 1200), () {
                          if (mounted) setState(() => _addedFeedback = false);
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: NShopSpacing.gutterSm),
                  Expanded(
                    child: NShopPrimaryButton(
                      label: 'Buy now',
                      leadingIcon: Icons.flash_on_rounded,
                      padding: const EdgeInsets.symmetric(
                        horizontal: NShopSpacing.gutterMd,
                        vertical: NShopSpacing.gutterMd,
                      ),
                      onTap: () {
                        if (!requireNShopLogin(context,
                            action: 'buy timepieces')) {
                          return;
                        }
                        state.addToBag(
                          product,
                          colorway: _selectedColorway,
                          size: _selectedSize,
                        );
                        Navigator.of(context).push(
                          nshopRoute<void>(const NShopCheckoutScreen()),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecAccordion extends StatelessWidget {
  const _SpecAccordion({
    required this.title,
    required this.body,
    required this.expanded,
    required this.onToggle,
  });

  final String title;
  final String body;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: NShopColors.outlineVariant,
            width: NShopSpacing.borderWidth,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  vertical: NShopSpacing.gutterLg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(title, style: NShopTextStyles.titleMd),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0.0,
                    duration: NShopMotion.surfaceEnter,
                    curve: NShopMotion.easeStateChange,
                    child: const Icon(
                      Icons.expand_more_rounded,
                      size: 20,
                      color: NShopColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Padding(
              padding: const EdgeInsets.only(bottom: NShopSpacing.gutterLg),
              child: Text(
                body,
                style: NShopTextStyles.bodyMd.copyWith(
                  color: NShopColors.onSurfaceVariant,
                ),
              ),
            ),
            crossFadeState:
                expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: NShopMotion.surfaceEnter,
          ),
        ],
      ),
    );
  }
}
