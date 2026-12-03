import 'package:flutter/widgets.dart';
import 'package:flutter_app/src/chat/chat.dart';
import 'package:flutter_app/src/ui/messages/chat_row_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The rows of the conversation from [split] on, oldest first: the only part
/// of the list a new message rebuilds.
class SliverNewRows extends ConsumerWidget {
  const new(this.split, {required this.bottomPadding, super.key});

  final int split;

  /// Space below the last row.
  final double bottomPadding;

  /// Each row's widget, made once: a new message rebuilds the list, but the
  /// rows on screen, given the same widgets, are not rebuilt.
  static final _views = Expando<Widget>('row views');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversation = ref.watch(chatProvider);
    return SliverPadding(
      padding: .only(bottom: bottomPadding),
      sliver: SliverList.builder(
        itemCount: conversation.length - split,
        addAutomaticKeepAlives: false,
        itemBuilder: (context, index) {
          final row = conversation[split + index];
          return _views[row] ??= ChatRowView(row);
        },
      ),
    );
  }
}
