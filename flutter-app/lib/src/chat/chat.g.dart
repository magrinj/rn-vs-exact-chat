// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The conversation of this session: a message comes in every second, and
/// [send] adds mine.

@ProviderFor(Chat)
final chatProvider = ChatProvider._();

/// The conversation of this session: a message comes in every second, and
/// [send] adds mine.
final class ChatProvider extends $NotifierProvider<Chat, Conversation> {
  /// The conversation of this session: a message comes in every second, and
  /// [send] adds mine.
  ChatProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'chatProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$chatHash();

  @$internal
  @override
  Chat create() => Chat();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Conversation value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Conversation>(value),
    );
  }
}

String _$chatHash() => r'78c8bd759507fe3100c747ff89141f3bb119092e';

/// The conversation of this session: a message comes in every second, and
/// [send] adds mine.

abstract class _$Chat extends $Notifier<Conversation> {
  Conversation build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Conversation, Conversation>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Conversation, Conversation>,
              Conversation,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
