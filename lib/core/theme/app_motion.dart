import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart';

/// Motion tokens shared by every screen. Durations stay under 350 ms, entrances
/// ease out, and everything collapses to an instant change or a short fade
/// when the system asks for reduced motion.
abstract final class AppMotion {
  static const press = Duration(milliseconds: 100);
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 250);
  static const sheetIn = Duration(milliseconds: 350);
  static const sheetOut = Duration(milliseconds: 250);

  /// Strong ease-out for things entering or settling.
  static const easeOut = Cubic(0.23, 1, 0.32, 1);
  static const easeInOut = Cubic(0.77, 0, 0.175, 1);
  static const exit = Curves.easeOutCubic;

  /// Converts an Apple-style (response, damping ratio) spring to Flutter.
  static SpringDescription spring({
    double response = 0.35,
    double damping = 1,
  }) => SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: math.pow(2 * math.pi / response, 2).toDouble(),
    ratio: damping,
  );

  /// Critically damped: settles without overshoot.
  static final standard = spring();

  /// Slight bounce, only for motion that follows a flick.
  static final flick = spring(response: 0.4, damping: 0.8);

  /// True when the OS asks for reduced motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or zero when motion is reduced.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  /// [duration], or a short fade when motion is reduced.
  static Duration fadeOf(BuildContext context, Duration duration) =>
      reduced(context) ? fast : duration;
}
