import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/chat/labels.dart';
import 'package:flutter_app/src/ui/theme/text_styles.dart';

/// The date of the messages below, in a pill.
class DaySeparator extends StatelessWidget {
  const new(this.row, {super.key});

  final DayRow row;

  static const _pill = BoxDecoration(
    color: Color(0xE6FFFFFF),
    borderRadius: .all(.circular(8)),
    boxShadow: [
      BoxShadow(
        color: Color(0x1F000000),
        offset: Offset(0, 0.5),
        blurRadius: 0.5,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: Center(
      child: DecoratedBox(
        decoration: _pill,
        child: Padding(
          padding: const .symmetric(horizontal: 10, vertical: 4),
          // The only text that depends on the date: made when it is drawn.
          child: Text(
            dayLabel(row.day, now: wallClockOf(clock.now())),
            style: TextStyles.day,
          ),
        ),
      ),
    ),
  );
}
