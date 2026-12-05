import 'package:flutter/widgets.dart';

/// Screen size classes covering phones, tablets, desktops, and large displays.
enum ScreenSizeClass {
  compact,
  medium,
  expanded,
  large,
}

/// Responsive layout breakpoints and adaptive helpers.
abstract final class ResponsiveHelper {
  static const double compactMaxWidth = 600;
  static const double mediumMaxWidth = 840;
  static const double expandedMaxWidth = 1200;

  static ScreenSizeClass sizeClassOf(BuildContext context) {
    return sizeClassForWidth(MediaQuery.sizeOf(context).width);
  }

  static ScreenSizeClass sizeClassForWidth(double width) {
    if (width < compactMaxWidth) return ScreenSizeClass.compact;
    if (width < mediumMaxWidth) return ScreenSizeClass.medium;
    if (width < expandedMaxWidth) return ScreenSizeClass.expanded;
    return ScreenSizeClass.large;
  }

  static bool isMobile(BuildContext context) =>
      sizeClassOf(context) == ScreenSizeClass.compact;

  static bool isTablet(BuildContext context) =>
      sizeClassOf(context) == ScreenSizeClass.medium;

  static bool isDesktop(BuildContext context) {
    final sizeClass = sizeClassOf(context);
    return sizeClass == ScreenSizeClass.expanded ||
        sizeClass == ScreenSizeClass.large;
  }

  /// Constrains content width on large screens so web layouts stay readable.
  static double maxContentWidth(BuildContext context) {
    return switch (sizeClassOf(context)) {
      ScreenSizeClass.compact => double.infinity,
      ScreenSizeClass.medium => 720,
      ScreenSizeClass.expanded => 1040,
      ScreenSizeClass.large => 1200,
    };
  }

  /// Returns an adaptive grid column count for pitch cards and dashboards.
  static int gridColumnCount(double width) {
    if (width < compactMaxWidth) return 1;
    if (width < mediumMaxWidth) return 2;
    if (width < expandedMaxWidth) return 3;
    return 4;
  }
}

/// Adaptive widget that selects a builder based on [LayoutBuilder] constraints.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final WidgetBuilder mobile;
  final WidgetBuilder? tablet;
  final WidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sizeClass = ResponsiveHelper.sizeClassForWidth(constraints.maxWidth);
        return switch (sizeClass) {
          ScreenSizeClass.compact => mobile(context),
          ScreenSizeClass.medium => (tablet ?? mobile)(context),
          ScreenSizeClass.expanded ||
          ScreenSizeClass.large =>
            (desktop ?? tablet ?? mobile)(context),
        };
      },
    );
  }
}
