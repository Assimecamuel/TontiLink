import 'dart:math' as math;

import 'package:flutter/material.dart';

/// ============================================================================
/// Système responsive centralisé de TontiLink
/// ============================================================================
///
/// Tout ce qui concerne l'adaptation aux tailles d'écran passe par ce fichier :
///
///  * [Breakpoints]        : les seuils de largeur (en pixels logiques)
///  * [ScreenType]         : la catégorie d'appareil (petit téléphone … très grand écran)
///  * [LayoutClass]        : la classe de mise en page (compacte / moyenne / étendue)
///  * [Responsive]         : calculs (marges, colonnes, largeur de sidebar, dialogues…)
///  * `context.xxx`        : raccourcis (extension [ResponsiveContext])
///  * Widgets réutilisables : [ResponsiveBuilder], [ResponsiveVisibility],
///    [ResponsiveGrid], [SplitRow], [ScrollableTable], [AdaptiveDataView],
///    [ResponsiveDialog], [showResponsiveBottomSheet], [ResponsiveScope].
///
/// Règle d'or : on se base sur la largeur DISPONIBLE (LayoutBuilder) pour
/// organiser un composant, et sur la largeur de l'ÉCRAN (MediaQuery) pour
/// choisir la navigation. Ainsi un composant reste correct qu'il soit placé
/// pleine page, à côté d'une sidebar ou dans une colonne étroite.

// -----------------------------------------------------------------------------
// Seuils
// -----------------------------------------------------------------------------

/// Seuils de largeur (pixels logiques).
class Breakpoints {
  const Breakpoints._();

  /// 320–360 : petits smartphones.
  static const double smallPhone = 360;

  /// 360–430 : smartphones standards.
  static const double phone = 430;

  /// 430–600 : grands smartphones.
  static const double largePhone = 600;

  /// 600–900 : tablettes.
  static const double tablet = 900;

  /// 900–1200 : grandes tablettes.
  static const double largeTablet = 1200;

  /// 1200–1440 : ordinateurs portables.
  static const double laptop = 1440;

  /// 1440–1920 : écrans desktop (au-delà : très grands écrans).
  static const double desktop = 1920;

  /// À partir de cette largeur la barre latérale est fixe (comportement
  /// historique de l'application, conservé).
  static const double sidebar = 1024;

  /// Largeur maximale du contenu : évite des pages excessivement étirées.
  static const double contentMax = 1440;
}

/// Catégorie d'appareil.
enum ScreenType {
  smallPhone, // < 360
  phone, // 360 – 430
  largePhone, // 430 – 600
  tablet, // 600 – 900
  largeTablet, // 900 – 1200
  laptop, // 1200 – 1440
  desktop, // 1440 – 1920
  ultraWide, // > 1920
}

/// Classe de mise en page, inspirée des « window size classes » de Material.
enum LayoutClass {
  /// < 600 : téléphone. Navigation inférieure + tiroir, contenu empilé.
  compact,

  /// 600 – 1023 : tablette. Rail de navigation + tiroir, contenu sur 2 colonnes.
  medium,

  /// ≥ 1024 : ordinateur / grande tablette paysage. Sidebar fixe.
  expanded,
}

// -----------------------------------------------------------------------------
// Calculs
// -----------------------------------------------------------------------------

/// Fonctions utilitaires pures (testables sans widget).
class Responsive {
  const Responsive._();

  static ScreenType typeOf(double width) {
    if (width < Breakpoints.smallPhone) return ScreenType.smallPhone;
    if (width < Breakpoints.phone) return ScreenType.phone;
    if (width < Breakpoints.largePhone) return ScreenType.largePhone;
    if (width < Breakpoints.tablet) return ScreenType.tablet;
    if (width < Breakpoints.largeTablet) return ScreenType.largeTablet;
    if (width < Breakpoints.laptop) return ScreenType.laptop;
    if (width < Breakpoints.desktop) return ScreenType.desktop;
    return ScreenType.ultraWide;
  }

