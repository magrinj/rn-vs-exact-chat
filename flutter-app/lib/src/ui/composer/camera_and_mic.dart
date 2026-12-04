import 'package:flutter/widgets.dart';
import 'package:flutter_app/gen/app_icons.dart';
import 'package:flutter_app/src/ui/theme/glyph.dart';

/// The camera and the microphone, while there is nothing to send.
class CameraAndMic extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: .only(left: 14),
    child: SizedBox(
      height: 36,
      child: Row(
        mainAxisSize: .min,
        spacing: 18,
        children: [
          Glyph(
            AppIcons.camera,
            width: 25,
            height: 21,
            semanticLabel: 'Appareil photo',
          ),
          Glyph(
            AppIcons.mic,
            width: 17,
            height: 24,
            semanticLabel: 'Message vocal',
          ),
        ],
      ),
    ),
  );
}
