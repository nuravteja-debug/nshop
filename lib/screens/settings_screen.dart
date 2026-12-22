import 'package:flutter/material.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'admin_screen.dart';
import 'bag_screen.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'search_screen.dart';

class NShopSettingsScreen extends StatelessWidget {
  const NShopSettingsScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final activeOrder = state.orders.isNotEmpty ? state.orders.first : null;
    final displayName =
        state.userName.isNotEmpty ? state.userName : 'Guest Member';
    final displayEmail =
        state.userEmail.isNotEmpty ? state.userEmail : 'Not signed in';
    final initials = displayName.trim().isNotEmpty
        ? displayName.trim()[0].toUpperCase()
        : 'N';

    return Column(
      children: [
        NShopTopBar(
          title: 'Settings',
          showNotifications: false,
          onBackTap: onBack ??
              (Navigator.of(context).canPop()
                  ? () => Navigator.of(context).pop()
                  : null),
          onSearchTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NShopSearchScreen()),
          ),
          onBagTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const NShopBagScreen()),
          ),
        ),
        Expanded(
          child: NShopResponsiveFrame(
            maxWidth: 820,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(NShopSpacing.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Identity Block
                NShopStaggerEntrance(
                  index: 0,
                  child: Container(
                    padding: const EdgeInsets.all(NShopSpacing.gutterLg),
                    decoration: BoxDecoration(
                      color: NShopColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(NShopSpacing.radius),
                      border: Border.all(
                        color: NShopColors.onSurface,
                        width: NShopSpacing.borderWidth,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: NShopColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: NShopColors.onSurface,
                              width: NShopSpacing.borderWidth,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            initials,
                            style: NShopTextStyles.headlineMd.copyWith(
                              color: NShopColors.onPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: NShopSpacing.gutterLg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      displayName,
                                      overflow: TextOverflow.ellipsis,
                                      style: NShopTextStyles.headlineSm,
                                    ),
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterSm),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: NShopSpacing.gutterSm,
                                      vertical: NShopSpacing.gutterXs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: NShopColors.primaryContainer,
                                      borderRadius: BorderRadius.circular(
                                          NShopSpacing.radiusFull),
                                    ),
                                    child: Text(
                                      state.userTier,
                                      style: NShopTextStyles.labelSm.copyWith(
                                        color: NShopColors.onPrimaryContainer,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: NShopSpacing.gutterXs),
                              Text(displayEmail,
                                  style: NShopTextStyles.bodySm),
                              if (state.phoneNumber.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  '${state.phoneNumber} · ${state.city}',
                                  overflow: TextOverflow.ellipsis,
                                  style: NShopTextStyles.bodySm,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: NShopSpacing.gutterXl),

                // Active Order Tracking Card
                NShopStaggerEntrance(
                  index: 1,
                  child: Container(
                    padding: const EdgeInsets.all(NShopSpacing.gutterLg),
                    decoration: BoxDecoration(
                      color: NShopColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(NShopSpacing.radius),
                      border: Border.all(
                        color: NShopColors.outlineVariant,
                        width: NShopSpacing.borderWidth,
                      ),
                    ),
                    child: activeOrder == null
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('No orders yet',
                                        style: NShopTextStyles.titleMd),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Your watch orders and tracking will appear here.',
                                      style: NShopTextStyles.bodySm,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: NShopSpacing.gutterSm),
                              NShopPrimaryButton(
                                label: 'Orders',
                                expand: false,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: NShopSpacing.gutterLg,
                                  vertical: NShopSpacing.gutterSm,
                                ),
                                onTap: () => Navigator.of(context).push(
                                  nshopRoute<void>(const NShopOrdersScreen()),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Order ${activeOrder.orderNumber}',
                                          overflow: TextOverflow.ellipsis,
                                          style: NShopTextStyles.titleMd,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          activeOrder.etaLabel,
                                          overflow: TextOverflow.ellipsis,
                                          style: NShopTextStyles.bodySm,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterSm),
                                  Text(
                                    formatInr(activeOrder.total),
                                    style: NShopTextStyles.monoMd,
                                  ),
                                ],
                              ),
                              const SizedBox(height: NShopSpacing.gutterMd),
                              const Divider(color: NShopColors.outlineVariant),
                              const SizedBox(height: NShopSpacing.gutterSm),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${activeOrder.productName} · ${activeOrder.variantLabel}',
                                      overflow: TextOverflow.ellipsis,
                                      style: NShopTextStyles.bodySm,
                                    ),
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterSm),
                                  NShopPrimaryButton(
                                    label: 'Track order',
                                    expand: false,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: NShopSpacing.gutterLg,
                                      vertical: NShopSpacing.gutterSm,
                                    ),
                                    onTap: () => Navigator.of(context).push(
                                      nshopRoute<void>(
                                          const NShopOrdersScreen()),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                ),

                const SizedBox(height: NShopSpacing.gutterXl),

                // Notifications Group
                NShopStaggerEntrance(
                  index: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NOTIFICATIONS',
                        style: NShopTextStyles.labelSm.copyWith(
                          color: NShopColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterSm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: NShopSpacing.gutterLg),
                        decoration: BoxDecoration(
                          color: NShopColors.surfaceContainerLowest,
                          borderRadius:
                              BorderRadius.circular(NShopSpacing.radius),
                          border: Border.all(
                            color: NShopColors.outlineVariant,
                            width: NShopSpacing.borderWidth,
                          ),
                        ),
                        child: Column(
                          children: [
                            _SwitchRow(
                              title: 'Drop early access',
                              subtitle:
                                  'Alert 15 min before limited releases.',
                              value: state.dropEarlyAccess,
                              onChanged: state.toggleDropEarlyAccess,
                            ),
                            const Divider(
                                height: 1, color: NShopColors.outlineVariant),
                            _SwitchRow(
                              title: 'Order SMS updates',
                              value: state.orderSmsUpdates,
                              onChanged: state.toggleOrderSmsUpdates,
                            ),
                            const Divider(
                                height: 1, color: NShopColors.outlineVariant),
                            _SwitchRow(
                              title: 'Restock alerts',
                              value: state.restockAlerts,
                              onChanged: state.toggleRestockAlerts,
                            ),
                            const Divider(
                                height: 1, color: NShopColors.outlineVariant),
                            _SwitchRow(
                              title: 'Browser & device notifications',
                              subtitle: 'Price drops, new drops & order status',
                              value: state.pushNotificationsEnabled,
                              onChanged: (_) async {
                                final ok =
                                    await state.enablePushNotifications();
                                if (!context.mounted) return;
                                showNShopToast(
                                  context,
                                  ok
                                      ? 'Notifications enabled'
                                      : 'Enable notifications in browser/device settings',
                                  icon: ok
                                      ? Icons.notifications_active_outlined
                                      : Icons.notifications_off_outlined,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: NShopSpacing.gutterXl),

                // Account & Security Group
                NShopStaggerEntrance(
                  index: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ACCOUNT & CHECKOUT',
                        style: NShopTextStyles.labelSm.copyWith(
                          color: NShopColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterSm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: NShopSpacing.gutterLg),
                        decoration: BoxDecoration(
                          color: NShopColors.surfaceContainerLowest,
                          borderRadius:
                              BorderRadius.circular(NShopSpacing.radius),
                          border: Border.all(
                            color: NShopColors.outlineVariant,
                            width: NShopSpacing.borderWidth,
                          ),
                        ),
                        child: Column(
                          children: [
                            _SwitchRow(
                              title: 'Face ID sign-in',
                              value: state.faceIdSignIn,
                              onChanged: state.toggleFaceIdSignIn,
                            ),
                            const Divider(
                                height: 1, color: NShopColors.outlineVariant),
                            _ChevronRow(
                              title: 'Payment method',
                              subtitle: 'Razorpay · UPI, Cards & Netbanking',
                              isMonoSubtitle: true,
                              onTap: () {
                                final options = [
                                  'Razorpay · UPI, Cards & Netbanking',
                                ];
                                showModalBottomSheet<void>(
                                  context: context,
                                  backgroundColor: NShopColors.surface,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(NShopSpacing.radiusLg),
                                    ),
                                    side: BorderSide(
                                      color: NShopColors.onSurface,
                                      width: NShopSpacing.borderWidth,
                                    ),
                                  ),
                                  builder: (ctx) => Padding(
                                    padding: const EdgeInsets.all(
                                        NShopSpacing.pageMargin),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text('Default payment',
                                            style: NShopTextStyles.headlineSm),
                                        const SizedBox(
                                            height: NShopSpacing.gutterMd),
                                        ...options.map((opt) => Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom:
                                                      NShopSpacing.gutterSm),
                                              child: NShopSecondaryButton(
                                                label: opt,
                                                onTap: () {
                                                  state.updatePaymentSummary(
                                                      opt);
                                                  Navigator.pop(ctx);
                                                },
                                              ),
                                            )),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                            const Divider(
                                height: 1, color: NShopColors.outlineVariant),
                            _ChevronRow(
                              title: 'Shipping address',
                              subtitle: state.shortAddress,
                              onTap: () {
                                final nameCtrl =
                                    TextEditingController(text: state.userName);
                                final addrCtrl = TextEditingController(
                                    text: state.shippingAddress);
                                showModalBottomSheet<void>(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: NShopColors.surface,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(NShopSpacing.radiusLg),
                                    ),
                                    side: BorderSide(
                                      color: NShopColors.onSurface,
                                      width: NShopSpacing.borderWidth,
                                    ),
                                  ),
                                  builder: (ctx) => Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      NShopSpacing.pageMargin,
                                      NShopSpacing.gutterLg,
                                      NShopSpacing.pageMargin,
                                      MediaQuery.viewInsetsOf(ctx).bottom +
                                          NShopSpacing.gutterXl,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Text('Shipping address',
                                            style: NShopTextStyles.headlineSm),
                                        const SizedBox(
                                            height: NShopSpacing.gutterMd),
                                        TextField(
                                          controller: nameCtrl,
                                          decoration: const InputDecoration(
                                              labelText: 'Recipient'),
                                        ),
                                        const SizedBox(
                                            height: NShopSpacing.gutterMd),
                                        TextField(
                                          controller: addrCtrl,
                                          maxLines: 2,
                                          decoration: const InputDecoration(
                                              labelText: 'Address'),
                                        ),
                                        const SizedBox(
                                            height: NShopSpacing.gutterLg),
                                        NShopPrimaryButton(
                                          label: 'Save address',
                                          onTap: () {
                                            state.updateShippingAddress(
                                              name: nameCtrl.text,
                                              fullAddress: addrCtrl.text,
                                            );
                                            Navigator.pop(ctx);
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: NShopSpacing.gutterXl),

                // Admin Console Entry
                NShopStaggerEntrance(
                  index: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ADMINISTRATION',
                        style: NShopTextStyles.labelSm.copyWith(
                          color: NShopColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: NShopSpacing.gutterSm),
                      Container(
                        decoration: BoxDecoration(
                          color: NShopColors.surfaceContainerLowest,
                          borderRadius:
                              BorderRadius.circular(NShopSpacing.radius),
                          border: Border.all(
                            color: NShopColors.outlineVariant,
                            width: NShopSpacing.borderWidth,
                          ),
                        ),
                        child: _ChevronRow(
                          title: 'Catalog & Pricing Admin',
                          subtitle:
                              'Edit watch prices & add new timepieces (${state.products.length})',
                          onTap: () => Navigator.of(context).push(
                            nshopRoute<void>(const NShopAdminScreen()),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: NShopSpacing.gutterXl),

                // Sign In (when guest) or Sign Out (when signed in)
                if (!state.isSignedIn)
                  NShopPrimaryButton(
                    label: 'Sign in / Create account',
                    leadingIcon: Icons.login_rounded,
                    onTap: () => Navigator.of(context).push(
                      nshopRoute<void>(const NShopLoginScreen()),
                    ),
                  )
                else
                  NShopPressScale(
                    onTap: () {
                      state.signOut();
                      Navigator.of(context).pushAndRemoveUntil(
                        nshopRoute<void>(const NShopLoginScreen()),
                        (route) => false,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: NShopSpacing.gutterXl,
                        vertical: NShopSpacing.gutterMd,
                      ),
                      decoration: BoxDecoration(
                        color: NShopColors.errorContainer,
                        borderRadius:
                            BorderRadius.circular(NShopSpacing.radius),
                        border: Border.all(
                          color: NShopColors.error,
                          width: NShopSpacing.borderWidth,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.logout_rounded,
                            size: 18,
                            color: NShopColors.onErrorContainer,
                          ),
                          const SizedBox(width: NShopSpacing.gutterSm),
                          Text(
                            'Sign out of NShop',
                            style: NShopTextStyles.labelLg.copyWith(
                              color: NShopColors.onErrorContainer,
                            ),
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
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: NShopSpacing.gutterMd),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: NShopTextStyles.bodyMd),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: NShopTextStyles.bodySm),
                ],
              ],
            ),
          ),
          const SizedBox(width: NShopSpacing.gutterLg),
          NShopSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _ChevronRow extends StatelessWidget {
  const _ChevronRow({
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isMonoSubtitle = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isMonoSubtitle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NShopSpacing.gutterMd),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: NShopTextStyles.bodyMd),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: isMonoSubtitle
                        ? NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          )
                        : NShopTextStyles.bodySm,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: NShopColors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
