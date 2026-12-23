import 'dart:async';
import 'package:flutter/material.dart';
import '../screens/login_screen.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';

/// Smooth spring-decelerated page route matching DESIGN.md `drawer-slide`.
Route<T> nshopRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: NShopMotion.drawerSlide,
    reverseTransitionDuration: NShopMotion.surfaceEnter,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        return child;
      }
      final curved = CurvedAnimation(
        parent: animation,
        curve: NShopMotion.easeDrawerSlide,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Centers content cleanly on desktop/website while staying full-width on mobile.
class NShopResponsiveFrame extends StatelessWidget {
  const NShopResponsiveFrame({
    super.key,
    required this.child,
    this.maxWidth = 1040,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Tactile press-scale wrapper matching DESIGN.md `state-change` (120ms, 0.97).
class NShopPressScale extends StatefulWidget {
  const NShopPressScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;

  @override
  State<NShopPressScale> createState() => _NShopPressScaleState();
}

class _NShopPressScaleState extends State<NShopPressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap != null ? (_) => setState(() => _pressed = true) : null,
      onTapUp: widget.onTap != null ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: widget.onTap != null ? () => setState(() => _pressed = false) : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? widget.pressedScale : 1.0,
        duration: reduceMotion ? Duration.zero : NShopMotion.stateChange,
        curve: NShopMotion.easeStateChange,
        child: widget.child,
      ),
    );
  }
}

/// Staggered slide-up + fade-in entrance matching `surface-enter` / `cardEnter`.
class NShopStaggerEntrance extends StatefulWidget {
  const NShopStaggerEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.offsetY = 14,
  });

  final Widget child;
  final int index;
  final double offsetY;

  @override
  State<NShopStaggerEntrance> createState() => _NShopStaggerEntranceState();
}

class _NShopStaggerEntranceState extends State<NShopStaggerEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: NShopMotion.cardEnter,
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: NShopMotion.easeDrawerSlide,
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(curved);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.offsetY),
      end: Offset.zero,
    ).animate(curved);

    final delay = NShopMotion.staggerStep * widget.index;
    if (delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _slide.value,
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Hero image subtle scale-settle (`1.045 -> 1.0`) matching `heroSettle`.
class NShopHeroImage extends StatefulWidget {
  const NShopHeroImage({
    super.key,
    required this.assetPath,
    this.fit = BoxFit.cover,
    this.zoomed = false,
  });

  final String assetPath;
  final BoxFit fit;
  final bool zoomed;

  @override
  State<NShopHeroImage> createState() => _NShopHeroImageState();
}

class _NShopHeroImageState extends State<NShopHeroImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: NShopMotion.heroSettle,
    );
    _scale = Tween<double>(begin: 1.045, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: NShopMotion.easeDrawerSlide),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final img = Image.asset(
      widget.assetPath,
      fit: widget.fit,
      cacheWidth: 900,
    );
    if (reduceMotion) return img;
    return AnimatedScale(
      scale: widget.zoomed ? 1.22 : 1.0,
      duration: NShopMotion.drawerSlide,
      curve: NShopMotion.easeDrawerSlide,
      child: ScaleTransition(
        scale: _scale,
        child: img,
      ),
    );
  }
}

/// Spring-pop wishlist heart button (`spring-pop` 240ms).
class NShopHeartButton extends StatefulWidget {
  const NShopHeartButton({
    super.key,
    required this.isLiked,
    required this.onTap,
    this.size = 32,
    this.iconSize = 18,
    this.borderRadius = NShopSpacing.radiusFull,
    this.borderColor = NShopColors.outlineVariant,
  });

  final bool isLiked;
  final VoidCallback onTap;
  final double size;
  final double iconSize;
  final double borderRadius;
  final Color borderColor;

  @override
  State<NShopHeartButton> createState() => _NShopHeartButtonState();
}

class _NShopHeartButtonState extends State<NShopHeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pop;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: NShopMotion.springPop,
    );
    _pop = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.32), weight: 45),
      TweenSequenceItem(tween: Tween(begin: 1.32, end: 1.0), weight: 55),
    ]).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (!reduceMotion) _controller.forward(from: 0);
        widget.onTap();
      },
      child: ScaleTransition(
        scale: _pop,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: NShopColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            border: Border.all(
              color: widget.borderColor,
              width: NShopSpacing.borderWidth,
            ),
          ),
          child: Icon(
            widget.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            size: widget.iconSize,
            color: widget.isLiked ? NShopColors.secondary : NShopColors.onSurface,
          ),
        ),
      ),
    );
  }
}

