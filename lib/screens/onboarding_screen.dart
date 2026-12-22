import 'dart:async';
import 'package:flutter/material.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'login_screen.dart';
import 'main_shell.dart';
import 'product_detail_screen.dart';

class _OnboardingStep {
  const _OnboardingStep({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.highlightModel,
    required this.priceTag,
  });

  final String eyebrow;
  final String title;
  final String description;
  final String highlightModel;
  final String priceTag;
}

class NShopOnboardingScreen extends StatefulWidget {
  const NShopOnboardingScreen({super.key});

  @override
  State<NShopOnboardingScreen> createState() => _NShopOnboardingScreenState();
}

class _NShopOnboardingScreenState extends State<NShopOnboardingScreen> {
  static const List<_OnboardingStep> _steps = [
    _OnboardingStep(
      eyebrow: '01 / NSHOP HOROLOGY',
      title: 'Ten numbered watches, built to endure.',
      description:
          'Edition 01 introduces ten brushed steel and titanium timepieces engineered for daily precision.',
      highlightModel: 'Chrono 38 · NH-CHR-01',
      priceTag: '\$320.00',
    ),
    _OnboardingStep(
      eyebrow: '02 / SWISS-REGULATED',
      title: 'Sapphire crystal & 200m seals.',
      description:
          'Every timepiece is pressure-tested, regulated at our San Francisco studio, and individually numbered.',
      highlightModel: 'Meridian 40 · NH-AUT-02',
      priceTag: '\$480.00',
    ),
    _OnboardingStep(
      eyebrow: '03 / INSURED COURIER',
      title: '2-day delivery, tracked live.',
      description:
          'Complimentary insured express courier with signature delivery and 30-day collector returns.',
      highlightModel: 'Horizon 40 · NH-AUT-10',
      priceTag: '\$560.00',
    ),
  ];

  int _index = 0;
  Timer? _autoTimer;

