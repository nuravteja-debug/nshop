import 'package:flutter/material.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'checkout_screen.dart';

class NShopBagScreen extends StatefulWidget {
  const NShopBagScreen({super.key});

  @override
  State<NShopBagScreen> createState() => _NShopBagScreenState();
}

class _NShopBagScreenState extends State<NShopBagScreen> {
  final _promoCtrl = TextEditingController();

  @override
  void dispose() {
    _promoCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final items = state.bagItems;

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            NShopContextualBar(
              title: Text('Your Bag', style: NShopTextStyles.headlineSm),
              trailing: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: NShopSpacing.gutterSm,
                  vertical: NShopSpacing.gutterXs,
                ),
                decoration: BoxDecoration(
                  color: NShopColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(NShopSpacing.radiusFull),
                  border: Border.all(color: NShopColors.outlineVariant),
                ),
                child: Text(
                  '${state.bagCount} ${state.bagCount == 1 ? 'ITEM' : 'ITEMS'}',
                  style: NShopTextStyles.labelSm,
                ),
              ),
            ),

            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(NShopSpacing.gutterXl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.shopping_bag_outlined,
                              size: 40,
                              color: NShopColors.onSurfaceVariant,
                            ),
                            const SizedBox(height: NShopSpacing.gutterMd),
                            Text(
                              'Your bag is empty',
                              style: NShopTextStyles.headlineSm,
                            ),
                            const SizedBox(height: NShopSpacing.gutterXs),
                            Text(
                              'Explore Drop 04 pieces to add items to your bag.',
                              textAlign: TextAlign.center,
                              style: NShopTextStyles.bodyMd.copyWith(
                                color: NShopColors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: NShopSpacing.gutterLg),
                            NShopSecondaryButton(
                              label: 'Back to storefront',
                              expand: false,
                              onTap: () => Navigator.of(context).pop(),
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
                          // Express Shipping Status Banner
                          NShopStaggerEntrance(
                            index: 0,
                            child: AnimatedContainer(
                              duration: NShopMotion.surfaceEnter,
                              padding:
                                  const EdgeInsets.all(NShopSpacing.gutterMd),
                              decoration: BoxDecoration(
                                color: state.hasFreeShipping
                                    ? NShopColors.primaryContainer
                                    : NShopColors.surfaceContainerLow,
                                borderRadius:
                                    BorderRadius.circular(NShopSpacing.radius),
                                border: Border.all(
                                  color: state.hasFreeShipping
                                      ? NShopColors.primary
                                      : NShopColors.outlineVariant,
                                  width: NShopSpacing.borderWidth,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.local_shipping_outlined,
                                    size: 20,
                                    color: state.hasFreeShipping
                                        ? NShopColors.onPrimaryContainer
                                        : NShopColors.onSurface,
                                  ),
                                  const SizedBox(width: NShopSpacing.gutterSm),
                                  Expanded(
                                    child: Text(
                                      state.hasFreeShipping
                                          ? 'Free 2-day express courier unlocked'
                                          : 'Add \$${(state.freeShippingThreshold - state.bagSubtotal).toStringAsFixed(2)} more for free express courier',
                                      style: NShopTextStyles.labelMd.copyWith(
                                        color: state.hasFreeShipping
                                            ? NShopColors.onPrimaryContainer
                                            : NShopColors.onSurface,
                                      ),
                                    ),
                                  ),
                                  if (state.hasFreeShipping)
                                    const Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 18,
                                      color: NShopColors.onPrimaryContainer,
                                    ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: NShopSpacing.gutterXl),

                          // Bag Items List
                          ...List.generate(items.length, (index) {
                            final item = items[index];
                            return NShopStaggerEntrance(
                              index: index + 1,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    bottom: NShopSpacing.gutterMd),
                                child: Container(
                                  padding: const EdgeInsets.all(
                                      NShopSpacing.gutterMd),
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
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                              NShopSpacing.radiusSm),
                                          border: Border.all(
                                              color:
                                                  NShopColors.outlineVariant),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: Image.asset(
                                          item.product.imageAsset,
                                          width: 96,
                                          height: 112,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                      const SizedBox(
                                          width: NShopSpacing.gutterMd),
                                      Expanded(
                                        child: SizedBox(
                                          height: 112,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          item.product.name,
                                                          style: NShopTextStyles
                                                              .titleMd,
                                                        ),
                                                        const SizedBox(
                                                            height: 2),
                                                        Text(
                                                          '${item.colorway} · ${item.size}',
                                                          style: NShopTextStyles
                                                              .bodySm,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  GestureDetector(
                                                    onTap: () => state
                                                        .removeBagItem(index),
                                                    child: const Icon(
                                                      Icons.close_rounded,
                                                      size: 18,
                                                      color: NShopColors
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    '\$${item.lineTotal.toStringAsFixed(2)}',
                                                    style:
                                                        NShopTextStyles.monoMd,
                                                  ),
                                                  Row(
                                                    children: [
                                                      _QtyButton(
                                                        icon: Icons
                                                            .remove_rounded,
                                                        onTap: () => state
                                                            .decrementQuantity(
                                                                index),
                                                      ),
                                                      SizedBox(
                                                        width: 28,
                                                        child: Text(
                                                          '${item.quantity}',
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: NShopTextStyles
                                                              .labelSm,
                                                        ),
                                                      ),
                                                      _QtyButton(
                                                        icon: Icons.add_rounded,
                                                        onTap: () => state
                                                            .incrementQuantity(
                                                                index),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),

                          const SizedBox(height: NShopSpacing.gutterSm),

                          // Promo Code Input
                          Text('Promo code', style: NShopTextStyles.labelMd),
                          const SizedBox(height: NShopSpacing.gutterXs),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _promoCtrl,
                                  style: NShopTextStyles.monoMd,
                                  decoration: const InputDecoration(
                                    hintText: 'Try DROP10',
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: NShopSpacing.gutterMd,
                                      vertical: NShopSpacing.gutterSm,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: NShopSpacing.gutterSm),
                              NShopPressScale(
                                pressedScale: 0.96,
                                onTap: () {
                                  final ok = state.applyPromo(_promoCtrl.text);
                                  if (!ok) {
                                    showNShopToast(
                                      context,
                                      'Invalid promo code. Try DROP10',
                                      icon: Icons.info_outline_rounded,
                                    );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: NShopSpacing.gutterLg,
                                    vertical: NShopSpacing.gutterMd,
                                  ),
                                  decoration: BoxDecoration(
                                    color: NShopColors.surfaceContainerLowest,
                                    borderRadius: BorderRadius.circular(
                                        NShopSpacing.radius),
                                    border: Border.all(
                                      color: NShopColors.onSurface,
                                      width: NShopSpacing.borderWidth,
                                    ),
                                  ),
                                  child: Text('Apply',
                                      style: NShopTextStyles.labelMd),
                                ),
                              ),
                            ],
                          ),
                          if (state.promoApplied) ...[
                            const SizedBox(height: NShopSpacing.gutterXs),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${state.promoCode} applied (-\${state.bagDiscount.toStringAsFixed(2)})',
                                    style: NShopTextStyles.bodySm.copyWith(
                                      color: NShopColors.primary,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: state.removePromo,
                                  child: Text(
                                    'Remove',
                                    style: NShopTextStyles.labelSm.copyWith(
                                      color: NShopColors.secondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],

                          const SizedBox(height: NShopSpacing.gutterXl),

                          // Order Summary Breakdown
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
                                _SummaryRow(
                                  label: 'Subtotal',
                                  value:
                                      '\$${state.bagSubtotal.toStringAsFixed(2)}',
                                ),
                                if (state.promoApplied) ...[
                                  const SizedBox(height: NShopSpacing.gutterSm),
                                  _SummaryRow(
                                    label: 'Promo (${state.promoCode})',
                                    value:
                                        '-\$${state.bagDiscount.toStringAsFixed(2)}',
                                    highlight: true,
                                  ),
                                ],
                                const SizedBox(height: NShopSpacing.gutterSm),
                                const _SummaryRow(
                                  label: 'Express courier',
                                  value: 'FREE',
                                  highlight: true,
                                ),
                                const SizedBox(height: NShopSpacing.gutterSm),
                                const Divider(color: NShopColors.outlineVariant),
                                const SizedBox(height: NShopSpacing.gutterSm),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Estimated total',
                                        style: NShopTextStyles.titleMd),
                                    Text(
                                      '\$${state.bagTotal.toStringAsFixed(2)}',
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

            if (items.isNotEmpty)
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
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Total', style: NShopTextStyles.bodySm),
                        Text(
                          '\$${state.bagTotal.toStringAsFixed(2)}',
                          style: NShopTextStyles.monoHeadlineSm,
                        ),
                      ],
                    ),
                    const SizedBox(width: NShopSpacing.gutterLg),
                    Expanded(
                      child: NShopPrimaryButton(
                        label: 'Proceed to checkout',
                        trailingIcon: Icons.arrow_forward_rounded,
                        onTap: () => Navigator.of(context).push(
                          nshopRoute<void>(const NShopCheckoutScreen()),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _QtyButton extends StatelessWidget {
  const _QtyButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NShopPressScale(
      pressedScale: 0.92,
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: NShopColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(NShopSpacing.radius),
          border: Border.all(
            color: NShopColors.outlineVariant,
            width: NShopSpacing.borderWidth,
          ),
        ),
        child: Icon(icon, size: 16, color: NShopColors.onSurface),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: NShopTextStyles.bodyMd.copyWith(
            color:
                highlight ? NShopColors.primary : NShopColors.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: NShopTextStyles.monoMd.copyWith(
            color: highlight ? NShopColors.primary : NShopColors.onSurface,
          ),
        ),
      ],
    );
  }
}
