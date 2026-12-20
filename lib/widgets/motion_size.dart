import 'package:material_ui/material_ui.dart';
import 'package:undercoverleague/theme/motion.dart';

/// [AnimatedSize] that respects reduced motion. `AnimatedSize` asserts when
/// given [Duration.zero] (it re-lays itself out inside its own layout pass),
/// which is exactly what `Motion.of` yields under reduced motion, so every
/// size transition in the app goes through this widget: it animates
/// normally, and under reduced motion swaps [child] in outright.
///
/// Heavy siblings of a MotionSize inside the same panel should sit behind a
/// [RepaintBoundary] too: the growing box repaints its nearest boundary
/// ancestor on every frame, and everything in it that is not on a layer of
/// its own is redrawn with it.
class MotionSize extends StatelessWidget {
  const MotionSize({
    super.key,
    required this.child,
    this.duration = Motion.base,
    this.curve = Motion.enter,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;

  /// The animation length when motion is not reduced.
  final Duration duration;
  final Curve curve;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context) || duration == Duration.zero) return child;
    return AnimatedSize(
      duration: duration,
      curve: curve,
      alignment: alignment,
      // The box changes size every frame, which would repaint the whole
      // child each time; on its own layer the child is drawn once and only
      // clipped while the box grows or shrinks.
      child: RepaintBoundary(child: child),
    );
  }
}
