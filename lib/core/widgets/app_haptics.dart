import 'package:flutter/services.dart';

/// One small vocabulary of haptics, fired on the same frame as the visual
/// change. Plain navigation and informational snackbars get none.
abstract final class AppHaptics {
  /// Pills, segments, tab bar, slider detents, chart scrubbing.
  static void select() => HapticFeedback.selectionClick();

  /// Watchlist heart, XIRR/absolute toggle, switches.
  static void toggle() => HapticFeedback.lightImpact();

  /// Order or SIP placed, goal saved.
  static void commit() => HapticFeedback.mediumImpact();

  /// Invalid OTP, failed order.
  static void error() => HapticFeedback.heavyImpact();
}
