import 'package:flutter/material.dart';

import '../responsive/responsive.dart';

// Tout le système responsive vit dans `core/responsive/responsive.dart`.
// Ce fichier est conservé pour la compatibilité des imports existants : il
// ré-exporte le système central (Breakpoints, Responsive, SplitRow, …).
export '../responsive/responsive.dart';

/// Ancienne API statique, conservée et alignée sur les nouveaux seuils.
///
///  * mobile  : < 600  (téléphones)
///  * tablette: 600 – 1023
///  * desktop : ≥ 1024 (sidebar fixe)
class ResponsiveHelper {
  const ResponsiveHelper._();

  static const double mobileBreakpoint = Breakpoints.largePhone;
  static const double tabletBreakpoint = Breakpoints.sidebar;
  static const double desktopReferenceWidth = Breakpoints.contentMax;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= mobileBreakpoint && w < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= tabletBreakpoint;

  static double contentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width > Breakpoints.contentMax ? Breakpoints.contentMax : width;
  }
}
