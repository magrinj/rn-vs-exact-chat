import 'package:flutter_app/gen/history.dart';
import 'package:flutter_app/src/chat/chat.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/chat/conversation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Chat', () {
    // testWidgets for its fake clock: the timer and clock.now() follow pump.

    testWidgets('receives a message every second', (tester) async {
      final container = ProviderContainer.test();
      expect(container.read(chatProvider).length, historyRows.length);

      await tester.pump(const Duration(seconds: 1));

      final conversation = container.read(chatProvider);
      // Today's day row, then the first incoming text.
      expect(conversation.length, historyRows.length + 2);
      expect(
        conversation[historyRows.length],
        isA<DayRow>().having(
          (r) => r.day,
          'day',
          dayOf(wallClockOf(DateTime.now())),
        ),
      );
      expect(
        conversation[conversation.length - 1],
        isA<TextRow>()
            .having((r) => r.mine, 'mine', isFalse)
            .having((r) => r.first, 'first', isTrue)
            .having((r) => r.text, 'text', incomingText(7919)),
      );
    });

    testWidgets('receives a photo every 9 seconds, a voice note every 13', (
      tester,
    ) async {
      // Reading the chat starts it.
      final container = ProviderContainer.test()..read(chatProvider);

      await tester.pump(const Duration(seconds: 9));
      expect(
        container.read(chatProvider).last,
        isA<PhotoRow>().having((r) => r.photo, 'photo', 10),
      );

      await tester.pump(const Duration(seconds: 4));
      expect(
        container.read(chatProvider).last,
        isA<VoiceRow>().having((r) => r.seconds, 'seconds', 16),
      );
    });

    testWidgets('sends my messages', (tester) async {
      final container = ProviderContainer.test();
      await tester.pump(const Duration(seconds: 1));

      container.read(chatProvider.notifier).send('À tout à l’heure');

      expect(
        container.read(chatProvider).last,
        isA<TextRow>()
            .having((r) => r.mine, 'mine', isTrue)
            .having((r) => r.first, 'first', isTrue)
            .having((r) => r.text, 'text', 'À tout à l’heure'),
      );
    });
  });
}

extension on Conversation {
  ChatRow get last => this[length - 1];
}
