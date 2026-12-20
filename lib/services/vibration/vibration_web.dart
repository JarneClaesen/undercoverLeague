import 'dart:js_interop';
import 'dart:js_interop_unsafe';

@JS('navigator')
external JSObject get _navigator;

/// `navigator.vibrate(pattern)` (Vibration API). Returns false where the
/// browser has no such API (Safari) or refuses, e.g. before the first tap.
bool vibratePattern(List<int> pattern) {
  if (!_navigator.has('vibrate')) return false;
  try {
    final result = _navigator.callMethod<JSAny?>('vibrate'.toJS, pattern.map((ms) => ms.toJS).toList().toJS);
    return (result as JSBoolean?)?.toDart ?? false;
  } catch (_) {
    return false;
  }
}
