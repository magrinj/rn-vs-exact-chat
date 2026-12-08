import 'package:dart_mappable/dart_mappable.dart';

part 'message.mapper.dart';

/// One message of the conversation, in the format of `data/messages.json`.
///
/// [timestamp] is a wall-clock time written as UTC: nobody writes between
/// midnight and 7am, so the data's local times carry a `Z`. Read it with its
/// UTC getters (`hour`, `day`...), never convert it to local time.
@MappableClass(discriminatorKey: 'type')
sealed class const Message({
  required final int id,
  required final Author author,
  required final DateTime timestamp,
}) with MessageMappable {
  static Message fromMap(Map<String, dynamic> map) =>
      MessageMapper.fromMap(map);

  static Message fromJson(String json) => MessageMapper.fromJson(json);

  bool get mine => author == .me;
}

/// Who wrote a message.
@MappableEnum()
enum Author { me, them }

@MappableClass(discriminatorValue: 'text')
final class const TextMessage({
  required super.id,
  required super.author,
  required super.timestamp,
  required final String text,
}) extends Message with TextMessageMappable;

/// A photo, [photo] being a file name of `data/photos/`, with an optional
/// caption.
@MappableClass(discriminatorValue: 'photo')
final class const PhotoMessage({
  required super.id,
  required super.author,
  required super.timestamp,
  required final String photo,
  final String? text,
}) extends Message with PhotoMessageMappable;

/// A voice note of [duration] seconds.
@MappableClass(discriminatorValue: 'voice')
final class const VoiceMessage({
  required super.id,
  required super.author,
  required super.timestamp,
  required final int duration,
}) extends Message with VoiceMessageMappable;
