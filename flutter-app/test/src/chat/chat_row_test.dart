import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/chat/message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final monday = DateTime.utc(2025, 1, 6, 8, 5);
  final mondayNumber = dayOf(monday);

  TextMessage text(int id, Author author, DateTime at) =>
      .new(id: id, author: author, timestamp: at, text: 'Salut');

  group('rowsOf', () {
    test('opens a conversation with the day and a first message', () {
      final rows = rowsOf(text(1, .me, monday), after: null).toList();

      expect(
        rows,
        orderedEquals([
          isA<DayRow>().having((r) => r.day, 'day', mondayNumber),
          isA<TextRow>()
              .having((r) => r.id, 'id', 1)
              .having((r) => r.time, 'time', '08:05')
              .having((r) => r.mine, 'mine', isTrue)
              .having((r) => r.first, 'first', isTrue)
              .having((r) => r.text, 'text', 'Salut'),
        ]),
      );
    });

    test('continues a run by the same author on the same day', () {
      final rows = rowsOf(
        text(2, .me, monday),
        after: (day: mondayNumber, mine: true),
      ).toList();

      expect(
        rows,
        orderedEquals([
          isA<TextRow>().having((r) => r.first, 'first', isFalse),
        ]),
      );
    });

    test('opens a run when the author changes', () {
      final rows = rowsOf(
        text(2, .them, monday),
        after: (day: mondayNumber, mine: true),
      ).toList();

      expect(
        rows,
        orderedEquals([isA<TextRow>().having((r) => r.first, 'first', isTrue)]),
      );
    });

    test('starts a new day with a day row and a new run', () {
      final tuesday = monday.add(const Duration(days: 1));
      final rows = rowsOf(
        text(2, .me, tuesday),
        after: (day: mondayNumber, mine: true),
      ).toList();

      expect(
        rows,
        orderedEquals([
          isA<DayRow>().having((r) => r.day, 'day', dayOf(tuesday)),
          isA<TextRow>().having((r) => r.first, 'first', isTrue),
        ]),
      );
    });

    test('numbers photos from their file name and keeps the caption', () {
      final rows = rowsOf(
        PhotoMessage(
          id: 3,
          author: .them,
          timestamp: monday,
          photo: 'photo_07.jpg',
          text: 'Ce matin',
        ),
        after: (day: mondayNumber, mine: false),
      ).toList();

      expect(
        rows,
        orderedEquals([
          isA<PhotoRow>()
              .having((r) => r.photo, 'photo', 7)
              .having((r) => r.caption, 'caption', 'Ce matin'),
        ]),
      );
      expect(photoFileName(7), 'photo_07.jpg');
    });

    test('keeps the length of voice notes', () {
      final rows = rowsOf(
        VoiceMessage(id: 4, author: .me, timestamp: monday, duration: 75),
        after: (day: mondayNumber, mine: true),
      ).toList();

      expect(
        rows,
        orderedEquals([
          isA<VoiceRow>().having((r) => r.seconds, 'seconds', 75),
        ]),
      );
    });
  });

  test('wallClockOf writes a local time as UTC', () {
    final local = DateTime(2026, 12, 3, 23, 59, 30);

    expect(wallClockOf(local), DateTime.utc(2026, 12, 3, 23, 59, 30));
  });
}
