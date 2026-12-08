// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'message.dart';

class AuthorMapper extends EnumMapper<Author> {
  AuthorMapper._();

  static AuthorMapper? _instance;
  static AuthorMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AuthorMapper._());
    }
    return _instance!;
  }

  static Author fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  Author decode(dynamic value) {
    switch (value) {
      case r'me':
        return Author.me;
      case r'them':
        return Author.them;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(Author self) {
    switch (self) {
      case Author.me:
        return r'me';
      case Author.them:
        return r'them';
    }
  }
}

extension AuthorMapperExtension on Author {
  String toValue() {
    AuthorMapper.ensureInitialized();
    return MapperContainer.globals.toValue<Author>(this) as String;
  }
}

class MessageMapper extends ClassMapperBase<Message> {
  MessageMapper._();

  static MessageMapper? _instance;
  static MessageMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = MessageMapper._());
      TextMessageMapper.ensureInitialized();
      PhotoMessageMapper.ensureInitialized();
      VoiceMessageMapper.ensureInitialized();
      AuthorMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'Message';

  static int _$id(Message v) => v.id;
  static const Field<Message, int> _f$id = Field('id', _$id);
  static Author _$author(Message v) => v.author;
  static const Field<Message, Author> _f$author = Field('author', _$author);
  static DateTime _$timestamp(Message v) => v.timestamp;
  static const Field<Message, DateTime> _f$timestamp = Field(
    'timestamp',
    _$timestamp,
  );

  @override
  final MappableFields<Message> fields = const {
    #id: _f$id,
    #author: _f$author,
    #timestamp: _f$timestamp,
  };

  static Message _instantiate(DecodingData data) {
    throw MapperException.missingSubclass(
      'Message',
      'type',
      '${data.value['type']}',
    );
  }

  @override
  final Function instantiate = _instantiate;

  static Message fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<Message>(map);
  }

  static Message fromJson(String json) {
    return ensureInitialized().decodeJson<Message>(json);
  }
}

mixin MessageMappable {
  String toJson();
  Map<String, dynamic> toMap();
  MessageCopyWith<Message, Message, Message> get copyWith;
}

abstract class MessageCopyWith<$R, $In extends Message, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({int? id, Author? author, DateTime? timestamp});
  MessageCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class TextMessageMapper extends SubClassMapperBase<TextMessage> {
  TextMessageMapper._();

  static TextMessageMapper? _instance;
  static TextMessageMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = TextMessageMapper._());
      MessageMapper.ensureInitialized().addSubMapper(_instance!);
      AuthorMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'TextMessage';

  static int _$id(TextMessage v) => v.id;
  static const Field<TextMessage, int> _f$id = Field('id', _$id);
  static Author _$author(TextMessage v) => v.author;
  static const Field<TextMessage, Author> _f$author = Field('author', _$author);
  static DateTime _$timestamp(TextMessage v) => v.timestamp;
  static const Field<TextMessage, DateTime> _f$timestamp = Field(
    'timestamp',
    _$timestamp,
  );
  static String _$text(TextMessage v) => v.text;
  static const Field<TextMessage, String> _f$text = Field('text', _$text);

  @override
  final MappableFields<TextMessage> fields = const {
    #id: _f$id,
    #author: _f$author,
    #timestamp: _f$timestamp,
    #text: _f$text,
  };

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'text';
  @override
  late final ClassMapperBase superMapper = MessageMapper.ensureInitialized();

  static TextMessage _instantiate(DecodingData data) {
    return TextMessage(
      id: data.dec(_f$id),
      author: data.dec(_f$author),
      timestamp: data.dec(_f$timestamp),
      text: data.dec(_f$text),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static TextMessage fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<TextMessage>(map);
  }

  static TextMessage fromJson(String json) {
    return ensureInitialized().decodeJson<TextMessage>(json);
  }
}

