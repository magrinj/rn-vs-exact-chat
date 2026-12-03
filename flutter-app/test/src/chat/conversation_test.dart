import 'package:flutter_app/gen/history.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/chat/conversation.dart';
import 'package:flutter_app/src/chat/message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Conversation', () {
    test('starts with the bundled history', () {
      final conversation = Conversation.history();

      expect(conversation.length, historyRows.length);
      expect(conversation.nextId, 10001);
      expect(conversation[0], isA<DayRow>());
      expect(
        conversation[1],
        isA<TextRow>().having((r) => r.text, 'text', "J'ai hâte !"),
      );
      expect(
        conversation[conversation.length - 1],
        isA<TextRow>().having((r) => r.text, 'text', 'Bien vu 👌'),
      );
    });

    test('adds a message after the history, without changing it', () {
      final history = Conversation.history();
      final at = DateTime.utc(2026, 12, 3, 15);

      final first = history.add(
        TextMessage(
          id: history.nextId,
          author: .them,
          timestamp: at,
          text: 'Coucou',
        ),
      );
      final second = first.add(
        TextMessage(
          id: first.nextId,
          author: .them,
          timestamp: at,
          text: 'Ça va ?',
        ),
      );

      // A new day, then a message; then one more message.
      expect(first.length, history.length + 2);
      expect(first[history.length], isA<DayRow>());
      expect(second.length, first.length + 1);
      expect(second.nextId, history.nextId + 2);
      expect(
        second[second.length - 1],
        isA<TextRow>()
            .having((r) => r.text, 'text', 'Ça va ?')
            .having((r) => r.first, 'first', isFalse),
      );
      // Older conversations still see their own rows.
      expect(history.length, historyRows.length);
      expect(
        first[first.length - 1],
        isA<TextRow>().having((r) => r.text, 'text', 'Coucou'),
      );
    });
  });
}
