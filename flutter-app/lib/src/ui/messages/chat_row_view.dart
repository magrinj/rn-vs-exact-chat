import 'package:flutter/widgets.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/ui/messages/day_separator.dart';
import 'package:flutter_app/src/ui/messages/photo_bubble.dart';
import 'package:flutter_app/src/ui/messages/text_bubble.dart';
import 'package:flutter_app/src/ui/messages/voice_bubble.dart';

/// A row of the conversation.
class ChatRowView extends StatelessWidget {
  const new(this.row, {super.key});

  final ChatRow row;

  @override
  Widget build(BuildContext context) => switch (row) {
    final DayRow day => DaySeparator(day),
    final TextRow text => TextBubble(text),
    final PhotoRow photo => PhotoBubble(photo),
    final VoiceRow voice => VoiceBubble(voice),
  };
}
