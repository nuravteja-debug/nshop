import 'package:flutter/material.dart';
import '../models/nshop_models.dart';
import '../state/nshop_state.dart';
import '../theme/nshop_theme.dart';
import '../widgets/nshop_widgets.dart';

class NShopNotificationsScreen extends StatelessWidget {
  const NShopNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = NShopScope.of(context);
    final items = state.notifications;

    return Scaffold(
      backgroundColor: NShopColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            NShopContextualBar(
              title: Text('Alerts', style: NShopTextStyles.headlineSm),
              trailing: GestureDetector(
                onTap: state.markAllNotificationsRead,
                child: Text(
                  'Mark read',
                  style: NShopTextStyles.labelMd.copyWith(
                    color: NShopColors.primary,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(NShopSpacing.pageMargin),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: NShopSpacing.gutterMd),
                itemBuilder: (context, index) {
                  final alert = items[index];
                  final Color iconBg;
                  final Color iconFg;
                  switch (alert.tone) {
                    case NotificationTone.secondary:
                      iconBg = NShopColors.secondaryContainer;
                      iconFg = NShopColors.onSecondaryContainer;
                    case NotificationTone.primary:
                      iconBg = NShopColors.primaryContainer;
                      iconFg = NShopColors.onPrimaryContainer;
                    case NotificationTone.neutral:
                      iconBg = NShopColors.surfaceContainer;
                      iconFg = NShopColors.onSurface;
                  }

                  return NShopStaggerEntrance(
                    index: index,
                    child: NShopPressScale(
                      pressedScale: 0.98,
                      onTap: () => state.markNotificationRead(alert.id),
                      child: AnimatedContainer(
                      duration: NShopMotion.stateChange,
                      padding: const EdgeInsets.all(NShopSpacing.gutterLg),
                      decoration: BoxDecoration(
                        color: alert.isRead
                            ? NShopColors.surfaceContainerLow
                            : NShopColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(NShopSpacing.radius),
                        border: Border.all(
                          color: alert.isRead
                              ? NShopColors.outlineVariant
                              : NShopColors.onSurface,
                          width: NShopSpacing.borderWidth,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: iconBg,
                              borderRadius:
                                  BorderRadius.circular(NShopSpacing.radius),
                            ),
                            child: Icon(alert.icon, size: 20, color: iconFg),
                          ),
                          const SizedBox(width: NShopSpacing.gutterMd),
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
                                        alert.title,
                                        style: NShopTextStyles.titleMd,
                                      ),
                                    ),
                                    if (!alert.isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: NShopColors.secondary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: NShopSpacing.gutterXs),
                                Text(
                                  alert.body,
                                  style: NShopTextStyles.bodyMd.copyWith(
                                    color: NShopColors.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: NShopSpacing.gutterXs),
                                Text(
                                  alert.timeAgo,
                                  style: NShopTextStyles.labelSm.copyWith(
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
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
