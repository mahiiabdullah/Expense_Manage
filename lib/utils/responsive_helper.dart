import 'package:flutter/material.dart';

class ResponsiveHelper {
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 768;
  }

  static bool isTablet(BuildContext context) {
    double width = MediaQuery.of(context).size.width;
    return width >= 768 && width < 1024;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1024;
  }

  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  static bool isSmallScreen(BuildContext context) {
    return MediaQuery.of(context).size.height < 600;
  }

  /// Gets responsive padding based on screen size
  static EdgeInsets getResponsivePadding(BuildContext context) {
    if (isMobile(context)) {
      return const EdgeInsets.all(16.0);
    } else if (isTablet(context)) {
      return const EdgeInsets.all(24.0);
    } else {
      return const EdgeInsets.all(32.0);
    }
  }

  /// Gets responsive card constraints
  static BoxConstraints getCardConstraints(BuildContext context) {
    double width = getScreenWidth(context);
    if (isMobile(context)) {
      return BoxConstraints(
        maxWidth: width * 0.95,
        minWidth: 280,
      );
    } else if (isTablet(context)) {
      return const BoxConstraints(
        maxWidth: 600,
        minWidth: 400,
      );
    } else {
      return const BoxConstraints(
        maxWidth: 800,
        minWidth: 600,
      );
    }
  }
}

/// A widget that prevents pixel overflow by making content scrollable
class OverflowSafeColumn extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final EdgeInsets? padding;
  final bool shrinkWrap;

  const OverflowSafeColumn({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.padding,
    this.shrinkWrap = false,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding,
      child: Column(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        mainAxisSize: shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
        children: children,
      ),
    );
  }
}

/// A widget that prevents pixel overflow by making Rows wrap to next line
class OverflowSafeRow extends StatelessWidget {
  final List<Widget> children;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;
  final double spacing;

  const OverflowSafeRow({
    super.key,
    required this.children,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.spacing = 8.0,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: spacing,
      alignment: _getWrapAlignment(mainAxisAlignment),
      crossAxisAlignment: _getWrapCrossAlignment(crossAxisAlignment),
      children: children,
    );
  }

  WrapAlignment _getWrapAlignment(MainAxisAlignment alignment) {
    switch (alignment) {
      case MainAxisAlignment.start:
        return WrapAlignment.start;
      case MainAxisAlignment.end:
        return WrapAlignment.end;
      case MainAxisAlignment.center:
        return WrapAlignment.center;
      case MainAxisAlignment.spaceBetween:
        return WrapAlignment.spaceBetween;
      case MainAxisAlignment.spaceAround:
        return WrapAlignment.spaceAround;
      case MainAxisAlignment.spaceEvenly:
        return WrapAlignment.spaceEvenly;
    }
  }

  WrapCrossAlignment _getWrapCrossAlignment(CrossAxisAlignment alignment) {
    switch (alignment) {
      case CrossAxisAlignment.start:
        return WrapCrossAlignment.start;
      case CrossAxisAlignment.end:
        return WrapCrossAlignment.end;
      case CrossAxisAlignment.center:
        return WrapCrossAlignment.center;
      case CrossAxisAlignment.stretch:
        return WrapCrossAlignment.center; // Wrap doesn't support stretch
      case CrossAxisAlignment.baseline:
        return WrapCrossAlignment.center; // Wrap doesn't support baseline
    }
  }
}

/// Responsive sized box that adapts to screen size
class ResponsiveSizedBox extends StatelessWidget {
  final double height;
  final double? width;
  final double mobileScale;
  final double tabletScale;

  const ResponsiveSizedBox.height(
    this.height, {
    super.key,
    this.mobileScale = 0.8,
    this.tabletScale = 0.9,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    double scaledHeight = height;
    
    if (ResponsiveHelper.isMobile(context)) {
      scaledHeight = height * mobileScale;
    } else if (ResponsiveHelper.isTablet(context)) {
      scaledHeight = height * tabletScale;
    }

    return SizedBox(
      height: scaledHeight,
      width: width,
    );
  }
}
