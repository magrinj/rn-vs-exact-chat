import 'dart:convert';
import 'dart:io';

import 'package:flutter_app/src/chat/message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Message', () {
    test('decodes a text message', () {
      final message = Message.fromJson(
        '{"id": 4, "author": "them", "timestamp": "2025-01-06T08:26:15Z", '
        '"type": "text", "text": "Et là je suis enfin dans le métro 🚇"}',
      );

      expect(
        message,
        TextMessage(
          id: 4,
          author: .them,
          timestamp: DateTime.utc(2025, 1, 6, 8, 26, 15),
          text: 'Et là je suis enfin dans le métro 🚇',
        ),
      );
      expect(message.mine, isFalse);
    });

    test('decodes a photo, with or without a caption', () {
      final photo = Message.fromJson(
        '{"id": 5, "author": "me", "timestamp": "2025-01-06T08:26:32Z", '
        '"type": "photo", "photo": "photo_24.jpg"}',
      );
      final captioned = Message.fromJson(
        '{"id": 17, "author": "them", "timestamp": "2025-01-06T15:03:10Z", '
        '"type": "photo", "photo": "photo_10.jpg", "text": "Trop beau non ?"}',
      );

      expect(photo, isA<PhotoMessage>().having((m) => m.text, 'text', isNull));
      expect(photo.mine, isTrue);
      expect(
        captioned,
        isA<PhotoMessage>()
            .having((m) => m.photo, 'photo', 'photo_10.jpg')
            .having((m) => m.text, 'text', 'Trop beau non ?'),
      );
    });

    test('decodes a voice note', () {
      final message = Message.fromJson(
        '{"id": 18, "author": "them", "timestamp": "2025-01-06T15:07:41Z", '
        '"type": "voice", "duration": 17}',
      );

      expect(message, isA<VoiceMessage>().having((m) => m.duration, 'd', 17));
    });

    test('decodes all of data/messages.json', () {
      final json = File('../data/messages.json').readAsStringSync();
      final messages = (jsonDecode(json) as List<Object?>)
          .cast<Map<String, dynamic>>()
          .map(Message.fromMap)
          .toList();

      // The split described in data/README.md.
      expect(messages, hasLength(10000));
      expect(messages.whereType<TextMessage>(), hasLength(7904));
      expect(messages.whereType<PhotoMessage>(), hasLength(1243));
      expect(messages.whereType<VoiceMessage>(), hasLength(853));
    });
  });
}
