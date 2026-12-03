import 'package:flutter_app/gen/history.dart';
import 'package:flutter_app/src/chat/chat_row.dart';
import 'package:flutter_app/src/chat/message.dart';

/// The conversation: the bundled history, then the messages of this session.
///
/// A conversation never changes: [add] returns a new one. The rows of this
/// session live in one list that only grows, shared by all of them, each
/// seeing its first [length] rows. So a message costs O(1): it never copies
/// or re-reads the history, nor the rows before it.
final class Conversation {
  new history() : this._([], historyRows.length, historyTail, historyNextId);

  const new _(this._session, this.length, this._tail, this.nextId);

  final List<ChatRow> _session;
  final Tail _tail;

  /// The number of rows.
  final int length;

  /// The id of the next message.
  final int nextId;

  /// The row at [index], from 0 to [length] - 1. Past the history, an index
  /// out of range throws, like a list's; an older conversation's reads the
  /// rows added after it, so stay below its [length].
  ChatRow operator [](int index) => index < historyRows.length
      // ignore: avoid-unsafe-collection-methods, throws like List.[].
      ? historyRows[index]
      // ignore: avoid-unsafe-collection-methods, throws like List.[].
      : _session[index - historyRows.length];

  /// This conversation followed by [message], whose id must be [nextId].
  Conversation add(Message message) {
    assert(message.id == nextId, 'Message ids follow each other.');
    assert(
      historyRows.length + _session.length == length,
      'Only the latest conversation can grow.',
    );
    _session.addAll(rowsOf(message, after: _tail));
    return Conversation._(
      _session,
      historyRows.length + _session.length,
      tailOf(message),
      nextId + 1,
    );
  }
}
