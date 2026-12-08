import 'package:flutter/material.dart';

/// Puntos de quiebre globales basados en el ancho de la ventana.
class ResponsiveBreakpoints {
  static const double mobileMax = 600;
  static const double tabletMax = 1024;
  static const double adminRailMin = 900;
  static const double productDetailTwoColMin = 800;

  static bool isMobile(double width) => width < mobileMax;
  static bool isTablet(double width) => width >= mobileMax && width <= tabletMax;
  static bool isDesktop(double width) => width > tabletMax;
}

/// Centra su hijo y limita su ancho máximo para evitar estiramientos en pantallas anchas.
class ResponsiveCenter extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveCenter({
    super.key,
    required this.child,
    this.maxWidth = 1200,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    );

    if (padding != null) {
      content = Padding(
        padding: padding!,
        child: content,
      );
    }

    return Center(child: content);
  }
}

/// Versión sliver de [ResponsiveCenter] para usar dentro de [CustomScrollView].
class SliverResponsiveCenter extends StatelessWidget {
  final Widget sliver;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const SliverResponsiveCenter({
    super.key,
    required this.sliver,
    this.maxWidth = 1200,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.crossAxisExtent;
        final double horizontalInset = availableWidth > maxWidth
            ? (availableWidth - maxWidth) / 2
            : 0;

        EdgeInsetsGeometry effectivePadding = EdgeInsets.symmetric(
          horizontal: horizontalInset,
        );

        if (padding != null) {
          effectivePadding = padding!.add(effectivePadding);
        }

        return SliverPadding(
          padding: effectivePadding,
          sliver: sliver,
        );
      },
    );
  }
}
