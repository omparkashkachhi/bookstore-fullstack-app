import 'package:flutter/material.dart';

/// Breakpoints + helpers so every screen adapts to phone / tablet / desktop.
class Responsive {
  static double width(BuildContext c) => MediaQuery.sizeOf(c).width;
  static bool isMobile(BuildContext c) => width(c) < 600;
  static bool isTablet(BuildContext c) => width(c) >= 600 && width(c) < 1024;
  static bool isDesktop(BuildContext c) => width(c) >= 1024;

  /// Horizontal page padding grows with the screen.
  static double pad(BuildContext c) => isMobile(c) ? 16 : (isTablet(c) ? 24 : 32);

  /// Pick a value by screen size.
  static T value<T>(BuildContext c, {required T mobile, T? tablet, T? desktop}) {
    if (isDesktop(c)) return desktop ?? tablet ?? mobile;
    if (isTablet(c)) return tablet ?? mobile;
    return mobile;
  }
}

/// Centers content and limits its width on big screens (tablets / web).
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 1100});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
      );
}
