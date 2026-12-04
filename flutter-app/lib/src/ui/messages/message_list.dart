import 'dart:ui' show FlutterView;

import 'package:flutter/widgets.dart';
import 'package:flutter_app/src/chat/chat.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/chat/conversation.dart';
import 'package:flutter_app/src/ui/messages/chat_row_view.dart';
import 'package:flutter_app/src/ui/messages/follow_bottom_controller.dart';
import 'package:flutter_app/src/ui/messages/sliver_new_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The conversation, newest row at the bottom.
///
/// A reversed scroll view centered below the row that was newest when it was
/// built: older rows grow up from there, newer ones grow down. New rows never
/// move the rows above them, so the reading position stays put. As in the
/// Nitro UI app, the list follows a new message when the reader is at the
/// bottom, or when it is mine. Only the rows on screen are built, so the
/// first frame shows the newest ones.
class MessageList extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<MessageList> createState() => _MessageListState();
}

class _MessageListState extends ConsumerState<MessageList>
    with WidgetsBindingObserver {
  /// How far above the bottom a reader still follows new messages: 80pt
  /// below the newest row, as in the Nitro UI app, plus the padding under it.
  static const double _followSlop = 80 + _bottomPadding;

  /// Space below the newest row.
  static const _bottomPadding = 8.0;

  /// One controller for every scroll view this list builds. Each starts at
  /// the bottom, below the padding under its (still empty) new rows.
  final _scroll = FollowBottomController(initialScrollOffset: -_bottomPadding);

  /// The scroll view to show; null when the next build makes a new one.
  _ScrollView? _view;

  late FlutterView _window;
  bool _keyboardOpen = false;

  bool get _atBottom => _scroll.isNearBottom(_followSlop);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _window = View.of(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll.dispose();
    super.dispose();
  }

  /// Keeps the newest row in sight when the keyboard opens, as in the Nitro
  /// UI app. The list is anchored at its bottom, so the keyboard does not
  /// move a list that is there.
  @override
  void didChangeMetrics() {
    final open = _window.viewInsets.bottom > 0;
    if (open && !_keyboardOpen && _atBottom) _scroll.jumpToBottom();
    _keyboardOpen = open;
  }

  void _onChange(Conversation? previous, Conversation next) {
    if (previous == null) return;
    if (_atBottom) return _scroll.followNewRows();
    for (var index = previous.length; index < next.length; index++) {
      if (next[index] case MessageRow(mine: true)) {
        // I sent a message while reading the history: show it in a new
        // scroll view, which lays out the rows it shows and nothing between.
        setState(() => _view = null);
        return;
      }
    }
  }

  void _dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) {
    ref.listen(chatProvider, _onChange);
    // Made here rather than in [_onChange]: a message that comes in before
    // this frame then goes above the new view's center, and the view starts
    // at its bottom. Read once: the rows below the center watch the chat.
    // ignore: avoid-ref-read-inside-build
    final view = _view ??= _ScrollView(ref.read(chatProvider));
    // A tap on the conversation closes the keyboard: nothing for a screen
    // reader to announce, nor to feel.
    // ignore: prefer-gestures-semantics-role
    return GestureDetector(
      key: const ValueKey('messages'),
      // ignore: prefer-haptic-feedback-on-interaction
      onTap: _dismissKeyboard,
      excludeFromSemantics: true,
      child: CustomScrollView(
        key: ObjectKey(view),
        controller: _scroll,
        reverse: true,
        center: _ScrollView.center,
        slivers: [
          SliverNewRows(view.split, bottomPadding: _bottomPadding),
          view.history,
        ],
      ),
    );
  }
}

/// One scroll view of the list, centered below row [split].
final class _ScrollView {
  new(Conversation conversation)
    : split = conversation.length,
      history = SliverPadding(
        key: center,
        padding: const .only(top: 6),
        sliver: SliverList.builder(
          itemCount: conversation.length,
          addAutomaticKeepAlives: false,
          itemBuilder: (context, index) =>
              ChatRowView(conversation[conversation.length - 1 - index]),
        ),
      );

  static const ValueKey<String> center = ValueKey('history');

  final int split;

  /// The rows before [split], newest first. Built once: new messages never
  /// rebuild them.
  final Widget history;
}
