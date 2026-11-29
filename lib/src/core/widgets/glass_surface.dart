import 'dart:ui';

import 'package:flutter/material.dart';

/// A restrained frosted surface for navigation and short, high-priority panels.
/// Keep dense reading content on opaque surfaces for accessibility.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.tint,
    this.blur = 18,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? tint;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = tint ?? (isDark ? const Color(0xFF17283D) : Colors.white);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: base.withValues(alpha: isDark ? .78 : .70),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: (isDark ? Colors.white : const Color(0xFF8EBCE8))
                  .withValues(alpha: isDark ? .13 : .24),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF327FC0).withValues(alpha: .07),
                blurRadius: 24,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
