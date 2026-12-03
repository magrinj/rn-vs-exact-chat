import 'package:flutter/widgets.dart';

/// WhatsApp's light iOS palette, as the Nitro UI app draws it.
abstract final class Palette {
  static const blue = Color(0xFF007AFF);

  /// Selected text: [blue] at 40%.
  static const selection = Color(0x66007AFF);
  static const outgoing = Color(0xFFD9FDD3);
  static const incoming = Color(0xFFFFFFFF);
  static const meta = Color(0x73000000);
  static const read = Color(0xFF53BDEB);
  static const bar = Color(0xFFF6F6F6);
  static const hairline = Color(0x2E000000);
  static const wallpaper = Color(0xFFEFE7DE);
  static const black = Color(0xFF000000);
  static const white = Color(0xFFFFFFFF);
}
