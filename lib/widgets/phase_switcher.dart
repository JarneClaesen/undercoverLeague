import 'package:material_ui/material_ui.dart';
import 'package:undercoverleague/theme/motion.dart';

/// Cross-fades whatever the game is showing when [phaseKey] changes, so a
/// phase change is something the player sees happen instead of a snap.
class PhaseSwitcher extends StatelessWidget {
  final Object phaseKey;
  final Widget child;

  const PhaseSwitcher({super.key, required this.phaseKey, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.of(context, Motion.slow),
      switchInCurve: Motion.enter,
      switchOutCurve: Motion.exit,
      // A rise rather than a scale: re-scaling a whole screen of text every
      // frame is what's slow on the web renderer (see hextechDialogTransition).
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(begin: const Offset(0, 0.015), end: Offset.zero).animate(animation),
          child: child,
        ),
      ),
      layoutBuilder: (currentChild, previousChildren) => Stack(
        alignment: Alignment.topCenter,
        children: [
          ...previousChildren.map((c) => Positioned.fill(child: c)),
          ?currentChild,
        ],
      ),
      child: KeyedSubtree(key: ValueKey(phaseKey), child: child),
    );
  }
}
