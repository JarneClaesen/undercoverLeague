import 'package:flutter/widgets.dart';

import 'package:undercoverleague/services/wake_lock/wake_lock_stub.dart'
    if (dart.library.js_interop) 'package:undercoverleague/services/wake_lock/wake_lock_web.dart' as platform;

/// Keeps the screen from dimming and locking while a game runs, so a phone
/// left on the table does not drop its player. A manual lock still can; the
/// connection resumes on unlock (see `GameConnection`).
///
/// Browsers release the lock whenever the page is hidden, so it is asked for
/// again each time the app comes back. Unsupported platforms and refusals
/// (battery saver, an old browser) are silently ignored.
class ScreenWakeLock {
  ScreenWakeLock._();

  static int _holders = 0;
  static AppLifecycleListener? _lifecycle;

  /// Starts holding the lock; pair every call with [release].
  static void acquire() {
    _holders++;
    if (_holders != 1) return;
    _lifecycle ??= AppLifecycleListener(onShow: _reacquire, onResume: _reacquire);
    platform.requestWakeLock();
  }

  static void release() {
    if (_holders == 0) return;
    _holders--;
    if (_holders == 0) platform.releaseWakeLock();
  }

  static void _reacquire() {
    if (_holders > 0) platform.requestWakeLock();
  }
}
