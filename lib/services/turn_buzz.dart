import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:undercoverleague/services/vibration/vibration_stub.dart'
    if (dart.library.js_interop) 'package:undercoverleague/services/vibration/vibration_web.dart' as platform;

/// The buzz that says "it's your turn".
///
/// Flutter's [HapticFeedback] on the web is a single `navigator.vibrate` of
/// at most 50 ms (30 ms for a heavy impact), which many phones barely let
/// you feel. This plays a short double pulse instead, falling back to a
/// heavy impact where the pattern API is missing. Safari has no Vibration
/// API at all, so iPhones stay silent.
abstract final class TurnBuzz {
  /// On, off, on, in milliseconds.
  static const List<int> pattern = [150, 80, 150];

  /// Tests count buzzes here instead of touching the platform.
  @visibleForTesting
  static VoidCallback? debugOnBuzz;

  static void play() {
    final hook = debugOnBuzz;
    if (hook != null) {
      hook();
      return;
    }
    if (platform.vibratePattern(pattern)) return;
    HapticFeedback.heavyImpact().catchError((Object _) {});
  }
}
