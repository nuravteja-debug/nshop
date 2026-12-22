import 'package:flutter/material.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';
import 'product_detail_screen.dart';

class NShopSearchScreen extends StatefulWidget {
  const NShopSearchScreen({super.key});

  @override
  State<NShopSearchScreen> createState() => _NShopSearchScreenState();
}

class _NShopSearchScreenState extends State<NShopSearchScreen> {
  final _searchCtrl = TextEditingController();
  double _maxPrice = 999999;

  static const _trending = [
    ('Chrono 38', 'Chrono'),
    ('Meridian 40', 'Meridian'),
    ('Valencia Auto', 'Valencia'),
    ('Horizon 40', 'Horizon'),
  ];

  static const _priceCeilings = [
    ('All', 999999.0),
    ('Under ₹35,000', 35000.0),
    ('Under ₹45,000', 45000.0),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final q = _searchCtrl.text.trim().toLowerCase();
    final results = state.products.where((p) {
      final okName = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.category.label.toLowerCase().contains(q) ||
          p.defaultColorway.toLowerCase().contains(q);
      final okPrice = p.price <= _maxPrice;
      return okName && okPrice;
    }).toList();

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Contextual Search Header
            Container(
              decoration: const BoxDecoration(
                color: NShopColors.surface,
                border: Border(
                  bottom: BorderSide(
                    color: NShopColors.outlineVariant,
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
                  NShopIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back to storefront',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: NShopSpacing.gutterSm),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      autofocus: true,
                      onChanged: (_) => setState(() {}),
                      style: NShopTextStyles.bodyMd,
                      decoration: InputDecoration(
                        hintText:
                            'Search chronographs, automatics, field watches...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: NShopColors.onSurfaceVariant,
                        ),
                        suffixIcon: AnimatedSwitcher(
                          duration: NShopMotion.stateChange,
                          child: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  key: const ValueKey('clear-search'),
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    setState(() {});
                                  },
                                )
                              : const SizedBox.shrink(
                                  key: ValueKey('no-clear'),
                                ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: NShopSpacing.gutterMd,
                          vertical: NShopSpacing.gutterSm,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(NShopSpacing.pageMargin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Trending
                    NShopStaggerEntrance(
                      index: 0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TRENDING',
                            style: NShopTextStyles.labelSm.copyWith(
                              color: NShopColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: NShopSpacing.gutterSm),
                          Wrap(
                            spacing: NShopSpacing.gutterSm,
                            runSpacing: NShopSpacing.gutterSm,
                            children: _trending.map((t) {
                              final active =
                                  _searchCtrl.text.trim().toLowerCase() ==
                                      t.$2.toLowerCase();
                              return NShopPressScale(
                                pressedScale: 0.96,
                                onTap: () {
                                  _searchCtrl.text = t.$2;
                                  setState(() {});
                                },
                                child: AnimatedContainer(
                                  duration: NShopMotion.stateChange,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: NShopSpacing.gutterMd,
                                    vertical: NShopSpacing.gutterXs + 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: active
                                        ? NShopColors.primary
                                        : NShopColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(
                                        NShopSpacing.radiusFull),
                                    border: Border.all(
                                      color: active
                                          ? NShopColors.primary
                                          : NShopColors.outlineVariant,
                                      width: NShopSpacing.borderWidth,
                                    ),
                                  ),
                                  child: Text(
                                    t.$1,
                                    style: NShopTextStyles.labelMd.copyWith(
                                      color: active
                                          ? NShopColors.onPrimary
                                          : NShopColors.onSurface,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: NShopSpacing.gutterXl),

                    // Price Ceiling
                    NShopStaggerEntrance(
                      index: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PRICE CEILING',
                            style: NShopTextStyles.labelSm.copyWith(
                              color: NShopColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: NShopSpacing.gutterSm),
                          Row(
                            children: _priceCeilings.map((item) {
                              final selected = _maxPrice == item.$2;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: item.$2 == 45000.0
                                        ? 0
                                        : NShopSpacing.gutterSm,
                                  ),
                                  child: NShopPressScale(
                                    onTap: () =>
                                        setState(() => _maxPrice = item.$2),
                                    child: AnimatedContainer(
                                      duration: NShopMotion.stateChange,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: NShopSpacing.gutterSm,
                                      ),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? NShopColors.primary
                                            : NShopColors.surfaceContainerLowest,
                                        borderRadius: BorderRadius.circular(
                                            NShopSpacing.radius),
                                        border: Border.all(
                                          color: selected
                                              ? NShopColors.primary
                                              : NShopColors.outlineVariant,
                                          width: NShopSpacing.borderWidth,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        item.$1,
                                        style: NShopTextStyles.labelSm.copyWith(
                                          color: selected
                                              ? NShopColors.onPrimary
                                              : NShopColors.onSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: NShopSpacing.gutterXl),

                    // Results
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Results', style: NShopTextStyles.headlineSm),
                        Text(
                          '${results.length} ${results.length == 1 ? 'ITEM' : 'ITEMS'}',
                          style: NShopTextStyles.labelSm.copyWith(
                            color: NShopColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: NShopSpacing.gutterMd),

                    AnimatedSwitcher(
                      duration: NShopMotion.surfaceEnter,
                      switchInCurve: NShopMotion.easeDrawerSlide,
                      child: results.isEmpty
                          ? Container(
                              key: ValueKey('empty-$q-$_maxPrice'),
                              padding:
                                  const EdgeInsets.all(NShopSpacing.gutterXl),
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
                                  const Icon(
                                    Icons.watch_off_outlined,
                                    size: 32,
                                    color: NShopColors.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: NShopSpacing.gutterSm),
                                  Text(
                                    'No matching timepieces',
                                    style: NShopTextStyles.titleMd,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Try clearing your filter or searching another caliber.',
                                    textAlign: TextAlign.center,
                                    style: NShopTextStyles.bodySm,
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              key: ValueKey('$q-$_maxPrice-${results.length}'),
                              children: results.asMap().entries.map((entry) {
                                final idx = entry.key;
                                final p = entry.value;
                                return NShopStaggerEntrance(
                                  index: idx,
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: NShopSpacing.gutterSm),
                                    child: NShopPressScale(
                                      onTap: () => Navigator.of(context).push(
                                        nshopRoute<void>(
                                          NShopProductDetailScreen(product: p),
                                        ),
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.all(
                                            NShopSpacing.gutterMd),
                                        decoration: BoxDecoration(
                                          color:
                                              NShopColors.surfaceContainerLowest,
                                          borderRadius: BorderRadius.circular(
                                              NShopSpacing.radius),
                                          border: Border.all(
                                            color: NShopColors.outlineVariant,
                                            width: NShopSpacing.borderWidth,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      NShopSpacing.radiusSm),
                                              child: Image.asset(
                                                p.imageAsset,
                                                width: 64,
                                                height: 64,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            const SizedBox(
                                                width: NShopSpacing.gutterMd),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(p.name,
                                                      style: NShopTextStyles
                                                          .titleMd),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    '${p.category.label} · ${p.defaultColorway}',
                                                    style:
                                                        NShopTextStyles.bodySm,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Text(
                                              formatInr(p.price),
                                              style: NShopTextStyles.monoMd,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
