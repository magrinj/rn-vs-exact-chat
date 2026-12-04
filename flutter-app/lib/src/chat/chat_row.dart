import 'package:flutter_app/src/chat/message.dart';

/// A row of the conversation, as the message list shows it.
sealed class const ChatRow();

/// The date separator before the first message of a day.
///
/// [day] counts days since 1970-01-01, in wall-clock time. Its label
/// ("Aujourd'hui", "lun. 6 janv. 2025"...) depends on the current date, so it
/// is made when the row is drawn.
final class const DayRow(final int day) extends ChatRow;

/// A message. [time] is its wall-clock time, "HH:MM". [first] opens a run of
/// messages by one author: its bubble gets a tail and more room above.
sealed class const MessageRow(
  final int id,
  final String time, {
  required final bool mine,
  required final bool first,
}) extends ChatRow;

final class const TextRow(
  super.id,
  super.time,
  final String text, {
  required super.mine,
  required super.first,
}) extends MessageRow;

/// A photo, [photo] being its number (photo_07.jpg is 7), with an optional
/// [caption].
final class const PhotoRow(
  super.id,
  super.time,
  final int photo, {
  required super.mine,
  required super.first,
  final String? caption,
}) extends MessageRow;

/// A voice note of [seconds].
final class const VoiceRow(
  super.id,
  super.time,
  final int seconds, {
  required super.mine,
  required super.first,
}) extends MessageRow;

/// Where a conversation ends: the day and the author of its last message.
typedef Tail = ({int day, bool mine});

/// The day of a wall-clock time, counted from 1970-01-01.
int dayOf(DateTime wallClock) =>
    wallClock.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;

/// The wall-clock time of [local], written as UTC like the data's timestamps.
DateTime wallClockOf(DateTime local) => .utc(
  local.year,
  local.month,
  local.day,
  local.hour,
  local.minute,
  local.second,
);

/// The file name of photo [number] in `data/photos/`.
String photoFileName(int number) =>
    'photo_${number.toString().padLeft(2, '0')}.jpg';

int _photoNumber(String fileName) =>
    int.parse(fileName.substring('photo_'.length, fileName.indexOf('.')));

String twoDigits(int n) => n.toString().padLeft(2, '0');

/// The tail of a conversation whose last message is [message].
Tail tailOf(Message message) =>
    (day: dayOf(message.timestamp), mine: message.mine);

/// The rows [message] adds to a conversation that ends at [after] (null when
/// it is empty): a day row when the day changes, then the message, marked
/// `first` when it opens a run by its author.
Iterable<ChatRow> rowsOf(Message message, {required Tail? after}) sync* {
  final at = message.timestamp;
  final day = dayOf(at);
  final newDay = day != after?.day;
  if (newDay) yield DayRow(day);
  final first = newDay || message.mine != after?.mine;
  final time = '${twoDigits(at.hour)}:${twoDigits(at.minute)}';
  final Message(:id, :mine) = message;
  yield switch (message) {
    TextMessage(:final text) => TextRow(
      id,
      time,
      text,
      mine: mine,
      first: first,
    ),
    PhotoMessage(:final photo, :final text) => PhotoRow(
      id,
      time,
      _photoNumber(photo),
      mine: mine,
      first: first,
      caption: text,
    ),
    VoiceMessage(:final duration) => VoiceRow(
      id,
      time,
      duration,
      mine: mine,
      first: first,
    ),
  };
}
