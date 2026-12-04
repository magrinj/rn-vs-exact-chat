import 'package:flutter_app/src/chat/chat_row.dart';

/// The label of a day row, seen at wall-clock time [now]: "Aujourd'hui",
/// "Hier", "lun. 6 janv." this year, "lun. 6 janv. 2025" before.
String dayLabel(int day, {required DateTime now}) {
  final today = dayOf(now);
  if (day == today) return "Aujourd'hui";
  if (day == today - 1) return 'Hier';
  final date = DateTime.fromMillisecondsSinceEpoch(
    day * Duration.millisecondsPerDay,
    isUtc: true,
  );
  final label = '${_weekday(date.weekday)} ${date.day} ${_month(date.month)}';
  return date.year == now.year ? label : '$label ${date.year}';
}

/// The length of a voice note: "0:17", "4:05".
String durationLabel(int seconds) =>
    '${seconds ~/ 60}:${twoDigits(seconds % 60)}';

String _weekday(int weekday) => switch (weekday) {
  DateTime.monday => 'lun.',
  DateTime.tuesday => 'mar.',
  DateTime.wednesday => 'mer.',
  DateTime.thursday => 'jeu.',
  DateTime.friday => 'ven.',
  DateTime.saturday => 'sam.',
  _ => 'dim.',
};

String _month(int month) => switch (month) {
  DateTime.january => 'janv.',
  DateTime.february => 'févr.',
  DateTime.march => 'mars',
  DateTime.april => 'avr.',
  DateTime.may => 'mai',
  DateTime.june => 'juin',
  DateTime.july => 'juil.',
  DateTime.august => 'août',
  DateTime.september => 'sept.',
  DateTime.october => 'oct.',
  DateTime.november => 'nov.',
  _ => 'déc.',
};