  static LayoutClass layoutOf(double width) {
    if (width < Breakpoints.largePhone) return LayoutClass.compact;
    if (width < Breakpoints.sidebar) return LayoutClass.medium;
    return LayoutClass.expanded;
  }

  /// Marge extérieure d'une page.
  static double pagePadding(double width) {
    if (width < Breakpoints.smallPhone) return 12;
    if (width < Breakpoints.largePhone) return 16;
    if (width < Breakpoints.tablet) return 20;
    if (width < Breakpoints.largeTablet) return 24;
    return 28;
  }

  /// Espacement entre cartes / sections.
  static double gutter(double width) {
    if (width < Breakpoints.largePhone) return 12;
    if (width < Breakpoints.largeTablet) return 16;
    return 20;
  }

  /// Largeur de la barre latérale fixe (plus étroite sur petit portable).
  static double sidebarWidth(double width) => width < 1280 ? 232 : 268;

  /// Largeur du rail de navigation des tablettes.
  static const double railWidth = 84;

  /// Nombre de colonnes d'une grille selon la largeur disponible.
  ///
  /// [minTileWidth] est la largeur minimale confortable d'une tuile ; on
  /// affiche autant de colonnes que possible, bornées par [maxColumns].
  static int columnsFor(
    double availableWidth, {
    double minTileWidth = 280,
    double spacing = 16,
    int maxColumns = 4,
  }) {
    if (!availableWidth.isFinite || availableWidth <= 0) return 1;
    final n = ((availableWidth + spacing) / (minTileWidth + spacing)).floor();
    return n.clamp(1, math.max(1, maxColumns));
  }

  /// Largeur d'un dialogue : la préférée, sans jamais dépasser l'écran.
  static double dialogWidth(double screenWidth, double preferred) {
    final inset = dialogHorizontalInset(screenWidth);
    return math.min(preferred, math.max(0, screenWidth - inset * 2));
  }

  /// Marge horizontale autour des dialogues (réduite sur petit écran).
  static double dialogHorizontalInset(double screenWidth) =>
      screenWidth < Breakpoints.largePhone ? 12 : 40;

  /// Sélectionne une valeur selon la classe de mise en page.
  static T pick<T>(
    double width, {
    required T compact,
    T? medium,
    T? expanded,
  }) {
    switch (layoutOf(width)) {
      case LayoutClass.compact:
        return compact;
      case LayoutClass.medium:
        return medium ?? compact;
      case LayoutClass.expanded:
        return expanded ?? medium ?? compact;
    }
  }
}

// -----------------------------------------------------------------------------
// Raccourcis `context.xxx`
// -----------------------------------------------------------------------------

extension ResponsiveContext on BuildContext {
  Size get screenSize => MediaQuery.sizeOf(this);
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;

  ScreenType get screenType => Responsive.typeOf(screenWidth);
  LayoutClass get layoutClass => Responsive.layoutOf(screenWidth);

  bool get isCompact => layoutClass == LayoutClass.compact;
  bool get isMedium => layoutClass == LayoutClass.medium;
  bool get isExpanded => layoutClass == LayoutClass.expanded;

  /// Téléphone (< 600).
  bool get isPhone => screenWidth < Breakpoints.largePhone;

  /// Tablette (600 – 1200).
  bool get isTabletSize =>
      screenWidth >= Breakpoints.largePhone &&
      screenWidth < Breakpoints.largeTablet;

  /// Ordinateur (≥ 1200).
  bool get isDesktopSize => screenWidth >= Breakpoints.largeTablet;

  bool get isLandscape =>
      MediaQuery.orientationOf(this) == Orientation.landscape;

  /// Écran bas (téléphone en paysage…) : on compacte les en-têtes.
  bool get isShortScreen => screenHeight < 480;

  double get pagePadding => Responsive.pagePadding(screenWidth);
  double get gutter => Responsive.gutter(screenWidth);

  /// Hauteur du clavier à l'écran (0 s'il est fermé).
  double get keyboardInset => MediaQuery.viewInsetsOf(this).bottom;

