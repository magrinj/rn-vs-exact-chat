import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_app/gen/history.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/chat/conversation.dart';
import 'package:flutter_app/src/chat/message.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'chat.g.dart';

/// The conversation of this session: a message comes in every second, and
/// [send] adds mine.
@Riverpod(keepAlive: true)
class Chat extends _$Chat {
  @override
  Conversation build() {
    // Counted here, not by [Timer.tick], which skips the seconds a late timer
    // missed: every message comes in, in the Nitro UI app's order.
    var received = 0;
    final incoming = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _receive(++received),
    );
    ref.onDispose(incoming.cancel);
    return Conversation.history();
  }

  void send(String text) => state = state.add(
    TextMessage(
      id: state.nextId,
      author: .me,
      timestamp: wallClockOf(clock.now()),
      text: text,
    ),
  );

  /// Adds the [n]th incoming message: a photo every 9 seconds, a voice note
  /// every 13, a text replayed from the history otherwise.
  void _receive(int n) {
    final id = state.nextId;
    final at = wallClockOf(clock.now());
    state = state.add(switch (n) {
      _ when n % 9 == 0 => PhotoMessage(
        id: id,
        author: .them,
        timestamp: at,
        photo: photoFileName(1 + n % 30),
      ),
      _ when n % 13 == 0 => VoiceMessage(
        id: id,
        author: .them,
        timestamp: at,
        duration: 3 + n % 40,
      ),
      _ => TextMessage(
        id: id,
        author: .them,
        timestamp: at,
        text: incomingText(n * 7919),
      ),
    });
  }
}
