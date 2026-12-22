import 'notification_stub.dart'
    if (dart.library.js_interop) 'notification_web.dart' as platform_notif;

class NShopNotificationService {
  NShopNotificationService._();

  static bool permissionGranted = false;

  static Future<bool> requestPermission() async {
    permissionGranted =
        await platform_notif.requestPlatformNotificationPermission();
    return permissionGranted;
  }

  static Future<void> notify({
    required String title,
    required String body,
  }) async {
    if (!permissionGranted) {
      permissionGranted =
          await platform_notif.requestPlatformNotificationPermission();
    }
    await platform_notif.showPlatformNotification(title: title, body: body);
  }
}
