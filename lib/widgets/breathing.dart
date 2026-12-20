import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:undercoverleague/theme/motion.dart';

/// The one clock every looping ambient cue (a breathing dot, an open seat, a
/// "describing" chip) runs on.
///
/// An [AnimationController] asks for a frame on every vsync, 60–120 a second,
/// and on the web each of those frames re-rasterises the whole screen. A slow
/// opacity breath does not need that: it reads the same at [frameInterval].
/// So this clock ticks on a plain timer at that rate, and only while at least
/// one cue is listening; with nothing breathing on screen it is stopped and
/// costs nothing. Sharing it also keeps every cue in phase.
class AmbientClock extends ChangeNotifier {
  AmbientClock._();

  static final AmbientClock instance = AmbientClock._();

  /// 20 updates a second: smooth for a fade that takes most of a second,
  /// a sixth of the frames a 120 Hz phone would otherwise draw.
  static const Duration frameInterval = Duration(milliseconds: 50);

  final Stopwatch _watch = Stopwatch()..start();
  Timer? _timer;

  /// Tests swap in the binding's fake clock; a [Stopwatch] runs on real time.
  @visibleForTesting
  int Function()? debugElapsedMs;

  /// Milliseconds on the shared timeline the cues compute their phase from.
  int get elapsedMs => debugElapsedMs?.call() ?? _watch.elapsedMilliseconds;

  /// Whether the clock is currently ticking (some cue is on screen).
  @visibleForTesting
  bool get isTicking => _timer != null;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _timer ??= Timer.periodic(frameInterval, (_) => notifyListeners());
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (!hasListeners) {
      _timer?.cancel();
      _timer = null;
    }
  }
}

/// A looping min → max → min opacity wave on the [AmbientClock], one full
/// breath every two [half]s. It only subscribes to the clock while something
/// listens to it, which [FadeTransition] does exactly while it is attached.
class _BreathAnimation extends Animation<double>
    with AnimationLazyListenerMixin, AnimationLocalListenersMixin, AnimationLocalStatusListenersMixin {
  final double min;
  final double max;
  final int halfMs;

  _BreathAnimation({required this.min, required this.max, required Duration half}) : halfMs = half.inMilliseconds;

  /// Snapshotted on each clock tick, so the value only moves when listeners
  /// are told it did.
  double? _value;

  void _tick() {
    _value = _at(AmbientClock.instance.elapsedMs);
    notifyListeners();
  }

  @override
  void didStartListening() {
    _value = null;
    AmbientClock.instance.addListener(_tick);
  }

  @override
  void didStopListening() => AmbientClock.instance.removeListener(_tick);

  @override
  AnimationStatus get status => AnimationStatus.forward;

  @override
  double get value => _value ??= _at(AmbientClock.instance.elapsedMs);

  double _at(int ms) {
    final t = (ms % (2 * halfMs)) / halfMs;
    final rising = t <= 1 ? t : 2 - t;
    return min + (max - min) * Motion.emphasized.transform(rising);
  }
}

/// Fades [child] in and out forever on the shared [AmbientClock]: the looping
/// attention cue for things that are ongoing (waiting on players, a seat
/// still open, the current speaker). The fade only changes the opacity of
/// the child's layer, so the child is never repainted for it.
///
/// Use this, not `repeat()` on a controller, for anything that loops. Under
/// reduced motion, and while its route is covered by another one, the child
/// sits still at [reducedOpacity].
class Breathing extends StatefulWidget {
  final Widget child;

  /// The faintest and brightest points of the breath.
  final double minOpacity;
  final double maxOpacity;

  /// One way, faint → bright; a full breath is twice this.
  final Duration half;

  /// The steady opacity under reduced motion or while covered.
  final double reducedOpacity;

  const Breathing({
    super.key,
    required this.child,
    this.minOpacity = 0.5,
    this.maxOpacity = 1,
    this.half = const Duration(milliseconds: 900),
    this.reducedOpacity = 1,
  });

  @override
  State<Breathing> createState() => _BreathingState();
}

class _BreathingState extends State<Breathing> {
  late _BreathAnimation _breath = _make();

  _BreathAnimation _make() => _BreathAnimation(min: widget.minOpacity, max: widget.maxOpacity, half: widget.half);

  @override
  void didUpdateWidget(Breathing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.minOpacity != oldWidget.minOpacity ||
        widget.maxOpacity != oldWidget.maxOpacity ||
        widget.half != oldWidget.half) {
      _breath = _make();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Paused (and off the clock) when its screen is covered by a dialog or
    // another page: nobody sees the breath, so it should cost nothing.
    final still = Motion.reduced(context) || !(ModalRoute.isCurrentOf(context) ?? true);
    // Same widget either way, so pausing never rebuilds the child.
    return FadeTransition(
      opacity: still ? AlwaysStoppedAnimation(widget.reducedOpacity) : _breath,
      child: widget.child,
    );
  }
}
