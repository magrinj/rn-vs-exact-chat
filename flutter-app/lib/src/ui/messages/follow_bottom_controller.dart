import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Controls a reversed list whose new rows go below its center, so that its
/// bottom is [ScrollMetrics.minScrollExtent].
class FollowBottomController extends ScrollController {
  new({super.initialScrollOffset}) : super(keepScrollOffset: false);

  /// Whether the list is within [slop] of its bottom, or past it.
  bool isNearBottom(double slop) {
    if (!hasClients) return true;
    final position = this.position;
    return !position.hasContentDimensions ||
        position.pixels - position.minScrollExtent <= slop;
  }

  /// Keeps the list on its newest row while rows are added below it.
  ///
  /// The next frame's layout, which adds the rows, moves the list to its new
  /// bottom: they show on that frame, whether the list was at rest, bouncing
  /// back from past its bottom, or under the finger.
  void followNewRows() {
    for (final position in positions.whereType<_FollowBottomPosition>()) {
      position.follow();
    }
  }

  /// Moves the list to its bottom now.
  void jumpToBottom() {
    for (final position in positions) {
      final bottom = position.minScrollExtent;
      position.jumpTo(bottom);
    }
  }

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _FollowBottomPosition(
    physics: physics,
    context: context,
    initialPixels: initialScrollOffset,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
  );
}

class _FollowBottomPosition extends ScrollPositionWithSingleContext {
  new({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.oldPosition,
    super.debugLabel,
  }) : super(keepScrollOffset: false);

  /// Whether this frame's layout moves the list to its bottom.
  bool _following = false;

  /// How far past its bottom the list was when this frame's layout first
  /// moved it: 0, or less when it was bouncing back.
  double? _past;

  void follow() {
    if (_following) return;
    _following = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _following = false;
      _past = null;
    });
  }

  @override
  bool correctForNewDimensions(
    ScrollMetrics oldPosition,
    ScrollMetrics newPosition,
  ) {
    if (!_following) {
      return super.correctForNewDimensions(oldPosition, newPosition);
    }
    // A list bouncing back from past its bottom stays as far past the new
    // one, and whatever moved it carries on from there. Measured once a
    // frame: until a layout keeps its pixels, the old metrics stay those of
    // the last frame.
    final distance = newPosition.pixels - oldPosition.minScrollExtent;
    final past = _past ??= distance.isNegative ? distance : 0;
    final bottom = newPosition.minScrollExtent + past;
    if (bottom == newPosition.pixels) return true;
    correctPixels(bottom);
    return false;
  }
}
