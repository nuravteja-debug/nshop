import 'package:flutter/material.dart';
import '../services/razorpay_service.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'orders_screen.dart';

enum _PaymentMethod { razorpay, card, applePay, wallet }

class NShopCheckoutScreen extends StatefulWidget {
  const NShopCheckoutScreen({super.key});

  @override
  State<NShopCheckoutScreen> createState() => _NShopCheckoutScreenState();
}

class _NShopCheckoutScreenState extends State<NShopCheckoutScreen> {
  double _shippingFee = 0;
  _PaymentMethod _paymentMethod = _PaymentMethod.razorpay;
  bool _confirmed = false;
  bool _razorpayLoading = false;
  String _confirmedOrderNumber = '#NS-4093';

  final _cardNumberCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvcCtrl = TextEditingController();
  final _razorpayKeyCtrl = TextEditingController();

  @override
  void dispose() {
    _cardNumberCtrl.dispose();
    _expiryCtrl.dispose();
    _cvcCtrl.dispose();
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

                          // Payment Method Switcher
                          NShopStaggerEntrance(
                            index: 2,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PAYMENT METHOD',
                                  style: NShopTextStyles.labelSm.copyWith(
                                    color: NShopColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: NShopSpacing.gutterMd),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _PaymentTab(
                                        icon: Icons.bolt_rounded,
                                        label: 'Razorpay',
                                        selected: _paymentMethod ==
                                            _PaymentMethod.razorpay,
                                        onTap: () => setState(() =>
                                            _paymentMethod =
                                                _PaymentMethod.razorpay),
                                      ),
                                    ),
                                    const SizedBox(
                                        width: NShopSpacing.gutterSm),
                                    Expanded(
                                      child: _PaymentTab(
                                        icon: Icons.credit_card_rounded,
                                        label: 'Card',
                                        selected: _paymentMethod ==
                                            _PaymentMethod.card,
                                        onTap: () => setState(() =>
                                            _paymentMethod =
                                                _PaymentMethod.card),
                                      ),
                                    ),
                                    const SizedBox(
                                        width: NShopSpacing.gutterSm),
                                    Expanded(
                                      child: _PaymentTab(
                                        icon: Icons.phone_iphone_rounded,
                                        label: 'Apple Pay',
                                        selected: _paymentMethod ==
                                            _PaymentMethod.applePay,
                                        onTap: () => setState(() =>
                                            _paymentMethod =
                                                _PaymentMethod.applePay),
                                      ),
                                    ),
                                    const SizedBox(
                                        width: NShopSpacing.gutterSm),
                                    Expanded(
                                      child: _PaymentTab(
                                        icon: Icons
                                            .account_balance_wallet_outlined,
                                        label: 'Wallet',
                                        selected: _paymentMethod ==
                                            _PaymentMethod.wallet,
                                        onTap: () => setState(() =>
                                            _paymentMethod =
                                                _PaymentMethod.wallet),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: NShopSpacing.gutterMd),
                                if (_paymentMethod == _PaymentMethod.razorpay)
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
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: NShopColors
                                                    .primaryContainer,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        NShopSpacing
                                                            .radiusFull),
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
                                          'Opens Razorpay Checkout securely using your Supabase Razorpay API keys.',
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
                                  )
                                else if (_paymentMethod == _PaymentMethod.card)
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
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text('Card number',
                                            style: NShopTextStyles.labelMd),
                                        const SizedBox(
                                            height: NShopSpacing.gutterXs),
                                        TextField(
                                          controller: _cardNumberCtrl,
                                          style: NShopTextStyles.monoMd,
                                          decoration: const InputDecoration(
                                            hintText: '0000 0000 0000 0000',
                                          ),
                                        ),
                                        const SizedBox(
                                            height: NShopSpacing.gutterMd),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text('Expiry',
                                                      style: NShopTextStyles
                                                          .labelMd),
                                                  const SizedBox(
                                                      height:
                                                          NShopSpacing.gutterXs),
                                                  TextField(
                                                    controller: _expiryCtrl,
                                                    style:
                                                        NShopTextStyles.monoMd,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(
                                                width: NShopSpacing.gutterMd),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text('CVC',
                                                      style: NShopTextStyles
                                                          .labelMd),
                                                  const SizedBox(
                                                      height:
                                                          NShopSpacing.gutterXs),
                                                  TextField(
                                                    controller: _cvcCtrl,
                                                    style:
                                                        NShopTextStyles.monoMd,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                else if (_paymentMethod ==
                                    _PaymentMethod.applePay)
                                  _AltPaymentCard(
                                    icon: Icons.face_rounded,
                                    title: 'Apple Pay',
                                    subtitle: 'Express checkout on supported devices',
                                    badge: 'READY',
                                  )
                                else
                                  _AltPaymentCard(
                                    icon: Icons.qr_code_2_rounded,
                                    title: 'NShop Wallet & UPI',
                                    subtitle:
                                        'Balance: ${formatInr(state.walletBalance)}',
                                    badge: 'INSTANT',
                                    iconColor: NShopColors.primary,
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
                      : 'Pay ${formatInr(totalDue)}',
                  leadingIcon: Icons.lock_outline_rounded,
                  onTap: _razorpayLoading
                      ? () {}
                      : () async {
                          if (_paymentMethod == _PaymentMethod.razorpay) {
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
                            return;
                          }

                          final payWallet =
                              _paymentMethod == _PaymentMethod.wallet;
                          if (payWallet && state.walletBalance < totalDue) {
                            showNShopToast(
                              context,
                              'Insufficient wallet balance (${formatInr(state.walletBalance)})',
                              icon: Icons.error_outline_rounded,
                            );
                            return;
                          }
                          final paymentLabel = switch (_paymentMethod) {
                            _PaymentMethod.razorpay => 'Razorpay',
                            _PaymentMethod.card => 'Credit / Debit Card',
                            _PaymentMethod.applePay => 'Apple Pay',
                            _PaymentMethod.wallet => 'NShop Wallet & UPI',
                          };
                          final orderNum = state.placeOrder(
                            shippingFee: _shippingFee,
                            payWithWallet: payWallet,
                            paymentMethod: paymentLabel,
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

class _PaymentTab extends StatelessWidget {
  const _PaymentTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;



  @override
  Widget build(BuildContext context) {
    return NShopPressScale(
      pressedScale: 0.96,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: NShopSpacing.gutterSm,
          horizontal: NShopSpacing.gutterXs,
        ),
        decoration: BoxDecoration(
          color: selected
              ? NShopColors.primary
              : NShopColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(NShopSpacing.radius),
          border: Border.all(
            color: selected ? NShopColors.primary : NShopColors.outlineVariant,
            width: NShopSpacing.borderWidth,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? NShopColors.onPrimary : NShopColors.onSurface,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: NShopTextStyles.labelMd.copyWith(
                  color:
                      selected ? NShopColors.onPrimary : NShopColors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AltPaymentCard extends StatelessWidget {
  const _AltPaymentCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    this.iconColor = NShopColors.onSurface,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final Color iconColor;



  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(NShopSpacing.gutterLg),
      decoration: BoxDecoration(
        color: NShopColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(NShopSpacing.radius),
        border: Border.all(
          color: NShopColors.outlineVariant,
          width: NShopSpacing.borderWidth,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 24, color: iconColor),
          const SizedBox(width: NShopSpacing.gutterMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: NShopTextStyles.titleMd),
                Text(subtitle, style: NShopTextStyles.bodySm),
              ],
            ),
          ),
          Text(
            badge,
            style: NShopTextStyles.labelSm.copyWith(color: NShopColors.primary),
          ),
        ],
      ),
    );
  }
}
