import 'package:flutter/material.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'bag_screen.dart';
import 'login_screen.dart';
import 'product_detail_screen.dart';
import 'search_screen.dart';

class NShopWishlistScreen extends StatefulWidget {
  const NShopWishlistScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<NShopWishlistScreen> createState() => _NShopWishlistScreenState();
}

class _NShopWishlistScreenState extends State<NShopWishlistScreen> {
  final Set<String> _movedIds = {};

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final saved = state.wishlistProducts;

    return Column(
      children: [
        NShopTopBar(
          title: 'Saved',
          showNotifications: false,
          onBackTap: widget.onBack ??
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
          child: saved.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(NShopSpacing.gutterXl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.favorite_border_rounded,
                          size: 40,
                          color: NShopColors.onSurfaceVariant,
                        ),
                        const SizedBox(height: NShopSpacing.gutterMd),
                        Text('No saved items', style: NShopTextStyles.headlineSm),
                        const SizedBox(height: NShopSpacing.gutterXs),
                        Text(
                          state.isSignedIn
                              ? 'Tap the heart on any Edition 01 timepiece to save it here.'
                              : 'Sign in to save your favorite Edition 01 timepieces.',
                          textAlign: TextAlign.center,
                          style: NShopTextStyles.bodyMd.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                        if (!state.isSignedIn) ...[
                          const SizedBox(height: NShopSpacing.gutterLg),
                          NShopPrimaryButton(
                            label: 'Sign in to save watches',
                            expand: false,
                            onTap: () => Navigator.of(context).push(
                              nshopRoute<void>(const NShopLoginScreen()),
                            ),
                          ),
                        ],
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Wishlist', style: NShopTextStyles.headlineMd),
                          Text(
                            '${saved.length} SAVED',
                            style: NShopTextStyles.labelSm.copyWith(
                              color: NShopColors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: NShopSpacing.gutterLg),
                      ...List.generate(saved.length, (index) {
                        final product = saved[index];
                        final moved = _movedIds.contains(product.id);
                        return NShopStaggerEntrance(
                          key: ValueKey('wish-${product.id}'),
                          index: index,
                          child: Padding(
                            padding: const EdgeInsets.only(
                                bottom: NShopSpacing.gutterMd),
                            child: NShopPressScale(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      NShopProductDetailScreen(product: product),
                                ),
                              ),
                              child: Container(
                                padding:
                                    const EdgeInsets.all(NShopSpacing.gutterMd),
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                            NShopSpacing.radiusSm),
                                        border: Border.all(
                                            color: NShopColors.outlineVariant),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Image.asset(
                                        product.imageAsset,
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
                                                        product.stockLabel,
                                                        style: NShopTextStyles
                                                            .labelSm
                                                            .copyWith(
                                                          color: product
                                                                  .isLowStock
                                                              ? NShopColors
                                                                  .secondary
                                                              : NShopColors
                                                                  .primary,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 2),
                                                      Text(
                                                        product.name,
                                                        style: NShopTextStyles
                                                            .titleMd,
                                                      ),
                                                      Text(
                                                        formatInr(product.price),
                                                        style: NShopTextStyles
                                                            .monoMd,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                NShopHeartButton(
                                                  isLiked: true,
                                                  onTap: () {
                                                    state.toggleWishlist(
                                                        product.id);
                                                    showNShopToast(
                                                      context,
                                                      'Removed ${product.name} from saved',
                                                      icon: Icons
                                                          .favorite_border_rounded,
                                                    );
                                                  },
                                                ),
                                              ],
                                            ),
                                            NShopPrimaryButton(
                                              label: moved
                                                  ? 'Added to bag'
                                                  : 'Move to bag',
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                vertical: NShopSpacing.gutterXs,
                                              ),
                                              onTap: moved
                                                  ? null
                                                  : () {
                                                      state.addToBag(product);
                                                      setState(() => _movedIds
                                                          .add(product.id));
                                                      showNShopToast(
                                                        context,
                                                        'Moved ${product.name} to bag',
                                                      );
                                                    },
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
                        );
                      }),
                    ],
                  ),
                  ),
                ),
        ),
      ],
    );
  }
}
