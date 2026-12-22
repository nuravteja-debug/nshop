import 'package:flutter/material.dart';
import '../services/razorpay_service.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'orders_screen.dart';

class NShopCheckoutScreen extends StatefulWidget {
  const NShopCheckoutScreen({super.key});

  @override
  State<NShopCheckoutScreen> createState() => _NShopCheckoutScreenState();
}

class _NShopCheckoutScreenState extends State<NShopCheckoutScreen> {
  double _shippingFee = 0;
  bool _confirmed = false;
  bool _razorpayLoading = false;
  String _confirmedOrderNumber = '#NS-4093';

  final _razorpayKeyCtrl = TextEditingController();

  @override
  void dispose() {
    _razorpayKeyCtrl.dispose();
    super.dispose();
  }

  void _showEditAddressSheet() {
    final state = NShopScope.of(context);
    final nameCtrl = TextEditingController(text: state.userName);
    final addrCtrl = TextEditingController(text: state.shippingAddress);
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
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            NShopSpacing.pageMargin,
            NShopSpacing.gutterLg,
            NShopSpacing.pageMargin,
            MediaQuery.viewInsetsOf(ctx).bottom + NShopSpacing.gutterXl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Shipping address', style: NShopTextStyles.headlineSm),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Text('Recipient name', style: NShopTextStyles.labelMd),
              const SizedBox(height: NShopSpacing.gutterXs),
              TextField(controller: nameCtrl),
              const SizedBox(height: NShopSpacing.gutterMd),
              Text('Full address', style: NShopTextStyles.labelMd),
              const SizedBox(height: NShopSpacing.gutterXs),
              TextField(controller: addrCtrl, maxLines: 2),
              const SizedBox(height: NShopSpacing.gutterLg),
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final itemsTotal = state.bagTotal;
    final totalDue = itemsTotal + _shippingFee;

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            NShopContextualBar(
              title: Text('Checkout', style: NShopTextStyles.headlineSm),
              trailing: const Icon(
                Icons.lock_outline_rounded,
                size: 20,
                color: NShopColors.primary,
              ),
            ),

            Expanded(
              child: _confirmed
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(NShopSpacing.pageMargin),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: const BoxDecoration(
                                color: NShopColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                size: 32,
                                color: NShopColors.onPrimary,
                              ),
                            ),
                            const SizedBox(height: NShopSpacing.gutterLg),
                            Text(
                              'ORDER $_confirmedOrderNumber',
                              style: NShopTextStyles.labelSm.copyWith(
                                color: NShopColors.secondary,
                              ),
                            ),
                            const SizedBox(height: NShopSpacing.gutterXs),
                            Text(
                              'Payment confirmed',
                              style: NShopTextStyles.headlineLg,
                            ),
                            const SizedBox(height: NShopSpacing.gutterXs),
                            Text(
                              'Your Edition 01 timepiece is being prepared at our horology atelier. A confirmation email has been sent to ${state.userEmail}.',
                              textAlign: TextAlign.center,
                              style: NShopTextStyles.bodyMd.copyWith(
                                color: NShopColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: NShopSpacing.gutterXl),
                            NShopPrimaryButton(
                              label: 'Track order',
                              onTap: () => Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) => const NShopOrdersScreen(),
                                ),
                              ),
                            ),
                            const SizedBox(height: NShopSpacing.gutterSm),
                            NShopSecondaryButton(
                              label: 'Back to storefront',
                              onTap: () => Navigator.of(context)
                                  .popUntil((route) => route.isFirst),
                            ),
                          ],
                        ),
                      ),
                    )
                  : NShopResponsiveFrame(
                      maxWidth: 820,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(NShopSpacing.pageMargin),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Shipping Address
                          NShopStaggerEntrance(
                            index: 0,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'SHIPPING ADDRESS',
                                      style: NShopTextStyles.labelSm.copyWith(
                                        color: NShopColors.onSurfaceVariant,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: _showEditAddressSheet,
                                      child: Text(
                                        'Edit',
                                        style: NShopTextStyles.labelMd.copyWith(
                                          color: NShopColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: NShopSpacing.gutterSm),
                                Container(
                                  padding: const EdgeInsets.all(
                                      NShopSpacing.gutterLg),
                                  decoration: BoxDecoration(
                                    color: NShopColors.surfaceContainerLowest,
                                    borderRadius: BorderRadius.circular(
                                        NShopSpacing.radius),
                                    border: Border.all(
                                      color: NShopColors.outlineVariant,
                                      width: NShopSpacing.borderWidth,
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.location_on_outlined,
                                        size: 20,
                                        color: NShopColors.primary,
                                      ),
                                      const SizedBox(
                                          width: NShopSpacing.gutterMd),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              state.userName.isNotEmpty
                                                  ? state.userName
                                                  : 'Guest Shopper',
                                              style: NShopTextStyles.titleMd,
                                            ),
                                            const SizedBox(
                                                height: NShopSpacing.gutterXs),
                                            Text(
                                              state.shippingAddress.isNotEmpty
                                                  ? state.shippingAddress
                                                  : 'Tap Edit to add your delivery address',
                                              style: NShopTextStyles.bodyMd
                                                  .copyWith(
                                                color: NShopColors
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                            if (state.phoneNumber.isNotEmpty ||
                                                state.city.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                [
                                                  if (state.phoneNumber.isNotEmpty)
                                                    state.phoneNumber,
                                                  if (state.city.isNotEmpty)
                                                    state.city,
                                                ].join(' · '),
                                                style: NShopTextStyles.bodySm,
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: NShopSpacing.gutterXl),

                          // Delivery Speed
                          NShopStaggerEntrance(
                            index: 1,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'DELIVERY SPEED',
                                  style: NShopTextStyles.labelSm.copyWith(
                                    color: NShopColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: NShopSpacing.gutterSm),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _DeliverySpeedCard(
                                        title: '2-Day Express',
                                        price: 'FREE',
                                        selected: _shippingFee == 0,
                                        highlightPrice: true,
                                        onTap: () =>
                                            setState(() => _shippingFee = 0),
                                      ),
                                    ),
                                    const SizedBox(
                                        width: NShopSpacing.gutterSm),
                                    Expanded(
                                      child: _DeliverySpeedCard(
                                        title: 'Same-Day',
                                        price: formatInr(499),
                                        selected: _shippingFee == 499,
                                        onTap: () =>
                                            setState(() => _shippingFee = 499),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: NShopSpacing.gutterXl),

                          // Razorpay Only Payment Method
                          NShopStaggerEntrance(
                            index: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PAYMENT METHOD · RAZORPAY',
                                  style: NShopTextStyles.labelSm.copyWith(
                                    color: NShopColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: NShopSpacing.gutterMd),
                                Container(
                                  padding: const EdgeInsets.all(
                                      NShopSpacing.gutterLg),
                                  decoration: BoxDecoration(
                                    color: NShopColors.surfaceContainerLowest,
                                    borderRadius: BorderRadius.circular(
                                        NShopSpacing.radius),
                                    border: Border.all(
                                      color: NShopColors.primary,
                                      width: NShopSpacing.borderWidth,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.verified_user_outlined,
                                            size: 20,
                                            color: NShopColors.primary,
                                          ),
                                          const SizedBox(
                                              width: NShopSpacing.gutterSm),
                                          Expanded(
                                            child: Text(
                                              'Razorpay · UPI, Cards & Netbanking',
                                              style: NShopTextStyles.titleMd,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  NShopColors.primaryContainer,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      NShopSpacing.radiusFull),
                                            ),
                                            child: Text(
                                              'INR ₹',
                                              style: NShopTextStyles.labelSm
                                                  .copyWith(
                                                color: NShopColors
                                                    .onPrimaryContainer,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                          height: NShopSpacing.gutterXs),
                                      Text(
                                        'Pay securely via Razorpay using UPI, Credit/Debit Cards, or Netbanking.',
                                        style: NShopTextStyles.bodySm,
                                      ),
                                      const SizedBox(
                                          height: NShopSpacing.gutterMd),
                                      TextField(
                                        controller: _razorpayKeyCtrl,
                                        style: NShopTextStyles.monoMd,
                                        decoration: const InputDecoration(
                                          labelText:
                                              'Razorpay Key ID (optional if set in Supabase)',
                                          hintText: 'rzp_test_...',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: NShopSpacing.gutterXl),

                          // Order Summary
                          Container(
                            padding:
                                const EdgeInsets.all(NShopSpacing.gutterLg),
                            decoration: BoxDecoration(
                              color: NShopColors.surfaceContainerLow,
                              borderRadius:
                                  BorderRadius.circular(NShopSpacing.radius),
                              border: Border.all(
                                color: NShopColors.outlineVariant,
                                width: NShopSpacing.borderWidth,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Items (${state.bagCount})',
                                      style: NShopTextStyles.bodyMd.copyWith(
                                        color: NShopColors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      formatInr(itemsTotal),
                                      style: NShopTextStyles.monoMd,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: NShopSpacing.gutterSm),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Courier',
                                      style: NShopTextStyles.bodyMd.copyWith(
                                        color: NShopColors.onSurfaceVariant,
                                      ),
                                    ),
                                    Text(
                                      _shippingFee == 0
                                          ? 'FREE'
                                          : formatInr(_shippingFee),
                                      style: NShopTextStyles.monoMd.copyWith(
                                        color: NShopColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: NShopSpacing.gutterSm),
                                const Divider(color: NShopColors.outlineVariant),
                                const SizedBox(height: NShopSpacing.gutterSm),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Total due',
                                        style: NShopTextStyles.titleMd),
                                    Text(
                                      formatInr(totalDue),
                                      style: NShopTextStyles.monoHeadlineSm,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ),

            if (!_confirmed)
              Container(
                decoration: const BoxDecoration(
                  color: NShopColors.surfaceContainerLowest,
                  border: Border(
                    top: BorderSide(
                      color: NShopColors.onSurface,
                      width: NShopSpacing.borderWidth,
                    ),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: NShopSpacing.pageMargin,
                  vertical: NShopSpacing.gutterMd,
                ),
                child: NShopPrimaryButton(
                  label: _razorpayLoading
                      ? 'Opening Razorpay...'
                      : 'Pay ${formatInr(totalDue)} with Razorpay',
                  leadingIcon: Icons.lock_outline_rounded,
                  onTap: _razorpayLoading
                      ? () {}
                      : () async {
                          setState(() => _razorpayLoading = true);
                          final res =
                              await NShopRazorpayService.payWithRazorpay(
                            amountInr: totalDue,
                            description:
                                'NShop Horology · ${state.bagCount} timepiece(s)',
                            customerName: state.userName,
                            customerEmail: state.userEmail,
                            customerPhone: state.phoneNumber,
                            overrideKeyId: _razorpayKeyCtrl.text,
                          );
                          if (!context.mounted) return;
                          setState(() => _razorpayLoading = false);
                          if (!res.success) {
                            showNShopToast(
                              context,
                              res.error ?? 'Razorpay payment failed.',
                              icon: Icons.error_outline_rounded,
                            );
                            return;
                          }
                          final orderNum = state.placeOrder(
                            shippingFee: _shippingFee,
                            payWithWallet: false,
                            paymentMethod:
                                'Razorpay (${res.paymentId ?? 'Verified'})',
                          );
                          setState(() {
                            _confirmedOrderNumber = orderNum;
                            _confirmed = true;
                          });
                        },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DeliverySpeedCard extends StatelessWidget {
  const _DeliverySpeedCard({
    required this.title,
    required this.price,
    required this.selected,
    required this.onTap,
    this.highlightPrice = false,
  });

  final String title;
  final String price;
  final bool selected;
  final VoidCallback onTap;
  final bool highlightPrice;



  @override
  Widget build(BuildContext context) {
    return NShopPressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: NShopMotion.stateChange,
        padding: const EdgeInsets.all(NShopSpacing.gutterMd),
        decoration: BoxDecoration(
          color: NShopColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(NShopSpacing.radius),
          border: Border.all(
            color:
                selected ? NShopColors.onSurface : NShopColors.outlineVariant,
            width: NShopSpacing.borderWidth,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: NShopTextStyles.labelLg),
            const SizedBox(height: NShopSpacing.gutterXs),
            Text(
              price,
              style: NShopTextStyles.labelSm.copyWith(
                color: highlightPrice
                    ? NShopColors.primary
                    : NShopColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
