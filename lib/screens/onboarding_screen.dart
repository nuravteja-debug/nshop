import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/nshop_models.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'product_detail_screen.dart';

class _ScrollDragBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class NShopOnboardingScreen extends StatefulWidget {
  const NShopOnboardingScreen({super.key});

  @override
  State<NShopOnboardingScreen> createState() => _NShopOnboardingScreenState();
}

class _NShopOnboardingScreenState extends State<NShopOnboardingScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final PageController _pageController;
  late final AnimationController _ambientCtrl;
  int _currentIndex = 0;
  bool _navigatedToStorefront = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pageController = PageController();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _ambientCtrl.stop();
    } else if (state == AppLifecycleState.resumed) {
      if (!_ambientCtrl.isAnimating) {
        _ambientCtrl.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _ambientCtrl.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      nshopRoute<void>(const NShopLoginScreen()),
    );
  }

  void _enterStorefront() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      nshopRoute<void>(const NShopMainShell()),
    );
  }

  void _scrollToWatch(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final watches = state.products;
    final isWide = MediaQuery.sizeOf(context).width >= 760;

    return Scaffold(
      backgroundColor: NShopColors.primary,
      body: SafeArea(
        child: Stack(
          children: [
            // Full-Page Vertical Scroll Showcase over Primary Emerald Background
            ScrollConfiguration(
              behavior: _ScrollDragBehavior(),
              child: PageView.builder(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                itemCount: watches.length + 1,
                onPageChanged: (i) {
                  if (i >= watches.length) {
                    if (!_navigatedToStorefront) {
                      _navigatedToStorefront = true;
                      _enterStorefront();
                    }
                    return;
                  }
                  setState(() => _currentIndex = i);
                },
                itemBuilder: (context, index) {
                  if (index >= watches.length) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'NSHOP HOROLOGY',
                            style: NShopTextStyles.labelMd.copyWith(
                              color: NShopColors.onPrimaryContainer,
                              letterSpacing: 2.2,
                            ),
                          ),
                          const SizedBox(height: NShopSpacing.gutterSm),
                          Text(
                            'Entering Storefront...',
                            style: NShopTextStyles.headlineLg.copyWith(
                              color: NShopColors.onPrimary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return AnimatedBuilder(
                    animation: _pageController,
                    builder: (context, child) {
                      final double page = _pageController.hasClients &&
                              _pageController.position.haveDimensions
                          ? (_pageController.page ?? _currentIndex.toDouble())
                          : _currentIndex.toDouble();
                      final double delta = page - index;
                      final double absDelta = delta.abs().clamp(0.0, 1.0);
                      final double scale = 1.0 - (absDelta * 0.14);
                      final double opacity =
                          (1.0 - absDelta * 1.25).clamp(0.0, 1.0);
                      final double translateY = delta * 56;
                      final double tilt = delta * 0.06;

                      return _CenteredWatchSlide(
                        watch: watches[index],
                        index: index,
                        totalCount: watches.length,
                        isWide: isWide,
                        delta: delta,
                        scale: scale,
                        opacity: opacity,
                        translateY: translateY,
                        tilt: tilt,
                        ambientAnimation: _ambientCtrl,
                        onViewWatch: () => Navigator.of(context).push(
                          nshopRoute<void>(
                            NShopProductDetailScreen(product: watches[index]),
                          ),
                        ),
                        onExploreAll: _enterStorefront,
                        onNext: index < watches.length - 1
                            ? () => _scrollToWatch(index + 1)
                            : _enterStorefront,
                      );
                    },
                  );
                },
              ),
            ),

            // Pinned Luxury Editorial Top Header + Scroll Progress Rail
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      NShopColors.primary,
                      NShopColors.primary.withValues(alpha: 0.94),
                    ],
                  ),
                  border: const Border(
                    bottom: BorderSide(
                      color: NShopColors.primaryContainer,
                      width: NShopSpacing.borderWidth,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    NShopResponsiveFrame(
                      maxWidth: 1120,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: NShopSpacing.pageMargin,
                          vertical: NShopSpacing.gutterMd,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                          NShopSpacing.radius),
                                      border: Border.all(
                                        color: NShopColors.onPrimaryContainer,
                                        width: NShopSpacing.borderWidth,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Image.asset(
                                      'assets/images/nshop_logo.jpg',
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterSm),
                                  Flexible(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'NSHOP HOROLOGY',
                                          overflow: TextOverflow.ellipsis,
                                          style: NShopTextStyles.labelMd
                                              .copyWith(
                                            color: NShopColors.onPrimary,
                                            letterSpacing: 2.0,
                                          ),
                                        ),
                                        Text(
                                          'Edition 01 · Haute Atelier',
                                          overflow: TextOverflow.ellipsis,
                                          style: NShopTextStyles
                                              .editorialItalic
                                              .copyWith(
                                            fontSize: 13,
                                            height: 1.15,
                                            color:
                                                NShopColors.onPrimaryContainer,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isWide) ...[
                                  NShopPressScale(
                                    pressedScale: 0.96,
                                    onTap: _enterStorefront,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: NShopSpacing.gutterMd,
                                        vertical: NShopSpacing.gutterSm,
                                      ),
                                      child: Text(
                                        'Collection (10)',
                                        style: NShopTextStyles.labelMd.copyWith(
                                          color: NShopColors.onPrimaryContainer,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterSm),
                                ],
                                NShopPressScale(
                                  pressedScale: 0.96,
                                  onTap: _enterStorefront,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: NShopSpacing.gutterMd,
                                      vertical: NShopSpacing.gutterSm,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(
                                          NShopSpacing.radius),
                                      border: Border.all(
                                        color: NShopColors.onPrimaryContainer
                                            .withValues(alpha: 0.45),
                                      ),
                                    ),
                                    child: Text(
                                      'Skip',
                                      style: NShopTextStyles.labelMd.copyWith(
                                        color: NShopColors.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: NShopSpacing.gutterSm),
                                NShopPressScale(
                                  pressedScale: 0.96,
                                  onTap: _goToLogin,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: NShopSpacing.gutterLg,
                                      vertical: NShopSpacing.gutterSm,
                                    ),
                                    decoration: BoxDecoration(
                                      color: NShopColors.surfaceContainerLowest,
                                      borderRadius: BorderRadius.circular(
                                          NShopSpacing.radius),
                                    ),
                                    child: Text(
                                      'Sign in',
                                      style: NShopTextStyles.labelMd.copyWith(
                                        color: NShopColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Animated Scroll Progress Bar
                    AnimatedBuilder(
                      animation: _pageController,
                      builder: (context, _) {
                        final double page = _pageController.hasClients &&
                                _pageController.position.haveDimensions
                            ? (_pageController.page ?? _currentIndex.toDouble())
                            : _currentIndex.toDouble();
                        final double progress = ((page + 1) / watches.length)
                            .clamp(0.05, 1.0);
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: progress,
                            child: Container(
                              height: 2.5,
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    NShopColors.accent,
                                    NShopColors.onPrimaryContainer,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Right-Side Vertical Watch Progress Rail
            Positioned(
              right: isWide ? 24 : 10,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: NShopSpacing.gutterSm,
                    horizontal: NShopSpacing.gutterXs,
                  ),
                  decoration: BoxDecoration(
                    color: NShopColors.primaryContainer.withValues(alpha: 0.85),
                    borderRadius:
                        BorderRadius.circular(NShopSpacing.radiusFull),
                    border: Border.all(color: NShopColors.onPrimaryContainer),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(watches.length, (i) {
                      final active = i == _currentIndex;
                      return GestureDetector(
                        onTap: () => _scrollToWatch(i),
                        child: AnimatedContainer(
                          duration: NShopMotion.stateChange,
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          width: 6,
                          height: active ? 22 : 6,
                          decoration: BoxDecoration(
                            color: active
                                ? NShopColors.accent
                                : NShopColors.onPrimaryContainer
                                    .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(
                                NShopSpacing.radiusFull),
                          ),
                        ),
                      );
                    }),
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

class _CenteredWatchSlide extends StatelessWidget {
  const _CenteredWatchSlide({
    required this.watch,
    required this.index,
    required this.totalCount,
    required this.isWide,
    required this.delta,
    required this.scale,
    required this.opacity,
    required this.translateY,
    required this.tilt,
    required this.ambientAnimation,
    required this.onViewWatch,
    required this.onExploreAll,
    required this.onNext,
  });

  final Product watch;
  final int index;
  final int totalCount;
  final bool isWide;
  final double delta;
  final double scale;
  final double opacity;
  final double translateY;
  final double tilt;
  final Animation<double> ambientAnimation;
  final VoidCallback onViewWatch;
  final VoidCallback onExploreAll;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final numLabel = (index + 1).toString().padLeft(2, '0');
    final totalLabel = totalCount.toString().padLeft(2, '0');
    final absDelta = delta.abs().clamp(0.0, 1.0);

    return NShopResponsiveFrame(
      maxWidth: 960,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          NShopSpacing.pageMargin,
          84,
          NShopSpacing.pageMargin + 16,
          NShopSpacing.gutterLg,
        ),
        child: Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, translateY),
            child: Transform.scale(
              scale: scale,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Redesigned Top Scrolling Editorial Title (slow parallax glide)
                  Transform.translate(
                    offset: Offset(delta * 64, delta * -26),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: NShopSpacing.gutterMd,
                            vertical: NShopSpacing.gutterXs,
                          ),
                          decoration: BoxDecoration(
                            color: NShopColors.primaryContainer,
                            borderRadius: BorderRadius.circular(
                                NShopSpacing.radiusFull),
                            border: Border.all(
                              color: NShopColors.onPrimaryContainer
                                  .withValues(alpha: 0.65),
                            ),
                          ),
                          child: Text(
                            '$numLabel / $totalLabel · ${watch.category.label.toUpperCase()} · ${watch.sku}',
                            style: NShopTextStyles.labelSm.copyWith(
                              color: NShopColors.onPrimaryContainer,
                              letterSpacing: 1.4 + ((1.0 - absDelta) * 0.6),
                            ),
                          ),
                        ),
                        const SizedBox(height: NShopSpacing.gutterSm),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Text(
                            watch.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: NShopTextStyles.editorialItalic.copyWith(
                              fontSize: isWide ? 22 : 18,
                              color: NShopColors.onPrimary
                                  .withValues(alpha: 0.92),
                              letterSpacing: 0.3 + ((1.0 - absDelta) * 0.4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 36 + ((1.0 - absDelta) * 28),
                          height: 1.5,
                          color: NShopColors.accent,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: NShopSpacing.gutterMd),

                  // Transparent Floating Watch Showcase with Ambient Levitation & Spotlight Halo
                  Flexible(
                    child: GestureDetector(
                      onTap: onViewWatch,
                      child: AnimatedBuilder(
                        animation: ambientAnimation,
                        builder: (context, child) {
                          final floatY =
                              (ambientAnimation.value - 0.5) * -10.0;
                          final glowScale =
                              0.94 + (ambientAnimation.value * 0.12);
                          return Transform.translate(
                            offset: Offset(0, floatY),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Transform.scale(
                                  scale: glowScale,
                                  child: Container(
                                    width: isWide ? 310 : 220,
                                    height: isWide ? 310 : 220,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          NShopColors.onPrimaryContainer
                                              .withValues(alpha: 0.18),
                                          NShopColors.primaryContainer
                                              .withValues(alpha: 0.06),
                                          NShopColors.primary
                                              .withValues(alpha: 0.0),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                child!,
                              ],
                            ),
                          );
                        },
                        child: Transform.rotate(
                          angle: tilt,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: isWide ? 350 : 240,
                              maxHeight: isWide ? 330 : 230,
                            ),
                            child: Hero(
                              tag: 'landing-${watch.id}',
                              child: Image.asset(
                                watch.imageAsset,
                                fit: BoxFit.contain,
                                cacheWidth: 720,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: NShopSpacing.gutterMd),

                  // Watch Name & Price with slow scroll-linked parallax & tracking animation
                  Transform.translate(
                    offset: Offset(delta * -56, delta * 32),
                    child: Text(
                      watch.name,
                      textAlign: TextAlign.center,
                      style: (isWide
                              ? NShopTextStyles.displayLg
                              : NShopTextStyles.headlineLg)
                          .copyWith(
                        color: NShopColors.onPrimary,
                        letterSpacing:
                            -0.6 + ((1.0 - delta.abs().clamp(0.0, 1.0)) * 0.8),
                      ),
                    ),
                  ),
                  const SizedBox(height: NShopSpacing.gutterXs),
                  Transform.translate(
                    offset: Offset(delta * 32, delta * 18),
                    child: Text(
                      '${formatInr(watch.price)} · ${watch.sizes.join(' / ')} · ★ ${watch.rating} (${watch.reviewCount})',
                      textAlign: TextAlign.center,
                      style: NShopTextStyles.monoMd.copyWith(
                        color: NShopColors.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(height: NShopSpacing.gutterXs),

                  // Watch Craft & Materials Detail with scroll-linked vertical glide
                  Transform.translate(
                    offset: Offset(0, delta * 34),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Text(
                        watch.materialsDescription,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: NShopTextStyles.bodySm.copyWith(
                          color: NShopColors.onPrimary.withValues(alpha: 0.86),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: NShopSpacing.gutterLg),

                  // CTAs
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Row(
                      children: [
                        Expanded(
                          child: NShopPressScale(
                            onTap: onViewWatch,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: NShopSpacing.gutterLg,
                                vertical: NShopSpacing.gutterMd,
                              ),
                              decoration: BoxDecoration(
                                color: NShopColors.surfaceContainerLowest,
                                borderRadius:
                                    BorderRadius.circular(NShopSpacing.radius),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Inspect watch',
                                      overflow: TextOverflow.ellipsis,
                                      style: NShopTextStyles.labelLg.copyWith(
                                        color: NShopColors.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterSm),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                    color: NShopColors.primary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: NShopSpacing.gutterSm),
                        NShopPressScale(
                          onTap: onExploreAll,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: NShopSpacing.gutterLg,
                              vertical: NShopSpacing.gutterMd,
                            ),
                            decoration: BoxDecoration(
                              color: NShopColors.primaryContainer,
                              borderRadius:
                                  BorderRadius.circular(NShopSpacing.radius),
                              border: Border.all(
                                color: NShopColors.onPrimaryContainer,
                                width: NShopSpacing.borderWidth,
                              ),
                            ),
                            child: Text(
                              'All 10',
                              style: NShopTextStyles.labelLg.copyWith(
                                color: NShopColors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: NShopSpacing.gutterMd),

                  // Animated Scroll Next Prompt
                  GestureDetector(
                    onTap: onNext,
                    child: AnimatedBuilder(
                      animation: ambientAnimation,
                      builder: (context, child) {
                        final bobY = (ambientAnimation.value - 0.5) * 5.0;
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                index < totalCount - 1
                                    ? 'Scroll for next timepiece'
                                    : 'Enter full collection',
                                overflow: TextOverflow.ellipsis,
                                style: NShopTextStyles.labelSm.copyWith(
                                  color: NShopColors.accent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Transform.translate(
                              offset: Offset(0, bobY),
                              child: Icon(
                                index < totalCount - 1
                                    ? Icons.keyboard_arrow_down_rounded
                                    : Icons.arrow_forward_rounded,
                                size: 18,
                                color: NShopColors.accent,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
