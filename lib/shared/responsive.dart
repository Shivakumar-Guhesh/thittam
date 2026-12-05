import 'package:flutter/widgets.dart';

import '../theme/app_sizes.dart';

class Responsive {
  static double widthOf(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static bool isMobile(BuildContext context) =>
      widthOf(context) < AppSizes.mobileBreakpoint;

  static bool hasFixedSidebar(BuildContext context) =>
      widthOf(context) >= AppSizes.sidebarDrawerBreakpoint;

  static bool isDesktop(BuildContext context) =>
      widthOf(context) >= AppSizes.tabletBreakpoint;

  static int carouselVisibleCount(double width) {
    if (width >= AppSizes.tabletBreakpoint) return 3;
    if (width >= AppSizes.mobileBreakpoint) return 2;
    return 1;
  }
}