  /// Choisit une valeur selon la classe de mise en page.
  T responsiveValue<T>({required T compact, T? medium, T? expanded}) =>
      Responsive.pick(
        screenWidth,
        compact: compact,
        medium: medium,
        expanded: expanded,
      );
}

// -----------------------------------------------------------------------------
// Widgets
// -----------------------------------------------------------------------------

/// Construit un widget différent selon la largeur DISPONIBLE (pas celle de l'écran).
class ResponsiveBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, LayoutClass layout) builder;

  const ResponsiveBuilder({super.key, required this.builder});

  /// Variante déclarative.
  factory ResponsiveBuilder.when({
    Key? key,
    required Widget compact,
    Widget? medium,
    Widget? expanded,
  }) {
    return ResponsiveBuilder(
      key: key,
      builder: (context, layout) {
        switch (layout) {
          case LayoutClass.compact:
            return compact;
          case LayoutClass.medium:
            return medium ?? compact;
          case LayoutClass.expanded:
            return expanded ?? medium ?? compact;
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        return builder(context, Responsive.layoutOf(w));
      },
    );
  }
}

/// Affiche / masque un enfant selon la largeur disponible.
///
/// ```dart
/// ResponsiveVisibility(visibleFrom: Breakpoints.largePhone, child: ...)
/// ```
class ResponsiveVisibility extends StatelessWidget {
  final Widget child;

  /// Visible à partir de cette largeur (incluse).
  final double? visibleFrom;

  /// Visible en dessous de cette largeur (exclue).
  final double? visibleBelow;

  /// Widget affiché quand [child] est masqué.
  final Widget replacement;

  const ResponsiveVisibility({
    super.key,
    required this.child,
    this.visibleFrom,
    this.visibleBelow,
    this.replacement = const SizedBox.shrink(),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final okFrom = visibleFrom == null || w >= visibleFrom!;
        final okBelow = visibleBelow == null || w < visibleBelow!;
        return (okFrom && okBelow) ? child : replacement;
      },
    );
  }
}

/// Page de contenu : défile, est centrée, limitée en largeur, avec marges
/// adaptatives et prise en compte du clavier.
class ResponsivePage extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsets? padding;
  final ScrollController? controller;

  const ResponsivePage({
    super.key,
    required this.child,
    this.maxWidth = Breakpoints.contentMax,
    this.padding,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final p = padding ?? EdgeInsets.all(context.pagePadding);
    return SingleChildScrollView(
      controller: controller,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: p.copyWith(bottom: p.bottom + context.keyboardInset),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

/// Grille responsive : le nombre de colonnes dépend de la largeur disponible.
///
/// Contrairement à `GridView`, la hauteur de chaque tuile s'adapte à son
/// contenu : aucune `childAspectRatio` à deviner, donc aucun texte coupé
/// quand la police système est agrandie.
class ResponsiveGrid extends StatelessWidget {
  final List<Widget> children;
  final double minTileWidth;
  final int maxColumns;
  final double spacing;
  final double runSpacing;

  /// Force toutes les tuiles d'une même ligne à avoir la même hauteur.
  /// À éviter si une tuile contient un `LayoutBuilder` (non supporté par
  /// `IntrinsicHeight`).
  final bool equalHeight;

  const ResponsiveGrid({
    super.key,
    required this.children,
    this.minTileWidth = 280,
    this.maxColumns = 4,
    this.spacing = 16,
    this.runSpacing = 16,
    this.equalHeight = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final cols = Responsive.columnsFor(
          available,
          minTileWidth: minTileWidth,
          spacing: spacing,
          maxColumns: maxColumns,
        );

        if (cols == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(height: runSpacing),
                children[i],
              ],
            ],
          );
        }

        if (!equalHeight) {
          final tileWidth = (available - spacing * (cols - 1)) / cols;
          return Wrap(
            spacing: spacing,
            runSpacing: runSpacing,
            children: [
              for (final c in children) SizedBox(width: tileWidth, child: c),
            ],
          );
        }

        final rows = <Widget>[];
        for (var start = 0; start < children.length; start += cols) {
          final slice = children.skip(start).take(cols).toList();
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < cols; i++) ...[
                    if (i > 0) SizedBox(width: spacing),
                    Expanded(
                      child: i < slice.length ? slice[i] : const SizedBox(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) SizedBox(height: runSpacing),
              rows[i],
            ],
          ],
        );
      },
    );
  }
}

