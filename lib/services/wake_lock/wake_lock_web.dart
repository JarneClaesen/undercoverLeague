import 'dart:js_interop';

import 'package:flutter/foundation.dart';

/// `navigator.wakeLock` (Screen Wake Lock API); null where unsupported.
@JS('navigator.wakeLock')
external _WakeLock? get _wakeLock;

extension type _WakeLock._(JSObject _) implements JSObject {
  external JSPromise<_Sentinel> request(JSString type);
}

extension type _Sentinel._(JSObject _) implements JSObject {
  external bool get released;
  external JSPromise<JSAny?> release();
}

_Sentinel? _sentinel;
bool _wanted = false;

void requestWakeLock() {
  _wanted = true;
  final api = _wakeLock;
  final held = _sentinel;
  if (api == null || (held != null && !held.released)) return;
  api.request('screen'.toJS).toDart.then((sentinel) {
    // Released while the request was pending: give it straight back.
    if (!_wanted) {
      sentinel.release();
      return;
    }
    _sentinel = sentinel;
  }, onError: (Object e) => debugPrint('Screen wake lock refused: $e'));
}

void releaseWakeLock() {
  _wanted = false;
  final held = _sentinel;
  _sentinel = null;
  if (held != null && !held.released) held.release();
}
