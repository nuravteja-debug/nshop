import 'package:flutter/material.dart';
import '../models/nshop_models.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'product_detail_screen.dart';

class NShopOrdersScreen extends StatelessWidget {
  const NShopOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final orders = state.orders;

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            NShopContextualBar(
              title: Text('Orders', style: NShopTextStyles.headlineSm),
              trailing: Text(
                '${orders.length} TOTAL',
                style: NShopTextStyles.labelSm.copyWith(
                  color: NShopColors.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: orders.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(NShopSpacing.gutterXl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.local_shipping_outlined,
                              size: 40,
                              color: NShopColors.onSurfaceVariant,
                            ),
                            const SizedBox(height: NShopSpacing.gutterMd),
                            Text('No orders yet',
                                style: NShopTextStyles.headlineSm),
                            const SizedBox(height: NShopSpacing.gutterXs),
                            Text(
                              'Once you place an order, live courier tracking will appear here.',
                              textAlign: TextAlign.center,
                              style: NShopTextStyles.bodyMd.copyWith(
                                color: NShopColors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(NShopSpacing.pageMargin),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: List.generate(orders.length, (index) {
                          final order = orders[index];
                          return NShopStaggerEntrance(
                            index: index,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  bottom: NShopSpacing.gutterXl),
                              child: order.isActive
                                  ? _ActiveOrderCard(order: order)
                                  : _PastOrderCard(order: order),
                            ),
                          );
                        }),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveOrderCard extends StatelessWidget {
  const _ActiveOrderCard({required this.order});

  final OrderRecord order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(NShopSpacing.gutterLg),
      decoration: BoxDecoration(
        color: NShopColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(NShopSpacing.radius),
        border: Border.all(
          color: NShopColors.onSurface,
          width: NShopSpacing.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: NShopSpacing.gutterSm,
                        vertical: NShopSpacing.gutterXs,
                      ),
                      decoration: BoxDecoration(
                        color: NShopColors.secondaryContainer,
                        borderRadius:
                            BorderRadius.circular(NShopSpacing.radiusFull),
                      ),
                      child: Text(
                        order.statusLabel,
                        style: NShopTextStyles.labelSm.copyWith(
                          color: NShopColors.onSecondaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: NShopSpacing.gutterXs),
                    Text(
                      'Order ${order.orderNumber}',
                      style: NShopTextStyles.headlineSm,
                    ),
                    Text(
                      '${order.etaLabel} · Paid via ${order.paymentMethod}',
                      style: NShopTextStyles.bodySm,
                    ),
                  ],
                ),
              ),
              Text(
                formatInr(order.total),
                style: NShopTextStyles.monoMd,
              ),
            ],
          ),
          if (order.timeline.isNotEmpty) ...[
            const SizedBox(height: NShopSpacing.gutterLg),
            Container(
              margin: const EdgeInsets.only(left: NShopSpacing.gutterSm),
              padding: const EdgeInsets.only(left: NShopSpacing.gutterLg),
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: NShopColors.primary,
                    width: NShopSpacing.borderWidth,
                  ),
                ),
              ),
              child: Column(
                children: order.timeline.map((step) {
                  final Color labelColor = step.isActive
                      ? NShopColors.primary
                      : step.isPending
                          ? NShopColors.onSurfaceVariant
                          : NShopColors.onSurface;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: NShopSpacing.gutterMd),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          step.label,
                          style: NShopTextStyles.labelMd
                              .copyWith(color: labelColor),
                        ),
                        Text(
                          step.dateLabel,
                          style: NShopTextStyles.bodySm.copyWith(
                            color: step.isActive
                                ? NShopColors.primary
                                : NShopColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          const SizedBox(height: NShopSpacing.gutterSm),
          const Divider(color: NShopColors.outlineVariant),
          const SizedBox(height: NShopSpacing.gutterSm),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(NShopSpacing.radiusSm),
                  border: Border.all(color: NShopColors.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  order.imageAsset,
                  width: 48,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: NShopSpacing.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.productName, style: NShopTextStyles.titleMd),
                    Text(order.variantLabel, style: NShopTextStyles.bodySm),
                  ],
                ),
              ),
              if (order.statusLabel != 'DELIVERED' &&
                  order.statusLabel != 'CANCELLED')
                NShopPressScale(
                  pressedScale: 0.96,
                  onTap: () {
                    final state = NShopScope.of(context);
                    state.cancelOrder(order.orderNumber);
                    showNShopToast(
                      context,
                      'Order ${order.orderNumber} cancelled · Email sent',
                      icon: Icons.cancel_outlined,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: NShopSpacing.gutterMd,
                      vertical: NShopSpacing.gutterSm,
                    ),
                    decoration: BoxDecoration(
                      color: NShopColors.errorContainer,
                      borderRadius: BorderRadius.circular(NShopSpacing.radius),
                      border: Border.all(
                        color: NShopColors.error,
                        width: NShopSpacing.borderWidth,
                      ),
                    ),
                    child: Text(
                      'Cancel',
                      style: NShopTextStyles.labelMd.copyWith(
                        color: NShopColors.onErrorContainer,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PastOrderCard extends StatelessWidget {
  const _PastOrderCard({required this.order});

  final OrderRecord order;

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    return Container(
      padding: const EdgeInsets.all(NShopSpacing.gutterLg),
      decoration: BoxDecoration(
        color: NShopColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(NShopSpacing.radius),
        border: Border.all(
          color: NShopColors.outlineVariant,
          width: NShopSpacing.borderWidth,
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.statusLabel,
                    style: NShopTextStyles.labelSm
                        .copyWith(color: NShopColors.primary),
                  ),
                  const SizedBox(height: NShopSpacing.gutterXs),
                  Text(
                    'Order ${order.orderNumber}',
                    style: NShopTextStyles.titleMd,
                  ),
                ],
              ),
              Text(
                formatInr(order.total),
                style: NShopTextStyles.monoMd,
              ),
            ],
          ),
          const SizedBox(height: NShopSpacing.gutterMd),
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(NShopSpacing.radiusSm),
                  border: Border.all(color: NShopColors.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  order.imageAsset,
                  width: 48,
                  height: 56,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: NShopSpacing.gutterMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(order.productName, style: NShopTextStyles.titleMd),
                    Text(order.variantLabel, style: NShopTextStyles.bodySm),
                  ],
                ),
              ),
              NShopPressScale(
                pressedScale: 0.96,
                onTap: () {
                  final product = state.getById(order.productId);
                  if (product != null) {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            NShopProductDetailScreen(product: product),
                      ),
                    );
                  }
                },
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
                  child: Text('Reorder', style: NShopTextStyles.labelMd),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
