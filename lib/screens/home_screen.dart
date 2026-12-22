import 'package:flutter/material.dart';
import '../models/nshop_models.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'bag_screen.dart';
import 'notifications_screen.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';

class NShopHomeScreen extends StatefulWidget {
  const NShopHomeScreen({super.key});

  @override
  State<NShopHomeScreen> createState() => _NShopHomeScreenState();
}

class _NShopHomeScreenState extends State<NShopHomeScreen> {
  ProductCategory _selectedCategory = ProductCategory.all;
  bool _showSearchDrawer = false;
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openProduct(Product product) {
    Navigator.of(context).push(
      nshopRoute<void>(NShopProductDetailScreen(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final filtered = state.products.where((p) {
      final matchesCat =
          _selectedCategory == ProductCategory.all || p.category == _selectedCategory;
      final q = _query.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.defaultColorway.toLowerCase().contains(q) ||
          p.subtitle.toLowerCase().contains(q);
      return matchesCat && matchesQuery;
    }).toList();

    return Column(
      children: [
        NShopTopBar(
          title: 'NShop',
          onSearchTap: () => setState(() => _showSearchDrawer = !_showSearchDrawer),
          onNotificationsTap: () => Navigator.of(context).push(
            nshopRoute<void>(const NShopNotificationsScreen()),
          ),
          onBagTap: () => Navigator.of(context).push(
            nshopRoute<void>(const NShopBagScreen()),
          ),
        ),

        // Expandable Search Bar
        AnimatedSize(
          duration: NShopMotion.surfaceEnter,
          curve: NShopMotion.easeDrawerSlide,
          child: _showSearchDrawer
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: NShopSpacing.pageMargin,
                    vertical: NShopSpacing.gutterMd,
                  ),
                  decoration: const BoxDecoration(
                    color: NShopColors.surfaceContainerLow,
                    border: Border(
                      bottom: BorderSide(
                        color: NShopColors.outlineVariant,
                        width: NShopSpacing.borderWidth,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (v) => setState(() => _query = v),
                          style: NShopTextStyles.bodyMd,
                          decoration: const InputDecoration(
                            hintText: 'Search sneakers, audio, jackets...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: NShopColors.onSurfaceVariant,
                            ),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: NShopSpacing.gutterMd,
                              vertical: NShopSpacing.gutterSm,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: NShopSpacing.gutterSm),
                      NShopIconButton(
                        icon: Icons.tune_rounded,
                        tooltip: 'Full search & filters',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const NShopSearchScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),

        Expanded(
          child: NShopResponsiveFrame(
            maxWidth: 1040,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                NShopSpacing.pageMargin,
                NShopSpacing.gutterLg,
                NShopSpacing.pageMargin,
                NShopSpacing.gutterXl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                // Editorial Hero Drop Card
                NShopStaggerEntrance(
                  index: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: NShopColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(NShopSpacing.radius),
                      border: Border.all(
                        color: NShopColors.onSurface,
                        width: NShopSpacing.borderWidth,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Stack(
                          children: [
                            const AspectRatio(
                              aspectRatio: 16 / 10,
                              child: NShopHeroImage(
                                assetPath: 'assets/images/hero_drop_banner.jpg',
                              ),
                            ),
                            Positioned(
                              top: NShopSpacing.gutterMd,
                              left: NShopSpacing.gutterMd,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: NShopSpacing.gutterSm,
                                  vertical: NShopSpacing.gutterXs,
                                ),
                                decoration: BoxDecoration(
                                  color: NShopColors.secondary,
                                  borderRadius: BorderRadius.circular(
                                      NShopSpacing.radiusFull),
                                ),
                                child: Text(
                                  'DROP 04 · LIVE',
                                  style: NShopTextStyles.labelSm.copyWith(
                                    color: NShopColors.onSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.all(NShopSpacing.gutterLg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Forest & Studio Essentials',
                                style: NShopTextStyles.displayLgMobile,
                              ),
                              const SizedBox(height: NShopSpacing.gutterXs),
                              Text(
                                'Four tactile releases engineered for daily transit.',
                                style: NShopTextStyles.bodyMd.copyWith(
                                  color: NShopColors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: NShopSpacing.gutterMd),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'From \$185.00',
                                      overflow: TextOverflow.ellipsis,
                                      style: NShopTextStyles.monoMd,
                                    ),
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterSm),
                                  NShopPrimaryButton(
                                    label: 'Explore drop',
                                    trailingIcon: Icons.arrow_forward_rounded,
                                    expand: false,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: NShopSpacing.gutterLg,
                                      vertical: NShopSpacing.gutterSm,
                                    ),
                                    onTap: () => _openProduct(state.products.first),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: NShopSpacing.gutterXl),

                // Horizontal Category Filter Pills
                NShopStaggerEntrance(
                  index: 1,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ProductCategory.values.map((cat) {
                        final selected = cat == _selectedCategory;
                        final label = cat == ProductCategory.all
                            ? 'All (${state.products.length})'
                            : cat.label;
                        return Padding(
                          padding: const EdgeInsets.only(right: NShopSpacing.gutterSm),
                          child: NShopPressScale(
                            pressedScale: 0.96,
                            onTap: () => setState(() => _selectedCategory = cat),
                            child: AnimatedContainer(
                              duration: NShopMotion.stateChange,
                              padding: const EdgeInsets.symmetric(
                                horizontal: NShopSpacing.gutterLg,
                                vertical: NShopSpacing.gutterSm,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? NShopColors.primary
                                    : NShopColors.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(
                                    NShopSpacing.radiusFull),
                                border: Border.all(
                                  color: selected
                                      ? NShopColors.primary
                                      : NShopColors.outlineVariant,
                                  width: NShopSpacing.borderWidth,
                                ),
                              ),
                              child: Text(
                                label,
                                style: NShopTextStyles.labelMd.copyWith(
                                  color: selected
                                      ? NShopColors.onPrimary
                                      : NShopColors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: NShopSpacing.gutterXl),

                // Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Curated releases',
                        overflow: TextOverflow.ellipsis,
                        style: NShopTextStyles.headlineSm,
                      ),
                    ),
                    const SizedBox(width: NShopSpacing.gutterSm),
                    Text(
                      '${filtered.length} ${filtered.length == 1 ? 'ITEM' : 'ITEMS'}',
                      style: NShopTextStyles.labelSm.copyWith(
                        color: NShopColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: NShopSpacing.gutterMd),

                // 2-to-4 Column Responsive Product Grid with parallel & hover animations
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 860
                        ? 4
                        : constraints.maxWidth >= 560
                            ? 3
                            : 2;
                    return AnimatedSwitcher(
                      duration: NShopMotion.surfaceEnter,
                      switchInCurve: NShopMotion.easeDrawerSlide,
                      child: GridView.builder(
                        key: ValueKey('${_selectedCategory.key}-${filtered.length}'),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filtered.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          crossAxisSpacing: NShopSpacing.gutterLg,
                          mainAxisSpacing: NShopSpacing.gutterLg,
                          childAspectRatio: 0.56,
                        ),
                        itemBuilder: (context, index) {
                          final product = filtered[index];
                          return _ProductGridCard(
                            product: product,
                            index: index,
                            isLiked: state.isWishlisted(product.id),
                            onTap: () => _openProduct(product),
                            onToggleLike: () => state.toggleWishlist(product.id),
                            onQuickAdd: () {
                              state.addToBag(product);
                              showNShopToast(
                                context,
                                'Added ${product.name} to bag',
                                actionLabel: 'View bag',
                                onAction: () => Navigator.of(context).push(
                                  nshopRoute<void>(const NShopBagScreen()),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        ),
      ],
    );
  }
}

class _ProductGridCard extends StatefulWidget {
  const _ProductGridCard({
    required this.product,
    required this.index,
    required this.isLiked,
    required this.onTap,
    required this.onToggleLike,
    required this.onQuickAdd,
  });

  final Product product;
  final int index;
  final bool isLiked;
  final VoidCallback onTap;
  final VoidCallback onToggleLike;
  final VoidCallback onQuickAdd;

  @override
  State<_ProductGridCard> createState() => _ProductGridCardState();
}

class _ProductGridCardState extends State<_ProductGridCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    return NShopStaggerEntrance(
      index: widget.index + 1,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: NShopPressScale(
          onTap: widget.onTap,
          pressedScale: 0.98,
          child: AnimatedContainer(
            duration: reduceMotion ? Duration.zero : NShopMotion.surfaceEnter,
            curve: NShopMotion.easeDrawerSlide,
            transform: Matrix4.translationValues(
              0,
              _hovered && !reduceMotion ? -3 : 0,
              0,
            ),
            decoration: BoxDecoration(
              color: NShopColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(NShopSpacing.radius),
              border: Border.all(
                color: _hovered
                    ? NShopColors.onSurface
                    : NShopColors.outlineVariant,
                width: NShopSpacing.borderWidth,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'product-${product.id}',
                        child: AnimatedScale(
                          scale: _hovered && !reduceMotion ? 1.05 : 1.0,
                          duration: NShopMotion.drawerSlide,
                          curve: NShopMotion.easeDrawerSlide,
                          child: Image.asset(
                            product.imageAsset,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: NShopSpacing.gutterSm,
                        right: NShopSpacing.gutterSm,
                        child: NShopHeartButton(
                          isLiked: widget.isLiked,
                          onTap: widget.onToggleLike,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(NShopSpacing.gutterMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: NShopTextStyles.titleMd,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              product.defaultColorway,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: NShopTextStyles.bodySm,
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '\$${product.price.toStringAsFixed(0)}',
                              style: NShopTextStyles.monoMd,
                            ),
                            NShopPressScale(
                              pressedScale: 0.90,
                              onTap: widget.onQuickAdd,
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: _hovered
                                      ? NShopColors.primary
                                      : NShopColors.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(
                                      NShopSpacing.radius),
                                  border: Border.all(
                                    color: _hovered
                                        ? NShopColors.primary
                                        : NShopColors.onSurface,
                                    width: NShopSpacing.borderWidth,
                                  ),
                                ),
                                child: Icon(
                                  Icons.add_rounded,
                                  size: 18,
                                  color: _hovered
                                      ? NShopColors.onPrimary
                                      : NShopColors.onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