/// Custom brutalist-lite pill switch matching NShopSettings.html.
class NShopSwitch extends StatelessWidget {
  const NShopSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: reduceMotion ? Duration.zero : NShopMotion.stateChange,
        width: 48,
        height: 28,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? NShopColors.primary : NShopColors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(NShopSpacing.radiusFull),
          border: Border.all(
            color: value ? NShopColors.primary : NShopColors.onSurface,
            width: NShopSpacing.borderWidth,
          ),
        ),
        child: AnimatedAlign(
          duration: reduceMotion ? Duration.zero : NShopMotion.springPop,
          curve: NShopMotion.easeSpringPop,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: value ? NShopColors.onPrimary : NShopColors.onSurface,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}

/// Square 40x40 icon button with 1.5px outline border.
class NShopIconButton extends StatelessWidget {
  const NShopIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.badgeCount = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return NShopPressScale(
      onTap: onTap,
      pressedScale: 0.94,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: NShopColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(NShopSpacing.radius),
                border: Border.all(
                  color: NShopColors.outlineVariant,
                  width: NShopSpacing.borderWidth,
                ),
              ),
              child: Icon(icon, size: 20, color: NShopColors.onSurface),
            ),
            if (badgeCount > 0)
              Positioned(
                top: -6,
                right: -6,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey(badgeCount),
                  tween: Tween(begin: 1.32, end: 1.0),
                  duration: NShopMotion.springPop,
                  curve: NShopMotion.easeSpringPop,
                  builder: (context, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: Container(
                    constraints:
                        const BoxConstraints(minWidth: 20, minHeight: 20),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: NShopColors.secondary,
                      borderRadius:
                          BorderRadius.circular(NShopSpacing.radiusFull),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$badgeCount',
                      style: NShopTextStyles.labelSm.copyWith(
                        color: NShopColors.onSecondary,
                        fontSize: 11,
                      ),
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

/// Shared Top App Bar matching NShopHome & NShopSettings.
class NShopTopBar extends StatelessWidget {
  const NShopTopBar({
    super.key,
    required this.title,
    this.onBackTap,
    this.onSearchTap,
    this.onNotificationsTap,
    this.onBagTap,
    this.showNotifications = true,
  });

  final String title;
  final VoidCallback? onBackTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onBagTap;
  final bool showNotifications;

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 720;

    return Container(
      decoration: const BoxDecoration(
        color: NShopColors.surface,
        border: Border(
          bottom: BorderSide(
            color: NShopColors.outlineVariant,
            width: NShopSpacing.borderWidth,
          ),
        ),
      ),
      child: NShopResponsiveFrame(
        maxWidth: 1120,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NShopSpacing.pageMargin,
            vertical: NShopSpacing.gutterMd,
          ),
          child: Row(
            children: [
              if (onBackTap != null) ...[
                NShopIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Back',
                  onTap: onBackTap!,
                ),
                const SizedBox(width: NShopSpacing.gutterSm),
              ],
              Expanded(
                flex: isWide ? 0 : 1,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => state.setTab(0),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.circular(NShopSpacing.radius),
                          border: Border.all(
                            color: NShopColors.onSurface,
                            width: NShopSpacing.borderWidth,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset('assets/images/nshop_logo.jpg',
                            fit: BoxFit.cover),
                      ),
                      const SizedBox(width: NShopSpacing.gutterSm),
                      Flexible(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: NShopTextStyles.headlineSm,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isWide) ...[
                const SizedBox(width: NShopSpacing.section),
                _WebNavLink(
                  label: 'Storefront',
                  selected: state.currentTabIndex == 0,
                  onTap: () => state.setTab(0),
                ),
                const SizedBox(width: NShopSpacing.gutterXl),
                _WebNavLink(
                  label: 'Edition 01',
                  selected: state.currentTabIndex == 1,
                  onTap: () => state.setTab(1),
                ),
                const SizedBox(width: NShopSpacing.gutterXl),
                _WebNavLink(
                  label: 'Saved (${state.wishlistProducts.length})',
                  selected: state.currentTabIndex == 2,
                  onTap: () => state.setTab(2),
                ),
                const SizedBox(width: NShopSpacing.gutterXl),
                _WebNavLink(
                  label: 'Account',
                  selected: state.currentTabIndex == 3,
                  onTap: () => state.setTab(3),
                ),
                const Spacer(),
              ],
              if (onSearchTap != null) ...[
                NShopIconButton(
                  icon: Icons.search_rounded,
                  tooltip: 'Search catalog',
                  onTap: onSearchTap!,
                ),
                const SizedBox(width: NShopSpacing.gutterSm),
              ],
              if (showNotifications && onNotificationsTap != null) ...[
                NShopIconButton(
                  icon: Icons.notifications_outlined,
                  tooltip: 'Notifications',
                  badgeCount: state.unreadNotificationCount,
                  onTap: onNotificationsTap!,
                ),
                const SizedBox(width: NShopSpacing.gutterSm),
              ],
              if (onBagTap != null)
                NShopIconButton(
                  icon: Icons.shopping_bag_outlined,
                  tooltip: 'Shopping bag',
                  badgeCount: state.bagCount,
                  onTap: onBagTap!,
                ),
              if (!state.isSignedIn) ...[
                const SizedBox(width: NShopSpacing.gutterSm),
                NShopPressScale(
                  pressedScale: 0.96,
                  onTap: () => Navigator.of(context).push(
                    nshopRoute<void>(const NShopLoginScreen()),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: NShopSpacing.gutterMd,
                      vertical: NShopSpacing.gutterSm,
                    ),
                    decoration: BoxDecoration(
                      color: NShopColors.primary,
                      borderRadius: BorderRadius.circular(NShopSpacing.radius),
                    ),
                    child: Text(
                      'Sign in',
                      style: NShopTextStyles.labelMd.copyWith(
                        color: NShopColors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WebNavLink extends StatefulWidget {
  const _WebNavLink({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_WebNavLink> createState() => _WebNavLinkState();
}

class _WebNavLinkState extends State<_WebNavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.selected || _hovered;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.label,
              style: NShopTextStyles.labelLg.copyWith(
                color: active
                    ? NShopColors.primary
                    : NShopColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: NShopMotion.stateChange,
              height: 2,
              width: widget.selected ? 24 : (_hovered ? 16 : 0),
              color: NShopColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Contextual back header used by Product Detail, Bag, Checkout, Orders, Notifications.
class NShopContextualBar extends StatelessWidget {
  const NShopContextualBar({
    super.key,
    required this.title,
    this.trailing,
    this.onBack,
  });

  final Widget title;
  final Widget? trailing;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          NShopIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          title,
          trailing ?? const SizedBox(width: 40),
        ],
      ),
    );
  }
}

/// Primary brutalist-lite button matching `button-primary`.
class NShopPrimaryButton extends StatelessWidget {
  const NShopPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.leadingIcon,
    this.trailingIcon,
    this.expand = true,
    this.padding = const EdgeInsets.symmetric(
      horizontal: NShopSpacing.gutterXl,
      vertical: NShopSpacing.gutterMd,
    ),
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool expand;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      width: expand ? double.infinity : null,
      padding: padding,
      decoration: BoxDecoration(
        color: onTap != null ? NShopColors.primary : NShopColors.surfaceDim,
        borderRadius: BorderRadius.circular(NShopSpacing.radius),
        border: Border.all(
          color: onTap != null ? NShopColors.primary : NShopColors.outlineVariant,
          width: NShopSpacing.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 18, color: NShopColors.onPrimary),
            const SizedBox(width: NShopSpacing.gutterSm),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: NShopTextStyles.labelLg.copyWith(color: NShopColors.onPrimary),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: NShopSpacing.gutterSm),
            Icon(trailingIcon, size: 18, color: NShopColors.onPrimary),
          ],
        ],
      ),
    );

    return NShopPressScale(onTap: onTap, child: child);
  }
}

/// Secondary outlined button.
class NShopSecondaryButton extends StatelessWidget {
  const NShopSecondaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.leadingIcon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? leadingIcon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return NShopPressScale(
      onTap: onTap,
      child: Container(
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(
          horizontal: NShopSpacing.gutterXl,
          vertical: NShopSpacing.gutterMd,
        ),
        decoration: BoxDecoration(
          color: NShopColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(NShopSpacing.radius),
          border: Border.all(
            color: NShopColors.onSurface,
            width: NShopSpacing.borderWidth,
          ),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 20, color: NShopColors.onSurface),
              const SizedBox(width: NShopSpacing.gutterSm),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: NShopTextStyles.labelLg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated single-brand horology header (`NSHOP HOROLOGY`) with live pulse.
class NShopAnimatedBrandHeader extends StatefulWidget {
  const NShopAnimatedBrandHeader({
    super.key,
    this.subtitle = 'EDITION 01 · 10 TIMEPIECES',
  });

  final String subtitle;

  @override
  State<NShopAnimatedBrandHeader> createState() =>
      _NShopAnimatedBrandHeaderState();
}

class _NShopAnimatedBrandHeaderState extends State<NShopAnimatedBrandHeader>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _pulseCtrl.stop();
    } else if (state == AppLifecycleState.resumed) {
      if (!_pulseCtrl.isAnimating) {
        _pulseCtrl.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: reduceMotion ? Duration.zero : NShopMotion.heroSettle,
      curve: NShopMotion.easeDrawerSlide,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 10),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: NShopSpacing.gutterLg,
                vertical: NShopSpacing.gutterMd,
              ),
              decoration: BoxDecoration(
                color: NShopColors.primary,
                borderRadius: BorderRadius.circular(NShopSpacing.radius),
                border: Border.all(
                  color: NShopColors.onSurface,
                  width: NShopSpacing.borderWidth,
                ),
              ),
              child: Row(
                children: [
                  AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (context, _) {
                      final scale =
                          reduceMotion ? 1.0 : 0.85 + (_pulseCtrl.value * 0.35);
                      return Transform.scale(
                        scale: scale,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: NShopColors.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: NShopSpacing.gutterMd),
                  Expanded(
                    child: Text(
                      'NSHOP HOROLOGY',
                      overflow: TextOverflow.ellipsis,
                      style: NShopTextStyles.labelSm.copyWith(
                        color: NShopColors.onPrimary,
                        letterSpacing: 1.2 + (value * 1.4),
                      ),
                    ),
                  ),
                  const SizedBox(width: NShopSpacing.gutterSm),
                  Flexible(
                    child: Text(
                      widget.subtitle,
                      overflow: TextOverflow.ellipsis,
                      style: NShopTextStyles.labelSm.copyWith(
                        color: NShopColors.onPrimaryContainer,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Crisp vector Google "G" multicolor logo for Continue with Google.
class NShopGoogleLogo extends StatelessWidget {
  const NShopGoogleLogo({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);
    final stroke = w * 0.19;
    final rect = Rect.fromCircle(center: center, radius: (w - stroke) / 2);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Red arc (top-left to top-right)
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.55, 1.85, false, paint);

    // Yellow arc (left)
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.45, 1.28, false, paint);

    // Green arc (bottom)
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.72, 1.75, false, paint);

    // Blue arc (right-bottom)
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.10, 0.85, false, paint);

    // Blue horizontal bar
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(
        w * 0.50,
        h * 0.50 - stroke / 2,
        w * 0.48,
        stroke,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Helper to show NShop-styled bottom toast snackbar.
void showNShopToast(
  BuildContext context,
  String message, {
  IconData icon = Icons.shopping_bag_outlined,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(
          NShopSpacing.pageMargin,
          0,
          NShopSpacing.pageMargin,
          NShopSpacing.gutterLg,
        ),
        backgroundColor: NShopColors.primary,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NShopSpacing.radius),
          side: const BorderSide(
            color: NShopColors.primary,
            width: NShopSpacing.borderWidth,
          ),
        ),
        duration: const Duration(milliseconds: 2200),
        content: Row(
          children: [
            Icon(icon, size: 18, color: NShopColors.onPrimary),
            const SizedBox(width: NShopSpacing.gutterSm),
            Expanded(
              child: Text(
                message,
                style: NShopTextStyles.labelMd.copyWith(color: NShopColors.onPrimary),
              ),
            ),
            if (actionLabel != null && onAction != null)
              GestureDetector(
                onTap: () {
                  ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  onAction();
                },
                child: Padding(
                  padding: const EdgeInsets.only(left: NShopSpacing.gutterSm),
                  child: Text(
                    actionLabel,
                    style: NShopTextStyles.labelMd.copyWith(
                      color: NShopColors.onPrimaryContainer,
                      decoration: TextDecoration.underline,
                      decorationColor: NShopColors.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
}
