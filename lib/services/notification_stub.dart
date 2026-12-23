import 'dart:io';
import 'package:flutter/services.dart';

const MethodChannel _notifChannel = MethodChannel('com.nshop/notifications');

Future<bool> requestPlatformNotificationPermission() async {
  if (!Platform.isAndroid) return true;
  try {
    final granted =
        await _notifChannel.invokeMethod<bool>('requestPermission');
    return granted ?? false;
  } catch (_) {
    return false;
  }
}

Future<void> showPlatformNotification({
  required String title,
  required String body,
}) async {
  if (!Platform.isAndroid) return;
  try {
    await _notifChannel.invokeMethod<void>('showNotification', {
      'title': title,
      'body': body,
    });
  } catch (_) {}
}
