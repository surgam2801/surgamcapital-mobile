import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// Scales its child to [pressedScale] the moment a finger lands, and springs
/// back from wherever it is on release, so taps can be interrupted. It does
/// not handle taps itself: wrap an InkWell or button.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.pressedScale = 0.97});

  final Widget child;
  final double pressedScale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    value: 1,
    lowerBound: 0,
    upperBound: 1.2,
  );

  void _down(PointerDownEvent _) {
    if (AppMotion.reduced(context)) return;
    _controller.animateTo(
      widget.pressedScale,
      duration: AppMotion.press,
      curve: AppMotion.easeOut,
    );
  }

  void _up([PointerEvent? _]) {
    if (AppMotion.reduced(context)) return;
    _controller.animateWith(
      SpringSimulation(AppMotion.standard, _controller.value, 1, 0),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: _down,
    onPointerUp: _up,
    onPointerCancel: _up,
    child: ScaleTransition(scale: _controller, child: widget.child),
  );
}
