import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Enables smooth touch, mouse, and trackpad drag scrolling across horizontal
/// lists and carousels on Web and desktop without altering mobile touch feel.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };
}
