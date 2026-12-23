import 'package:flutter/material.dart';
import '../models/nshop_models.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'bag_screen.dart';
import 'login_screen.dart';
import 'notifications_screen.dart';
import 'onboarding_screen.dart';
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
          onBackTap: () => Navigator.of(context).canPop()
              ? Navigator.of(context).pop()
              : Navigator.of(context).pushReplacement(
                  nshopRoute<void>(const NShopOnboardingScreen()),
                ),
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
                            hintText:
                                'Search chronographs, automatics, field...',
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
            maxWidth: 1120,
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
                  const NShopAnimatedBrandHeader(),
                  const SizedBox(height: NShopSpacing.gutterLg),
                  // Editorial Hero Drop Card (Split on Website, Stacked on Mobile)
                  NShopStaggerEntrance(
                    index: 0,
                    child: LayoutBuilder(
                      builder: (context, heroConstraints) {
                        final isDesktopHero = heroConstraints.maxWidth >= 720;
                        final badge = Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: NShopSpacing.gutterSm,
                            vertical: NShopSpacing.gutterXs,
                          ),
                          decoration: BoxDecoration(
                            color: NShopColors.secondary,
                            borderRadius:
                                BorderRadius.circular(NShopSpacing.radiusFull),
                          ),
                          child: Text(
                            'EDITION 01 · 10 WATCHES',
                            style: NShopTextStyles.labelSm.copyWith(
                              color: NShopColors.onSecondary,
                            ),
                          ),
                        );

                        final copyBlock = Padding(
                          padding: EdgeInsets.all(
                            isDesktopHero
                                ? NShopSpacing.section
                                : NShopSpacing.gutterLg,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (isDesktopHero) ...[
                                badge,
                                const SizedBox(height: NShopSpacing.gutterLg),
                              ],
                              Text(
                                'NShop Horology · Edition 01',
                                style: isDesktopHero
                                    ? NShopTextStyles.displayLg
                                    : NShopTextStyles.displayLgMobile,
                              ),
                              const SizedBox(height: NShopSpacing.gutterSm),
                              Text(
                                'Ten numbered watches crafted in brushed steel & Grade 2 titanium.',
                                style: NShopTextStyles.bodyMd.copyWith(
                                  color: NShopColors.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: NShopSpacing.gutterLg),
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: NShopSpacing.gutterSm,
                                runSpacing: NShopSpacing.gutterSm,
                                children: [
                                  Text(
                                    'From ${formatInr(26500)}',
                                    style: NShopTextStyles.monoMd,
                                  ),
                                  Wrap(
                                    spacing: NShopSpacing.gutterSm,
                                    runSpacing: NShopSpacing.gutterSm,
                                    children: [
                                      if (!state.isSignedIn)
                                        NShopSecondaryButton(
                                          label: 'Sign in',
                                          expand: false,
                                          onTap: () => Navigator.of(context).push(
                                            nshopRoute<void>(
                                                const NShopLoginScreen()),
                                          ),
                                        ),
                                      NShopPrimaryButton(
                                        label: '3D Showcase',
                                        trailingIcon: Icons.arrow_forward_rounded,
                                        expand: false,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: NShopSpacing.gutterLg,
                                          vertical: NShopSpacing.gutterSm,
                                        ),
                                        onTap: () => Navigator.of(context).push(
                                          nshopRoute<void>(
                                              const NShopOnboardingScreen()),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );

                        return Container(
                          decoration: BoxDecoration(
                            color: NShopColors.surfaceContainerLowest,
                            borderRadius:
                                BorderRadius.circular(NShopSpacing.radius),
                            border: Border.all(
                              color: NShopColors.onSurface,
                              width: NShopSpacing.borderWidth,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: isDesktopHero
                              ? IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(flex: 5, child: copyBlock),
                                      const Expanded(
                                        flex: 6,
                                        child: ColoredBox(
                                          color: NShopColors.primary,
                                          child: Padding(
                                            padding: EdgeInsets.all(24),
                                            child: AspectRatio(
                                              aspectRatio: 16 / 10,
                                              child: NShopHeroImage(
                                                assetPath:
                                                    'assets/images/watch_01_chrono38.png',
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Stack(
                                      children: [
                                        const ColoredBox(
                                          color: NShopColors.primary,
                                          child: Padding(
                                            padding: EdgeInsets.all(16),
                                            child: AspectRatio(
                                              aspectRatio: 16 / 10,
                                              child: NShopHeroImage(
                                                assetPath:
                                                    'assets/images/watch_01_chrono38.png',
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: NShopSpacing.gutterMd,
                                          left: NShopSpacing.gutterMd,
                                          child: badge,
                                        ),
                                      ],
                                    ),
                                    copyBlock,
                                  ],
                                ),
                        );
                      },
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
                            onToggleLike: () {
                              if (!requireNShopLogin(context,
                                  action: 'like timepieces')) {
                                return;
                              }
                              state.toggleWishlist(product.id);
                            },
                            onQuickAdd: () {
                              if (!requireNShopLogin(context,
                                  action: 'add timepieces to your bag')) {
                                return;
                              }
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

                const SizedBox(height: NShopSpacing.section),

                // Editorial Studio Craft Strip & Website Footer
                LayoutBuilder(
                  builder: (context, footerConstraints) {
                    final wide = footerConstraints.maxWidth >= 720;
                    final pillars = [
                      (
                        Icons.local_shipping_outlined,
                        '2-Day Express',
                        'Complimentary courier on orders over ${formatInr(15000)}.'
                      ),
                      (
                        Icons.verified_outlined,
                        'Numbered Edition 01',
                        'Ten precision-assembled mechanical and chronograph timepieces.'
                      ),
                      (
                        Icons.autorenew_rounded,
                        '30-Day Returns',
                        'Free studio exchanges in original packaging.'
                      ),
                    ];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (wide)
                          Row(
                            children: pillars
                                .map((p) => Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right: p == pillars.last
                                              ? 0
                                              : NShopSpacing.gutterMd,
                                        ),
                                        child: _StudioPillarCard(
                                          icon: p.$1,
                                          title: p.$2,
                                          subtitle: p.$3,
                                        ),
                                      ),
                                    ))
                                .toList(),
                          )
                        else
                          Column(
                            children: pillars
                                .map((p) => Padding(
                                      padding: const EdgeInsets.only(
                                          bottom: NShopSpacing.gutterSm),
                                      child: _StudioPillarCard(
                                        icon: p.$1,
                                        title: p.$2,
                                        subtitle: p.$3,
                                      ),
                                    ))
                                .toList(),
                          ),
                        const SizedBox(height: NShopSpacing.gutterXl),
                        const Divider(color: NShopColors.outlineVariant),
                        const SizedBox(height: NShopSpacing.gutterMd),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'NShop Horology · Edition 01',
                                overflow: TextOverflow.ellipsis,
                                style: NShopTextStyles.bodySm,
                              ),
                            ),
                            Text(
                              '© 2026 NShop',
                              style: NShopTextStyles.labelSm.copyWith(
                                color: NShopColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ],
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
                          child: Container(
                            color: NShopColors.surfaceContainerLow,
                            padding: const EdgeInsets.all(NShopSpacing.gutterSm),
                            child: Image.asset(
                              product.imageAsset,
                              fit: BoxFit.contain,
                              cacheWidth: 540,
                            ),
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
                              formatInr(product.price),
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

class _StudioPillarCard extends StatelessWidget {
  const _StudioPillarCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(NShopSpacing.gutterLg),
      decoration: BoxDecoration(
        color: NShopColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(NShopSpacing.radius),
        border: Border.all(
          color: NShopColors.outlineVariant,
          width: NShopSpacing.borderWidth,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: NShopColors.primary),
          const SizedBox(width: NShopSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: NShopTextStyles.titleMd),
                const SizedBox(height: 2),
                Text(subtitle, style: NShopTextStyles.bodySm),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
