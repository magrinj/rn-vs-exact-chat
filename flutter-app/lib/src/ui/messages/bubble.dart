import 'package:flutter/widgets.dart';
import 'package:flutter_app/gen/app_icons.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/ui/theme/glyph.dart';
import 'package:flutter_app/src/ui/theme/palette.dart';

/// A message's bubble, on its author's side: at most 80% of the row wide,
/// with a tail when it opens a run by its author.
class Bubble extends StatelessWidget {
  const new({required this.row, required this.child, this.width, super.key});

  final MessageRow row;

  /// The bubble's fixed width, or null to fit [child].
  final double? width;
  final Widget child;

  static const _radius = Radius.circular(8);
  static const _shadow = [
    BoxShadow(
      color: Color(0x26000000),
      offset: Offset(0, 0.5),
      blurRadius: 0.5,
    ),
  ];
  static const _mine = BoxDecoration(
    color: Palette.outgoing,
    borderRadius: .all(_radius),
    boxShadow: _shadow,
  );
  static const _theirs = BoxDecoration(
    color: Palette.incoming,
    borderRadius: .all(_radius),
    boxShadow: _shadow,
  );
  // The corner under the tail stays square.
  static const _mineFirst = BoxDecoration(
    color: Palette.outgoing,
    borderRadius: .only(
      topLeft: _radius,
      bottomLeft: _radius,
      bottomRight: _radius,
    ),
    boxShadow: _shadow,
  );
  static const _theirsFirst = BoxDecoration(
    color: Palette.incoming,
    borderRadius: .only(
      topRight: _radius,
      bottomLeft: _radius,
      bottomRight: _radius,
    ),
    boxShadow: _shadow,
  );

  @override
  Widget build(BuildContext context) {
    final MessageRow(:mine, :first) = row;
    // The Nitro UI app's BUBBLE_MAX: 80% of the row, inside its 14pt margins.
    final maxWidth = (0.8 * (MediaQuery.widthOf(context) - 28)).floorToDouble();
    Widget bubble = DecoratedBox(
      decoration: switch ((mine, first)) {
        (true, true) => _mineFirst,
        (true, false) => _mine,
        (false, true) => _theirsFirst,
        (false, false) => _theirs,
      },
      child: width == null ? child : SizedBox(width: width, child: child),
    );
    if (first) {
      bubble = Stack(
        clipBehavior: .none,
        children: [
          bubble,
          Positioned(
            top: 0,
            left: mine ? null : -8,
            right: mine ? -8 : null,
            child: Glyph(
              mine ? AppIcons.tailOut : AppIcons.tailIn,
              width: 8,
              height: 13,
              color: mine ? Palette.outgoing : Palette.incoming,
            ),
          ),
        ],
      );
    }
    return Padding(
      padding: .fromLTRB(14, first ? 6 : 2, 14, 0),
      child: Align(
        alignment: mine ? .topRight : .topLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: bubble,
        ),
      ),
    );
  }
}
