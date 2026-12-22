import 'package:flutter/material.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';

class NShopNotFoundScreen extends StatelessWidget {
  const NShopNotFoundScreen({super.key, this.routeName});

  final String? routeName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: NShopResponsiveFrame(
          maxWidth: 560,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(NShopSpacing.pageMargin),
              child: NShopStaggerEntrance(
                index: 0,
                child: Container(
                  padding: const EdgeInsets.all(NShopSpacing.section),
                  decoration: BoxDecoration(
                    color: NShopColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(NShopSpacing.radius),
                    border: Border.all(
                      color: NShopColors.onSurface,
                      width: NShopSpacing.borderWidth,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: NShopSpacing.gutterMd,
                          vertical: NShopSpacing.gutterXs,
                        ),
                        decoration: BoxDecoration(
                          color: NShopColors.secondaryContainer,
                          borderRadius:
                              BorderRadius.circular(NShopSpacing.radiusFull),
                          border: Border.all(color: NShopColors.secondary),
                        ),
                        child: Text(
                          '404 · PAGE NOT FOUND',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSecondaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterLg),
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: NShopColors.surfaceContainerLow,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: NShopColors.outlineVariant,
                            width: NShopSpacing.borderWidth,
                          ),
                        ),
                        child: const Icon(
                          Icons.watch_off_outlined,
                          size: 32,
                          color: NShopColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterLg),
                      Text(
                        'This page isn’t in the vault.',
                        textAlign: TextAlign.center,
                        style: NShopTextStyles.headlineLg,
                      ),
                      const SizedBox(height: NShopSpacing.gutterSm),
                      Text(
                        routeName != null && routeName!.isNotEmpty
                            ? 'We couldn’t find "$routeName". Explore the 10-watch Edition 01 collection instead.'
                            : 'The link you followed may be outdated. Explore the 10-watch Edition 01 collection instead.',
                        textAlign: TextAlign.center,
                        style: NShopTextStyles.bodyMd.copyWith(
                          color: NShopColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterXl),
                      NShopPrimaryButton(
                        label: 'Back to storefront',
                        trailingIcon: Icons.arrow_forward_rounded,
                        onTap: () => Navigator.of(context).pushAndRemoveUntil(
                          nshopRoute<void>(const NShopMainShell()),
                          (route) => false,
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterSm),
                      NShopSecondaryButton(
                        label: 'Open 3D Showcase',
                        onTap: () => Navigator.of(context).pushAndRemoveUntil(
                          nshopRoute<void>(const NShopOnboardingScreen()),
                          (route) => false,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
