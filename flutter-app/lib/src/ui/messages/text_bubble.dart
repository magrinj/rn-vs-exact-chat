import 'package:flutter/widgets.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/ui/messages/bubble.dart';
import 'package:flutter_app/src/ui/messages/text_with_meta.dart';

class TextBubble extends StatelessWidget {
  const new(this.row, {super.key});

  final TextRow row;

  @override
  Widget build(BuildContext context) => Bubble(
    row: row,
    child: TextWithMeta(
      row,
      row.text,
      padding: const .fromLTRB(9, 6, 9, 7),
      metaRight: 8,
      metaBottom: 5,
    ),
  );
}
