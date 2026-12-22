import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('Notification')
external JSFunction? get _notificationConstructor;

@JS('Notification.permission')
external JSString? get _notificationPermission;

Future<bool> requestPlatformNotificationPermission() async {
  final ctor = _notificationConstructor;
  if (ctor == null) return false;
  final current = _notificationPermission?.toDart;
  if (current == 'granted') return true;
  if (current == 'denied') return false;
  try {
    final promise = ctor.callMethod('requestPermission'.toJS) as JSPromise;
    final result = (await promise.toDart) as JSString?;
    return result?.toDart == 'granted';
  } catch (_) {
    return false;
  }
}

Future<void> showPlatformNotification({
  required String title,
  required String body,
}) async {
  final ctor = _notificationConstructor;
  if (ctor == null) return;
  if (_notificationPermission?.toDart != 'granted') return;
  try {
    final options = <String, dynamic>{
      'body': body,
      'icon': 'icons/Icon-192.png',
    }.jsify() as JSObject;
    ctor.callAsConstructor<JSObject>(title.toJS, options);
  } catch (_) {}
}
