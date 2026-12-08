import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_app/src/ui/theme/palette.dart';

/// An `AppIcons` glyph drawn in a [width] x [height] box, the way the Nitro
/// UI app draws its SVG there. Each glyph is a square whose side is the
/// longest side of that box, with the drawing centered: the square is laid
/// out whole and centered on the box, overflowing its short side.
class Glyph extends StatelessWidget {
  const new(
    this.icon, {
    required this.width,
    required this.height,
    this.color = Palette.blue,
    this.semanticLabel,
    super.key,
  });

  final IconData icon;
  final double width;
  final double height;
  final Color color;

  /// What the glyph means, or null when it only decorates.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final side = math.max(width, height);
    return SizedBox(
      width: width,
      height: height,
      child: OverflowBox(
        minWidth: side,
        maxWidth: side,
        minHeight: side,
        maxHeight: side,
        child: Icon(
          icon,
          size: side,
          color: color,
          semanticLabel: semanticLabel,
        ),
      ),
    );
  }
}
