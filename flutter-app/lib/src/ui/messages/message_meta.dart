import 'package:flutter/widgets.dart';
import 'package:flutter_app/gen/app_icons.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/ui/theme/glyph.dart';
import 'package:flutter_app/src/ui/theme/palette.dart';
import 'package:flutter_app/src/ui/theme/text_styles.dart';

/// A message's time, and the read ticks on mine.
class MessageMeta extends StatelessWidget {
  const new(this.row, {this.overPhoto = false, super.key});

  final MessageRow row;

  /// White, over a photo.
  final bool overPhoto;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: .min,
    spacing: 3,
    children: [
      Text(
        row.time,
        style: overPhoto ? TextStyles.metaOnPhoto : TextStyles.meta,
      ),
      if (row.mine)
        Glyph(
          AppIcons.ticks,
          width: 17,
          height: 11,
          color: overPhoto ? Palette.white : Palette.read,
        ),
    ],
  );
}
