import 'package:flutter/material.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'login_screen.dart';

class _OnboardingStep {
  const _OnboardingStep({
    required this.imageAsset,
    required this.eyebrow,
    required this.title,
    required this.description,
  });

  final String imageAsset;
  final String eyebrow;
  final String title;
  final String description;
}

class NShopOnboardingScreen extends StatefulWidget {
  const NShopOnboardingScreen({super.key});

  @override
  State<NShopOnboardingScreen> createState() => _NShopOnboardingScreenState();
}

class _NShopOnboardingScreenState extends State<NShopOnboardingScreen> {
  static const List<_OnboardingStep> _steps = [
    _OnboardingStep(
      imageAsset: 'assets/images/product_watch_steel.jpg',
      eyebrow: '01 / NSHOP HOROLOGY',
      title: 'Ten numbered watches, built to endure.',
      description:
          'Edition 01 introduces ten brushed steel and titanium timepieces engineered for daily precision.',
    ),
    _OnboardingStep(
      imageAsset: 'assets/images/hero_drop_banner.jpg',
      eyebrow: '02 / SWISS-REGULATED',
      title: 'Sapphire crystal & 200m seals.',
      description:
          'Every timepiece is pressure-tested, regulated at our San Francisco studio, and individually numbered.',
    ),
    _OnboardingStep(
      imageAsset: 'assets/images/product_watch_steel.jpg',
      eyebrow: '03 / INSURED COURIER',
      title: '2-day delivery, tracked live.',
      description:
          'Complimentary insured express courier with signature delivery and 30-day collector returns.',
    ),
  ];

  int _index = 0;

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      nshopRoute<void>(const NShopLoginScreen()),
    );
  }

  void _nextStep() {
    if (_index < _steps.length - 1) {
      setState(() => _index++);
    } else {
      _goToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_index];
    final isLast = _index == _steps.length - 1;
    final isWide = MediaQuery.sizeOf(context).width >= 780;

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: NShopResponsiveFrame(
          maxWidth: 1040,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: NShopSpacing.pageMargin,
              vertical: NShopSpacing.gutterXl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Brand & Skip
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
                    TextButton(
                      onPressed: _goToLogin,
                      child: Text(
                        'Sign in',
                        style: NShopTextStyles.labelMd.copyWith(
                          color: NShopColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: NShopSpacing.gutterMd),
                const NShopAnimatedBrandHeader(),
                const SizedBox(height: NShopSpacing.gutterLg),

                // Landing Hero Content (Split on Website, Stacked on Mobile)
                Expanded(
                  child: SingleChildScrollView(
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 5,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                      right: NShopSpacing.section),
                                  child: _buildCopy(step),
                                ),
                              ),
                              Expanded(
                                flex: 6,
                                child: _buildShowcaseImage(step),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildShowcaseImage(step),
                              const SizedBox(height: NShopSpacing.gutterXl),
                              _buildCopy(step),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: NShopSpacing.gutterLg),

                // Step Indicator & Next CTA
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: List.generate(_steps.length, (i) {
                        final active = i == _index;
                        return GestureDetector(
                          onTap: () => setState(() => _index = i),
                          child: AnimatedContainer(
                            duration: NShopMotion.stateChange,
                            margin: const EdgeInsets.only(
                                right: NShopSpacing.gutterXs),
                            height: 6,
                            width: active ? 32 : 12,
                            decoration: BoxDecoration(
                              color: active
                                  ? NShopColors.primary
                                  : NShopColors.outlineVariant,
                              borderRadius: BorderRadius.circular(
                                  NShopSpacing.radiusFull),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: NShopSpacing.gutterLg),
                    NShopPrimaryButton(
                      label: isLast ? 'Explore 10 watches' : 'Next',
                      trailingIcon: Icons.arrow_forward_rounded,
                      onTap: _nextStep,
                    ),
                  ],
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
      child: AspectRatio(
        aspectRatio: 1,
        child: AnimatedSwitcher(
          duration: NShopMotion.drawerSlide,
          child: NShopHeroImage(
            key: ValueKey('$_index-${step.imageAsset}'),
            assetPath: step.imageAsset,
          ),
        ),
      ),
    );
  }

  Widget _buildCopy(_OnboardingStep step) {
    return AnimatedSwitcher(
      duration: NShopMotion.surfaceEnter,
      transitionBuilder: (child, anim) {
        return FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.06, 0),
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
    );
  }
}
