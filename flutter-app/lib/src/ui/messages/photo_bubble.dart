import 'package:flutter/widgets.dart';
import 'package:flutter_app/gen/photos.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/ui/messages/bubble.dart';
import 'package:flutter_app/src/ui/messages/message_meta.dart';
import 'package:flutter_app/src/ui/messages/text_with_meta.dart';

/// A photo, 250pt wide, with its caption below or its time over it.
class PhotoBubble extends StatelessWidget {
  const new(this.row, {super.key});

  final PhotoRow row;

  static const _width = 250.0;

  static const _timePill = BoxDecoration(
    color: Color(0x40000000),
    borderRadius: .all(.circular(9)),
  );

  @override
  Widget build(BuildContext context) {
    final picture = photo(row.photo);
    // Decoded at the size it is drawn, once: the image cache keeps it.
    final pixels = (_width * MediaQuery.devicePixelRatioOf(context)).round();
    final image = SizedBox(
      width: _width,
      height: (_width * picture.height / picture.width).roundToDouble(),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: const .all(.circular(6)),
          image: DecorationImage(
            image: ResizeImage(ExactAssetImage(picture.asset), width: pixels),
            fit: .cover,
          ),
        ),
      ),
    );
    final caption = row.caption;
    return Bubble(
      row: row,
      width: _width + 6,
      child: caption == null
          ? Stack(
              children: [
                Padding(padding: const .all(3), child: image),
                Positioned(
                  right: 9,
                  bottom: 9,
                  child: DecoratedBox(
                    decoration: _timePill,
                    child: Padding(
                      padding: const .symmetric(horizontal: 6, vertical: 2),
                      child: MessageMeta(row, overPhoto: true),
                    ),
                  ),
                ),
              ],
            )
          : Padding(
              padding: const .all(3),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  image,
                  TextWithMeta(
                    row,
                    caption,
                    padding: const .fromLTRB(6, 5, 6, 4),
                    metaRight: 5,
                    metaBottom: 2,
                  ),
                ],
              ),
            ),
    );
  }
}
