import 'package:flutter/material.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'main_shell.dart';

class NShopOfflineScreen extends StatelessWidget {
  const NShopOfflineScreen({super.key, this.onRetry});

  final VoidCallback? onRetry;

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
                          color: NShopColors.surfaceContainerLow,
                          borderRadius:
                              BorderRadius.circular(NShopSpacing.radiusFull),
                          border: Border.all(color: NShopColors.outlineVariant),
                        ),
                        child: Text(
                          'OFFLINE MODE',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterLg),
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: NShopColors.primaryContainer,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: NShopColors.primary,
                            width: NShopSpacing.borderWidth,
                          ),
                        ),
                        child: const Icon(
                          Icons.wifi_off_rounded,
                          size: 32,
                          color: NShopColors.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterLg),
                      Text(
                        'You’re currently offline.',
                        textAlign: TextAlign.center,
                        style: NShopTextStyles.headlineLg,
                      ),
                      const SizedBox(height: NShopSpacing.gutterSm),
                      Text(
                        'Reconnect to sync your Supabase profile, orders, and confirmation emails—or continue browsing our cached 10-watch catalog.',
                        textAlign: TextAlign.center,
                        style: NShopTextStyles.bodyMd.copyWith(
                          color: NShopColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterXl),
                      NShopPrimaryButton(
                        label: 'Retry connection',
                        leadingIcon: Icons.refresh_rounded,
                        onTap: onRetry ??
                            () => Navigator.of(context).pushAndRemoveUntil(
                                  nshopRoute<void>(const NShopMainShell()),
                                  (route) => false,
                                ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterSm),
                      NShopSecondaryButton(
                        label: 'Browse offline catalog',
                        onTap: () => Navigator.of(context).pushAndRemoveUntil(
                          nshopRoute<void>(const NShopMainShell()),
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
