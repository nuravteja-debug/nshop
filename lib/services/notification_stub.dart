Future<bool> requestPlatformNotificationPermission() async => true;

Future<void> showPlatformNotification({
  required String title,
  required String body,
}) async {
  // Handled by in-app NShopNotificationsScreen & Android POST_NOTIFICATIONS manifest.
}