  @override
  void initState() {
    super.initState();
    _autoTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      setState(() => _index = (_index + 1) % _steps.length);
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      nshopRoute<void>(const NShopLoginScreen()),
    );
  }

  void _enterStorefront() {
    Navigator.of(context).pushReplacement(
      nshopRoute<void>(const NShopMainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final step = _steps[_index];
    final isWide = MediaQuery.sizeOf(context).width >= 780;
    final previewWatches = state.products.take(4).toList();

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: NShopResponsiveFrame(
          maxWidth: 1120,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: NShopSpacing.pageMargin,
              vertical: NShopSpacing.gutterXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Brand & Sign In
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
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
                            child: Image.asset(
                              'assets/images/nshop_logo.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: NShopSpacing.gutterSm),
                          Flexible(
                            child: Text(
                              'NShop Horology',
                              overflow: TextOverflow.ellipsis,
                              style: NShopTextStyles.headlineSm,
                            ),
                          ),
                        ],
                      ),
                    ),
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
                          borderRadius:
                              BorderRadius.circular(NShopSpacing.radius),
                          border: Border.all(
                            color: NShopColors.onSurface,
                            width: NShopSpacing.borderWidth,
                          ),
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

                const SizedBox(height: NShopSpacing.gutterMd),
                const NShopAnimatedBrandHeader(),
                const SizedBox(height: NShopSpacing.gutterXl),

                // Auto-Advancing Primary Landing Showcase
                if (isWide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Padding(
                          padding: const EdgeInsets.only(
                              right: NShopSpacing.section),
                          child: _buildCopyAndActions(step),
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: _buildShowcaseImage(step),
                      ),
                    ],
                  )
                else ...[
                  _buildShowcaseImage(step),
                  const SizedBox(height: NShopSpacing.gutterXl),
                  _buildCopyAndActions(step),
                ],

                const SizedBox(height: NShopSpacing.section),

                // Watch Collection Preview Strip right on the Landing Page
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Featured Timepieces',
                        overflow: TextOverflow.ellipsis,
                        style: NShopTextStyles.headlineSm,
                      ),
                    ),
                    const SizedBox(width: NShopSpacing.gutterSm),
                    GestureDetector(
                      onTap: _enterStorefront,
                      child: Text(
                        'View all 10 →',
                        style: NShopTextStyles.labelMd.copyWith(
                          color: NShopColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: NShopSpacing.gutterMd),

                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 720 ? 4 : 2;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: previewWatches.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: cols,
                        crossAxisSpacing: NShopSpacing.gutterMd,
                        mainAxisSpacing: NShopSpacing.gutterMd,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (context, i) {
                        final watch = previewWatches[i];
                        return NShopStaggerEntrance(
                          index: i,
                          child: NShopPressScale(
                            onTap: () => Navigator.of(context).push(
                              nshopRoute<void>(
                                NShopProductDetailScreen(product: watch),
                              ),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: NShopColors.surfaceContainerLowest,
                                borderRadius:
                                    BorderRadius.circular(NShopSpacing.radius),
                                border: Border.all(
                                  color: NShopColors.outlineVariant,
                                  width: NShopSpacing.borderWidth,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: Hero(
                                      tag: 'landing-${watch.id}',
                                      child: Image.asset(
                                        watch.imageAsset,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(
                                        NShopSpacing.gutterSm),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          watch.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: NShopTextStyles.titleMd,
                                        ),
                                        Text(
                                          '\$${watch.price.toStringAsFixed(0)}',
                                          style: NShopTextStyles.monoMd,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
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

  Widget _buildShowcaseImage(_OnboardingStep step) {
    return Container(
      decoration: BoxDecoration(
        color: NShopColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(NShopSpacing.radius),
        border: Border.all(
          color: NShopColors.onSurface,
          width: NShopSpacing.borderWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 16 / 11,
            child: AnimatedSwitcher(
              duration: NShopMotion.drawerSlide,
              child: NShopHeroImage(
                key: ValueKey('slide-$_index'),
                assetPath: 'assets/images/product_watch_steel.jpg',
              ),
            ),
          ),
          Positioned(
            left: NShopSpacing.gutterMd,
            right: NShopSpacing.gutterMd,
            bottom: NShopSpacing.gutterMd,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: NShopSpacing.gutterMd,
                vertical: NShopSpacing.gutterSm,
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      step.highlightModel,
                      overflow: TextOverflow.ellipsis,
                      style: NShopTextStyles.labelSm,
                    ),
                  ),
                  const SizedBox(width: NShopSpacing.gutterSm),
                  Text(
                    step.priceTag,
                    style: NShopTextStyles.monoMd.copyWith(
                      color: NShopColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCopyAndActions(_OnboardingStep step) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSwitcher(
          duration: NShopMotion.surfaceEnter,
          transitionBuilder: (child, anim) {
            return FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.05, 0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: anim,
                  curve: NShopMotion.easeDrawerSlide,
                )),
                child: child,
              ),
            );
          },
          child: Column(
            key: ValueKey(_index),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.eyebrow,
                style: NShopTextStyles.labelSm.copyWith(
                  color: NShopColors.secondary,
                ),
              ),
              const SizedBox(height: NShopSpacing.gutterSm),
              Text(
                step.title,
                style: NShopTextStyles.displayLgMobile,
              ),
              const SizedBox(height: NShopSpacing.gutterSm),
              Text(
                step.description,
                style: NShopTextStyles.bodyMd.copyWith(
                  color: NShopColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: NShopSpacing.gutterLg),
        Row(
          children: List.generate(_steps.length, (i) {
            final active = i == _index;
            return GestureDetector(
              onTap: () => setState(() => _index = i),
              child: AnimatedContainer(
                duration: NShopMotion.stateChange,
                margin: const EdgeInsets.only(right: NShopSpacing.gutterXs),
                height: 6,
                width: active ? 32 : 12,
                decoration: BoxDecoration(
                  color: active
                      ? NShopColors.primary
                      : NShopColors.outlineVariant,
                  borderRadius:
                      BorderRadius.circular(NShopSpacing.radiusFull),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: NShopSpacing.gutterLg),
        Row(
          children: [
            Expanded(
              child: NShopPrimaryButton(
                label: 'Explore 10 watches',
                trailingIcon: Icons.arrow_forward_rounded,
                onTap: _enterStorefront,
              ),
            ),
            const SizedBox(width: NShopSpacing.gutterSm),
            NShopSecondaryButton(
              label: 'Account',
              expand: false,
              onTap: _goToLogin,
            ),
          ],
        ),
      ],
    );
  }
}
