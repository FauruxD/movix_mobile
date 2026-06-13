import 'package:flutter/widgets.dart';

class Responsive {
  const Responsive._();

  static bool isTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).shortestSide >= 600;
  }

  static double pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) return 40;
    if (width >= 600) return 28;
    return 14;
  }

  static int movieGridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 1000) return 5;
    if (width >= 720) return 4;
    if (width >= 520) return 3;
    return 2;
  }

  static int compactGridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= 900) return 5;
    if (width >= 600) return 4;
    return 3;
  }

  static double maxContentWidth(BuildContext context) {
    return isTablet(context) ? 980 : double.infinity;
  }
}
