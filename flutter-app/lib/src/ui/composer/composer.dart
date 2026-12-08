import 'package:flutter/widgets.dart';
import 'package:flutter_app/gen/app_icons.dart';
import 'package:flutter_app/src/chat/chat.dart';
import 'package:flutter_app/src/ui/composer/camera_and_mic.dart';
import 'package:flutter_app/src/ui/composer/keyboard_padding.dart';
import 'package:flutter_app/src/ui/composer/message_field.dart';
import 'package:flutter_app/src/ui/composer/send_button.dart';
import 'package:flutter_app/src/ui/theme/glyph.dart';
import 'package:flutter_app/src/ui/theme/palette.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The bar at the bottom: attach, the text field, then send once there is
/// text to send, the camera and the microphone before.
class Composer extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<Composer> createState() => _ComposerState();
}

class _ComposerState extends ConsumerState<Composer> {
  final _text = TextEditingController();
  late final Widget _sendButton = SendButton(onTap: _send);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    ref.read(chatProvider.notifier).send(text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Palette.bar,
    child: Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        const SizedBox(
          height: 0.33,
          child: ColoredBox(color: Palette.hairline),
        ),
        KeyboardPadding(
          child: Row(
            crossAxisAlignment: .end,
            children: [
              const Padding(
                padding: .only(right: 10),
                child: SizedBox(
                  height: 36,
                  child: Center(
                    child: Glyph(
                      AppIcons.plus,
                      width: 22,
                      height: 22,
                      semanticLabel: 'Joindre',
                    ),
                  ),
                ),
              ),
              Expanded(child: MessageField(controller: _text)),
              // Only this rebuilds as the text changes, and only switches
              // between two cached widgets.
              ValueListenableBuilder(
                valueListenable: _text,
                builder: (context, value, _) => value.text.trim().isEmpty
                    ? const CameraAndMic()
                    : _sendButton,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