/// Rangée « contenu principal + élément secondaire » (typiquement un en-tête
/// de page : titre à gauche, bouton d'action à droite).
///
/// * Assez large : [start] prend toute la place restante et [end] reste à droite.
/// * Étroit (< [stackBelow]) : [end] passe sous [start] au lieu de déborder.
///
/// Remplace avantageusement `Row(mainAxisAlignment: spaceBetween, ...)` qui
/// provoque un « RenderFlex overflowed » dès que le texte est long.
class SplitRow extends StatelessWidget {
  final Widget start;
  final Widget? end;

  /// Largeur disponible en dessous de laquelle [end] passe sous [start].
  /// 0 = ne jamais empiler (le texte de [start] revient simplement à la ligne).
  final double stackBelow;

  final double spacing;
  final CrossAxisAlignment crossAxisAlignment;

  const SplitRow({
    super.key,
    required this.start,
    this.end,
    this.stackBelow = 0,
    this.spacing = 12,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final trailing = end;
    if (trailing == null) return start;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Largeur non bornée (ex. dans un défilement horizontal) : on ne peut
        // pas utiliser Expanded, on garde les enfants à leur taille naturelle.
        if (!constraints.hasBoundedWidth) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: crossAxisAlignment,
            children: [start, SizedBox(width: spacing), trailing],
          );
        }

        if (constraints.maxWidth < stackBelow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              start,
              SizedBox(height: spacing),
              trailing,
            ],
          );
        }

        return Row(
          crossAxisAlignment: crossAxisAlignment,
          children: [
            Expanded(child: start),
            SizedBox(width: spacing),
            // [end] garde sa taille naturelle mais ne dépasse jamais 60 % de
            // la largeur : [start] conserve toujours de la place.
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.6),
              child: trailing,
            ),
          ],
        );
      },
    );
  }
}

/// Ligne de formulaire : les champs sont côte à côte quand la largeur
/// disponible est suffisante, et EMPILÉS sinon (téléphone) pour rester
/// confortables à remplir. À ne pas utiliser dans un `AlertDialog`.
class ResponsiveFormRow extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  /// Largeur disponible à partir de laquelle les champs passent côte à côte.
  final double sideBySideFrom;

  const ResponsiveFormRow({
    super.key,
    required this.children,
    this.spacing = 16,
    this.sideBySideFrom = 520,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.hasBoundedWidth &&
            constraints.maxWidth >= sideBySideFrom;
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(width: spacing),
                Expanded(child: children[i]),
              ],
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) SizedBox(height: spacing),
              children[i],
            ],
          ],
        );
      },
    );
  }
}

/// Marque, dans un [AdaptiveRow], l'enfant qui doit se réduire (texte qui
/// passe à la ligne / s'abrège) quand la place manque.
class ShrinkChild extends StatelessWidget {
  final Widget child;

  const ShrinkChild({super.key, required this.child});

  @override
  Widget build(BuildContext context) => child;
}

/// `Row` qui ne déborde jamais : les enfants enveloppés dans [ShrinkChild]
/// deviennent flexibles quand la largeur est bornée, et restent à leur taille
/// naturelle quand elle ne l'est pas (défilement horizontal, `Wrap`…), cas où
/// un `Flexible` lèverait une exception.
///
/// ⚠️ À ne pas placer dans le contenu d'un `AlertDialog` (qui utilise
/// `IntrinsicWidth`, incompatible avec `LayoutBuilder`) : y utiliser
/// directement `Row` + `Flexible`.
class AdaptiveRow extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final MainAxisSize mainAxisSize;
  final CrossAxisAlignment crossAxisAlignment;

  const AdaptiveRow({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.max,
    this.crossAxisAlignment = CrossAxisAlignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bounded = constraints.hasBoundedWidth;
        return Row(
          mainAxisAlignment: mainAxisAlignment,
          mainAxisSize: mainAxisSize,
          crossAxisAlignment: crossAxisAlignment,
          children: [
            for (final c in children)
              if (c is ShrinkChild)
                (bounded ? Flexible(child: c.child) : c.child)
              else
                c,
          ],
        );
      },
    );
  }
}

