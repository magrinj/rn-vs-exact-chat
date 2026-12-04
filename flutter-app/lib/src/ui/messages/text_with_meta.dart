import 'package:flutter/widgets.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/ui/messages/message_meta.dart';
import 'package:flutter_app/src/ui/theme/text_styles.dart';

/// A message's text, with its time in the bottom right corner over room kept
/// for it at the end of the last line.
class TextWithMeta extends StatelessWidget {
  const new(
    this.row,
    this.text, {
    required this.padding,
    required this.metaRight,
    required this.metaBottom,
    super.key,
  });

  final MessageRow row;
  final String text;
  final EdgeInsets padding;
  final double metaRight;
  final double metaBottom;

  // Non-breaking figure spaces, closed by a blank braille cell so the run is
  // not trimmed as trailing whitespace: WhatsApp's trick, and the Nitro UI
  // app's. Mine are longer: they also make room for the ticks.
  static const _roomTheirs = '\u2007\u2007\u2007\u2007\u2800';
  static const _roomMine = '\u2007\u2007\u2007\u2007\u2007\u2007\u2800';

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Padding(
        padding: padding,
        child: Text(
          text + (row.mine ? _roomMine : _roomTheirs),
          strutStyle: TextStyles.bodyLines,
          textWidthBasis: .longestLine,
        ),
      ),
      Positioned(right: metaRight, bottom: metaBottom, child: MessageMeta(row)),
    ],
  );
}
