import 'package:flutter/material.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderWidth;
  final double borderRadius;

  const CustomCard({
    required this.child,
    this.margin = const EdgeInsets.symmetric(vertical: 10.0),
    this.padding = const EdgeInsets.all(20.0),
    this.backgroundColor,
    this.borderColor,
    this.borderWidth = 1.0,
    this.borderRadius = 16.0,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final effectiveBorderColor = borderColor ?? colorScheme.outline;
    final effectiveBackgroundColor = backgroundColor ?? theme.cardColor;

    return Card(
      margin: margin,
      elevation: 1,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: BorderSide(color: effectiveBorderColor, width: borderWidth),
      ),
      color: effectiveBackgroundColor,
      child: Padding(padding: padding!, child: child),
    );
  }
}