/// Tableau à colonnes : garde sa largeur minimale [minWidth] et défile
/// horizontalement UNIQUEMENT quand la place manque.
class ScrollableTable extends StatefulWidget {
  final double minWidth;
  final Widget child;

  const ScrollableTable({
    super.key,
    required this.minWidth,
    required this.child,
  });

  @override
  State<ScrollableTable> createState() => _ScrollableTableState();
}

class _ScrollableTableState extends State<ScrollableTable> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth ||
            constraints.maxWidth >= widget.minWidth) {
          return widget.child;
        }
        return Scrollbar(
          controller: _controller,
          child: SingleChildScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            child: SizedBox(width: widget.minWidth, child: widget.child),
          ),
        );
      },
    );
  }
}

/// Affiche des données sous forme de TABLEAU quand la largeur le permet,
/// sinon sous forme de CARTES empilées (lisibles sur téléphone).
class AdaptiveDataView<T> extends StatelessWidget {
  final List<T> items;

  /// Largeur disponible à partir de laquelle on affiche le tableau.
  final double tableFrom;

  final Widget Function(BuildContext context, List<T> items) tableBuilder;
  final Widget Function(BuildContext context, T item) cardBuilder;
  final double cardSpacing;
  final Widget? empty;

  const AdaptiveDataView({
    super.key,
    required this.items,
    required this.tableBuilder,
    required this.cardBuilder,
    this.tableFrom = 860,
    this.cardSpacing = 12,
    this.empty,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty && empty != null) return empty!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        if (w >= tableFrom) return tableBuilder(context, items);
        return Column(
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) SizedBox(height: cardSpacing),
              cardBuilder(context, items[i]),
            ],
          ],
        );
      },
    );
  }
}

/// Dialogue adaptatif : largeur bornée à l'écran, hauteur bornée, contenu
/// scrollable (clavier, paysage, grande police).
class ResponsiveDialog extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;
  final Color? backgroundColor;
  final double radius;

  const ResponsiveDialog({
    super.key,
    required this.child,
    this.maxWidth = 480,
    this.padding = const EdgeInsets.all(24),
    this.backgroundColor,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final inset = Responsive.dialogHorizontalInset(size.width);
    return Dialog(
      backgroundColor: backgroundColor,
      insetPadding: EdgeInsets.symmetric(horizontal: inset, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: math.max(200, size.height - 48),
        ),
        child: SingleChildScrollView(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

/// Feuille modale adaptative : plein écran possible, défilante, centrée et
/// bornée sur grand écran, au-dessus des barres système.
Future<T?> showResponsiveBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  double maxWidth = 640,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(maxWidth: maxWidth),
    builder: (ctx) => SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: builder(ctx),
    ),
  );
}

/// À placer au-dessus de l'application (MaterialApp.builder) : borne le
/// facteur d'agrandissement du texte pour que l'interface reste utilisable
/// tout en respectant les réglages d'accessibilité.
class ResponsiveScope extends StatelessWidget {
  final Widget child;
  final double minTextScale;
  final double maxTextScale;

  const ResponsiveScope({
    super.key,
    required this.child,
    this.minTextScale = 0.85,
    this.maxTextScale = 1.35,
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return MediaQuery(
      data: mq.copyWith(
        textScaler: mq.textScaler.clamp(
          minScaleFactor: minTextScale,
          maxScaleFactor: maxTextScale,
        ),
      ),
      child: child,
    );
  }
}
