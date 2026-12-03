import 'package:flutter/widgets.dart';
import 'package:flutter_app/src/ui/theme/palette.dart';

/// The text styles. UIKit tracks San Francisco by size on its own; Flutter
/// takes the tracking as a letter spacing, from Apple's table.
abstract final class TextStyles {
  static const _family = 'CupertinoSystemText';

  /// Messages, the composer and the header's counter. The other styles
  /// apply on top of it: it is the screen's default text style.
  static const body = TextStyle(
    inherit: false,
    fontFamily: _family,
    fontSize: 17,
    letterSpacing: -0.41,
    color: Palette.black,
    textBaseline: .alphabetic,
  );

  /// Every line of a message is as tall as the system font's, emoji
  /// included, as UIKit lays them out.
  static const bodyLines = StrutStyle(
    fontFamily: _family,
    fontSize: 17,
    forceStrutHeight: true,
  );

  /// Times and voice note lengths.
  static const meta = TextStyle(
    fontFamily: _family,
    fontSize: 11,
    letterSpacing: 0.06,
    color: Palette.meta,
  );

  /// A time over a photo.
  static const metaOnPhoto = TextStyle(
    fontFamily: _family,
    fontSize: 11,
    letterSpacing: 0.06,
    color: Palette.white,
  );

  static const day = TextStyle(
    fontFamily: _family,
    fontSize: 12.5,
    letterSpacing: -0.04,
    fontWeight: .w500,
    color: Color(0xFF54656F),
  );

  static const name = TextStyle(
    fontFamily: _family,
    fontSize: 16.5,
    letterSpacing: -0.38,
    fontWeight: .w600,
  );

  static const status = TextStyle(
    fontFamily: _family,
    fontSize: 12.5,
    letterSpacing: -0.04,
    color: Color(0xFF8A8A8E),
  );
}
