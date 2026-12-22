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
      imageAsset: 'assets/images/hero_drop_banner.jpg',
      eyebrow: '01 / CURATED DROPS',
      title: 'Limited releases, never noisy.',
      description:
          'Four seasonal drops a year featuring tactile footwear, studio audio, and technical outerwear.',
    ),
    _OnboardingStep(
      imageAsset: 'assets/images/product_sneaker_forest.jpg',
      eyebrow: '02 / EARLY ACCESS',
      title: 'Member sizing & 15-min head start.',
      description:
          'Save your exact fit and get notified before public inventory opens.',
    ),
    _OnboardingStep(
      imageAsset: 'assets/images/product_headphones_olive.jpg',
      eyebrow: '03 / EXPRESS COURIER',
      title: '2-day delivery, tracked live.',
      description:
          'Complimentary express courier on orders over \$150 with 30-day studio returns.',
    ),
  ];

  int _index = 0;

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const NShopLoginScreen()),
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

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: NShopSpacing.pageMargin,
            vertical: NShopSpacing.gutterXl,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Brand & Skip
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(NShopSpacing.radius),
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
                      Text('NShop', style: NShopTextStyles.headlineSm),
                    ],
                  ),
                  TextButton(
                    onPressed: _goToLogin,
                    child: Text(
                      'Skip',
                      style: NShopTextStyles.labelMd.copyWith(
                        color: NShopColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),

              // Step Slides
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(vertical: NShopSpacing.gutterLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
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
                              key: ValueKey(step.imageAsset),
                              assetPath: step.imageAsset,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterXl),
                      AnimatedSwitcher(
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
                      ),
                    ],
                  ),
                ),
              ),

              // Step Indicator & Next CTA
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: List.generate(_steps.length, (i) {
                      final active = i == _index;
                      return AnimatedContainer(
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
                      );
                    }),
                  ),
                  const SizedBox(height: NShopSpacing.gutterLg),
                  NShopPrimaryButton(
                    label: isLast ? 'Get started' : 'Next',
                    trailingIcon: Icons.arrow_forward_rounded,
                    onTap: _nextStep,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
