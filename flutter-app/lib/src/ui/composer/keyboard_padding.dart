import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Lifts [child] above the keyboard, or the home indicator: only this
/// rebuilds while the keyboard moves.
class KeyboardPadding extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottom = math.max(
      MediaQuery.viewInsetsOf(context).bottom,
      MediaQuery.viewPaddingOf(context).bottom,
    );
    return Padding(padding: .fromLTRB(10, 6, 10, 6 + bottom), child: child);
  }
}
