import 'package:flutter/material.dart';

import '../../../core/theme/app_motion.dart';

/// Heart that pops in (scale .6 to 1 with a slight overshoot) when toggled,
/// and only cross-fades when the system asks for reduced motion.
class WatchlistHeart extends StatelessWidget {
  const WatchlistHeart({required this.active, this.size = 20, super.key});

  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    return AnimatedSwitcher(
      duration: AppMotion.fadeOf(context, AppMotion.medium),
      switchInCurve: reduced ? Curves.linear : Curves.easeOutBack,
      switchOutCurve: AppMotion.exit,
      transitionBuilder: (child, animation) {
        final fade = FadeTransition(opacity: animation, child: child);
        if (reduced) return fade;
        return ScaleTransition(
          scale: Tween<double>(begin: .6, end: 1).animate(animation),
          child: fade,
        );
      },
      child: Icon(
        active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        key: ValueKey(active),
        size: size,
        color: active ? Theme.of(context).colorScheme.primary : null,
      ),
    );
  }
}