mixin TextMessageMappable {
  String toJson() {
    return TextMessageMapper.ensureInitialized().encodeJson<TextMessage>(
      this as TextMessage,
    );
  }

  Map<String, dynamic> toMap() {
    return TextMessageMapper.ensureInitialized().encodeMap<TextMessage>(
      this as TextMessage,
    );
  }

  TextMessageCopyWith<TextMessage, TextMessage, TextMessage> get copyWith =>
      _TextMessageCopyWithImpl<TextMessage, TextMessage>(
        this as TextMessage,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return TextMessageMapper.ensureInitialized().stringifyValue(
      this as TextMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    return TextMessageMapper.ensureInitialized().equalsValue(
      this as TextMessage,
      other,
    );
  }

  @override
  int get hashCode {
    return TextMessageMapper.ensureInitialized().hashValue(this as TextMessage);
  }
}

extension TextMessageValueCopy<$R, $Out>
    on ObjectCopyWith<$R, TextMessage, $Out> {
  TextMessageCopyWith<$R, TextMessage, $Out> get $asTextMessage =>
      $base.as((v, t, t2) => _TextMessageCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class TextMessageCopyWith<$R, $In extends TextMessage, $Out>
    implements MessageCopyWith<$R, $In, $Out> {
  @override
  $R call({int? id, Author? author, DateTime? timestamp, String? text});
  TextMessageCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _TextMessageCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, TextMessage, $Out>
    implements TextMessageCopyWith<$R, TextMessage, $Out> {
  _TextMessageCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<TextMessage> $mapper =
      TextMessageMapper.ensureInitialized();
  @override
  $R call({int? id, Author? author, DateTime? timestamp, String? text}) =>
      $apply(
        FieldCopyWithData({
          if (id != null) #id: id,
          if (author != null) #author: author,
          if (timestamp != null) #timestamp: timestamp,
          if (text != null) #text: text,
        }),
      );
  @override
  TextMessage $make(CopyWithData data) => TextMessage(
    id: data.get(#id, or: $value.id),
    author: data.get(#author, or: $value.author),
    timestamp: data.get(#timestamp, or: $value.timestamp),
    text: data.get(#text, or: $value.text),
  );

  @override
  TextMessageCopyWith<$R2, TextMessage, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _TextMessageCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class PhotoMessageMapper extends SubClassMapperBase<PhotoMessage> {
  PhotoMessageMapper._();

  static PhotoMessageMapper? _instance;
  static PhotoMessageMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = PhotoMessageMapper._());
      MessageMapper.ensureInitialized().addSubMapper(_instance!);
      AuthorMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'PhotoMessage';

  static int _$id(PhotoMessage v) => v.id;
  static const Field<PhotoMessage, int> _f$id = Field('id', _$id);
  static Author _$author(PhotoMessage v) => v.author;
  static const Field<PhotoMessage, Author> _f$author = Field(
    'author',
    _$author,
  );
  static DateTime _$timestamp(PhotoMessage v) => v.timestamp;
  static const Field<PhotoMessage, DateTime> _f$timestamp = Field(
    'timestamp',
    _$timestamp,
  );
  static String _$photo(PhotoMessage v) => v.photo;
  static const Field<PhotoMessage, String> _f$photo = Field('photo', _$photo);
  static String? _$text(PhotoMessage v) => v.text;
  static const Field<PhotoMessage, String> _f$text = Field(
    'text',
    _$text,
    opt: true,
  );

  @override
  final MappableFields<PhotoMessage> fields = const {
    #id: _f$id,
    #author: _f$author,
    #timestamp: _f$timestamp,
    #photo: _f$photo,
    #text: _f$text,
  };

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'photo';
  @override
  late final ClassMapperBase superMapper = MessageMapper.ensureInitialized();

  static PhotoMessage _instantiate(DecodingData data) {
    return PhotoMessage(
      id: data.dec(_f$id),
      author: data.dec(_f$author),
      timestamp: data.dec(_f$timestamp),
      photo: data.dec(_f$photo),
      text: data.dec(_f$text),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static PhotoMessage fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<PhotoMessage>(map);
  }

  static PhotoMessage fromJson(String json) {
    return ensureInitialized().decodeJson<PhotoMessage>(json);
  }
}

mixin PhotoMessageMappable {
  String toJson() {
    return PhotoMessageMapper.ensureInitialized().encodeJson<PhotoMessage>(
      this as PhotoMessage,
    );
  }

  Map<String, dynamic> toMap() {
    return PhotoMessageMapper.ensureInitialized().encodeMap<PhotoMessage>(
      this as PhotoMessage,
    );
  }

  PhotoMessageCopyWith<PhotoMessage, PhotoMessage, PhotoMessage> get copyWith =>
      _PhotoMessageCopyWithImpl<PhotoMessage, PhotoMessage>(
        this as PhotoMessage,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return PhotoMessageMapper.ensureInitialized().stringifyValue(
      this as PhotoMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    return PhotoMessageMapper.ensureInitialized().equalsValue(
      this as PhotoMessage,
      other,
    );
  }

  @override
  int get hashCode {
    return PhotoMessageMapper.ensureInitialized().hashValue(
      this as PhotoMessage,
    );
  }
}

extension PhotoMessageValueCopy<$R, $Out>
    on ObjectCopyWith<$R, PhotoMessage, $Out> {
  PhotoMessageCopyWith<$R, PhotoMessage, $Out> get $asPhotoMessage =>
      $base.as((v, t, t2) => _PhotoMessageCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class PhotoMessageCopyWith<$R, $In extends PhotoMessage, $Out>
    implements MessageCopyWith<$R, $In, $Out> {
  @override
  $R call({
    int? id,
    Author? author,
    DateTime? timestamp,
    String? photo,
    String? text,
  });
  PhotoMessageCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _PhotoMessageCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, PhotoMessage, $Out>
    implements PhotoMessageCopyWith<$R, PhotoMessage, $Out> {
  _PhotoMessageCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<PhotoMessage> $mapper =
      PhotoMessageMapper.ensureInitialized();
  @override
  $R call({
    int? id,
    Author? author,
    DateTime? timestamp,
    String? photo,
    Object? text = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (author != null) #author: author,
      if (timestamp != null) #timestamp: timestamp,
      if (photo != null) #photo: photo,
      if (text != $none) #text: text,
    }),
  );
  @override
  PhotoMessage $make(CopyWithData data) => PhotoMessage(
    id: data.get(#id, or: $value.id),
    author: data.get(#author, or: $value.author),
    timestamp: data.get(#timestamp, or: $value.timestamp),
    photo: data.get(#photo, or: $value.photo),
    text: data.get(#text, or: $value.text),
  );

  @override
  PhotoMessageCopyWith<$R2, PhotoMessage, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _PhotoMessageCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class VoiceMessageMapper extends SubClassMapperBase<VoiceMessage> {
  VoiceMessageMapper._();

  static VoiceMessageMapper? _instance;
  static VoiceMessageMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = VoiceMessageMapper._());
      MessageMapper.ensureInitialized().addSubMapper(_instance!);
      AuthorMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'VoiceMessage';

  static int _$id(VoiceMessage v) => v.id;
  static const Field<VoiceMessage, int> _f$id = Field('id', _$id);
  static Author _$author(VoiceMessage v) => v.author;
  static const Field<VoiceMessage, Author> _f$author = Field(
    'author',
    _$author,
  );
  static DateTime _$timestamp(VoiceMessage v) => v.timestamp;
  static const Field<VoiceMessage, DateTime> _f$timestamp = Field(
    'timestamp',
    _$timestamp,
  );
  static int _$duration(VoiceMessage v) => v.duration;
  static const Field<VoiceMessage, int> _f$duration = Field(
    'duration',
    _$duration,
  );

  @override
  final MappableFields<VoiceMessage> fields = const {
    #id: _f$id,
    #author: _f$author,
    #timestamp: _f$timestamp,
    #duration: _f$duration,
  };

  @override
  final String discriminatorKey = 'type';
  @override
  final dynamic discriminatorValue = 'voice';
  @override
  late final ClassMapperBase superMapper = MessageMapper.ensureInitialized();

  static VoiceMessage _instantiate(DecodingData data) {
    return VoiceMessage(
      id: data.dec(_f$id),
      author: data.dec(_f$author),
      timestamp: data.dec(_f$timestamp),
      duration: data.dec(_f$duration),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static VoiceMessage fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<VoiceMessage>(map);
  }

  static VoiceMessage fromJson(String json) {
    return ensureInitialized().decodeJson<VoiceMessage>(json);
  }
}

mixin VoiceMessageMappable {
  String toJson() {
    return VoiceMessageMapper.ensureInitialized().encodeJson<VoiceMessage>(
      this as VoiceMessage,
    );
  }

  Map<String, dynamic> toMap() {
    return VoiceMessageMapper.ensureInitialized().encodeMap<VoiceMessage>(
      this as VoiceMessage,
    );
  }

  VoiceMessageCopyWith<VoiceMessage, VoiceMessage, VoiceMessage> get copyWith =>
      _VoiceMessageCopyWithImpl<VoiceMessage, VoiceMessage>(
        this as VoiceMessage,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return VoiceMessageMapper.ensureInitialized().stringifyValue(
      this as VoiceMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    return VoiceMessageMapper.ensureInitialized().equalsValue(
      this as VoiceMessage,
      other,
    );
  }

  @override
  int get hashCode {
    return VoiceMessageMapper.ensureInitialized().hashValue(
      this as VoiceMessage,
    );
  }
}

extension VoiceMessageValueCopy<$R, $Out>
    on ObjectCopyWith<$R, VoiceMessage, $Out> {
  VoiceMessageCopyWith<$R, VoiceMessage, $Out> get $asVoiceMessage =>
      $base.as((v, t, t2) => _VoiceMessageCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class VoiceMessageCopyWith<$R, $In extends VoiceMessage, $Out>
    implements MessageCopyWith<$R, $In, $Out> {
  @override
  $R call({int? id, Author? author, DateTime? timestamp, int? duration});
  VoiceMessageCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _VoiceMessageCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, VoiceMessage, $Out>
    implements VoiceMessageCopyWith<$R, VoiceMessage, $Out> {
  _VoiceMessageCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<VoiceMessage> $mapper =
      VoiceMessageMapper.ensureInitialized();
  @override
  $R call({int? id, Author? author, DateTime? timestamp, int? duration}) =>
      $apply(
        FieldCopyWithData({
          if (id != null) #id: id,
          if (author != null) #author: author,
          if (timestamp != null) #timestamp: timestamp,
          if (duration != null) #duration: duration,
        }),
      );
  @override
  VoiceMessage $make(CopyWithData data) => VoiceMessage(
    id: data.get(#id, or: $value.id),
    author: data.get(#author, or: $value.author),
    timestamp: data.get(#timestamp, or: $value.timestamp),
    duration: data.get(#duration, or: $value.duration),
  );

  @override
  VoiceMessageCopyWith<$R2, VoiceMessage, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _VoiceMessageCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

