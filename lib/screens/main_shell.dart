import 'package:flutter/material.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import 'home_screen.dart';
import 'product_detail_screen.dart';
import 'settings_screen.dart';
import 'wishlist_screen.dart';

class NShopMainShell extends StatelessWidget {
  const NShopMainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final idx = state.currentTabIndex;
    final isWide = MediaQuery.sizeOf(context).width >= 720;

    final Widget body = AnimatedSwitcher(
      duration: NShopMotion.surfaceEnter,
      switchInCurve: NShopMotion.easeDrawerSlide,
      child: KeyedSubtree(
        key: ValueKey(idx),
        child: switch (idx) {
          0 => const NShopHomeScreen(),
          1 => NShopProductDetailScreen(
              product: state.products.first,
              showBackButton: false,
            ),
          2 => const NShopWishlistScreen(),
          _ => const NShopSettingsScreen(),
        },
      ),
    );

    if (isWide) {
      return Scaffold(
        backgroundColor: NShopColors.surface,
        body: SafeArea(
          child: Row(
            children: [
              Container(
                width: 96,
                decoration: const BoxDecoration(
                  color: NShopColors.surfaceContainerLowest,
                  border: Border(
                    right: BorderSide(
                      color: NShopColors.onSurface,
                      width: NShopSpacing.borderWidth,
                    ),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  vertical: NShopSpacing.gutterXl,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius:
                            BorderRadius.circular(NShopSpacing.radius),
                        border: Border.all(
                          color: NShopColors.onSurface,
                          width: NShopSpacing.borderWidth,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/nshop_logo.jpg',
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: NShopSpacing.section),
                    _RailTab(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      label: 'Home',
                      selected: idx == 0,
                      onTap: () => state.setTab(0),
                    ),
                    const SizedBox(height: NShopSpacing.gutterLg),
                    _RailTab(
                      icon: Icons.local_mall_outlined,
                      activeIcon: Icons.local_mall_rounded,
                      label: 'Drops',
                      selected: idx == 1,
                      onTap: () => state.setTab(1),
                    ),
                    const SizedBox(height: NShopSpacing.gutterLg),
                    _RailTab(
                      icon: Icons.favorite_border_rounded,
                      activeIcon: Icons.favorite_rounded,
                      label: 'Saved',
                      selected: idx == 2,
                      onTap: () => state.setTab(2),
                    ),
                    const SizedBox(height: NShopSpacing.gutterLg),
                    _RailTab(
                      icon: Icons.settings_outlined,
                      activeIcon: Icons.settings_rounded,
                      label: 'Settings',
                      selected: idx == 3,
                      onTap: () => state.setTab(3),
                    ),
                  ],
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(child: body),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: NShopColors.surfaceContainerLowest,
          border: Border(
            top: BorderSide(
              color: NShopColors.onSurface,
              width: NShopSpacing.borderWidth,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: NShopSpacing.pageMargin,
              vertical: NShopSpacing.gutterSm,
            ),
            child: Row(
              children: [
                _NavTab(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                  selected: idx == 0,
                  onTap: () => state.setTab(0),
                ),
                _NavTab(
                  icon: Icons.local_mall_outlined,
                  activeIcon: Icons.local_mall_rounded,
                  label: 'Drops',
                  selected: idx == 1,
                  onTap: () => state.setTab(1),
                ),
                _NavTab(
                  icon: Icons.favorite_border_rounded,
                  activeIcon: Icons.favorite_rounded,
                  label: 'Saved',
                  selected: idx == 2,
                  onTap: () => state.setTab(2),
                ),
                _NavTab(
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings_rounded,
                  label: 'Settings',
                  selected: idx == 3,
                  onTap: () => state.setTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RailTab extends StatelessWidget {
  const _RailTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? NShopColors.primary : NShopColors.onSurfaceVariant;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: NShopSpacing.gutterSm),
        decoration: BoxDecoration(
          color: selected ? NShopColors.surfaceVariant : Colors.transparent,
          borderRadius: BorderRadius.circular(NShopSpacing.radius),
          border: Border.all(
            color: selected ? NShopColors.primary : Colors.transparent,
            width: NShopSpacing.borderWidth,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(selected ? activeIcon : icon, size: 22, color: color),
            const SizedBox(height: NShopSpacing.gutterXs),
            Text(label, style: NShopTextStyles.labelMd.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? NShopColors.primary : NShopColors.onSurfaceVariant;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NShopSpacing.gutterXs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? activeIcon : icon, size: 22, color: color),
              const SizedBox(height: NShopSpacing.gutterXs),
              Text(
                label,
                style: NShopTextStyles.labelMd.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
