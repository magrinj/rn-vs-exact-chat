import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/chat/labels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dayLabel', () {
    final now = DateTime.utc(2026, 12, 3, 15, 30);
    final today = dayOf(now);

    test('names today and yesterday', () {
      expect(dayLabel(today, now: now), "Aujourd'hui");
      expect(dayLabel(today - 1, now: now), 'Hier');
    });

    test('dates the days of this year without the year', () {
      expect(
        dayLabel(dayOf(DateTime.utc(2026, 8, 15)), now: now),
        'sam. 15 août',
      );
    });

    test('adds the year to older days', () {
      expect(
        dayLabel(dayOf(DateTime.utc(2025, 1, 6)), now: now),
        'lun. 6 janv. 2025',
      );
      expect(
        dayLabel(dayOf(DateTime.utc(2025, 2, 9)), now: now),
        'dim. 9 févr. 2025',
      );
    });
  });

  test('durationLabel shows minutes and seconds', () {
    expect(durationLabel(7), '0:07');
    expect(durationLabel(245), '4:05');
  });
}
