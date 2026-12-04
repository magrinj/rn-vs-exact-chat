import 'package:flutter/widgets.dart';
import 'package:flutter_app/gen/app_icons.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/chat/labels.dart';
import 'package:flutter_app/src/ui/messages/bubble.dart';
import 'package:flutter_app/src/ui/messages/message_meta.dart';
import 'package:flutter_app/src/ui/theme/glyph.dart';
import 'package:flutter_app/src/ui/theme/text_styles.dart';

/// A voice note: play, the waveform, its length and its time.
class VoiceBubble extends StatelessWidget {
  const new(this.row, {super.key});

  final VoiceRow row;

  static const _dotMine = BoxDecoration(
    color: Color(0xFF53BDEB),
    shape: .circle,
  );
  static const _dotTheirs = BoxDecoration(
    color: Color(0xFF34B7F1),
    shape: .circle,
  );

  @override
  Widget build(BuildContext context) => Bubble(
    row: row,
    width: 262,
    child: SizedBox(
      height: 54,
      child: Padding(
        padding: const .only(left: 12, right: 10),
        child: Row(
          spacing: 12,
          children: [
            const Glyph(
              AppIcons.play,
              width: 20,
              height: 22,
              color: Color(0xFF8696A0),
            ),
            Expanded(
              child: Padding(
                padding: const .only(top: 7),
                child: Column(
                  crossAxisAlignment: .stretch,
                  spacing: 2,
                  children: [
                    Row(
                      spacing: 3,
                      children: [
                        DecoratedBox(
                          decoration: row.mine ? _dotMine : _dotTheirs,
                          child: const SizedBox.square(dimension: 11),
                        ),
                        // 194pt wide in a 262pt bubble; stretched to the
                        // room left in a narrower one, as in the Nitro UI app.
                        Expanded(
                          child: FittedBox(
                            fit: .fill,
                            child: Glyph(
                              _waveform(row.id),
                              width: 194,
                              height: 26,
                              color: row.mine
                                  ? const Color(0x66000000)
                                  : const Color(0x4D000000),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Text(
                          durationLabel(row.seconds),
                          style: TextStyles.meta,
                        ),
                        MessageMeta(row),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// One of six waveforms, picked by the message id.
  static IconData _waveform(int id) => switch (id % 6) {
    0 => AppIcons.wave0,
    1 => AppIcons.wave1,
    2 => AppIcons.wave2,
    3 => AppIcons.wave3,
    4 => AppIcons.wave4,
    _ => AppIcons.wave5,
  };
}
