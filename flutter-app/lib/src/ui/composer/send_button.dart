import 'package:flutter/widgets.dart';
import 'package:flutter_app/gen/app_icons.dart';
import 'package:flutter_app/src/ui/theme/glyph.dart';
import 'package:flutter_app/src/ui/theme/palette.dart';

/// The blue round send button.
class SendButton extends StatelessWidget {
  const new({required this.onTap, super.key});

  final VoidCallback onTap;

  static const _circle = BoxDecoration(color: Palette.blue, shape: .circle);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const .only(left: 10),
    child: SizedBox(
      height: 36,
      child: Center(
        // One button labelled "Envoyer", the arrow's label: what the bench's
        // UI test taps.
        child: MergeSemantics(
          child: Semantics(
            button: true,
            child: GestureDetector(
              key: const ValueKey('send'),
              // No haptic on send, as in the Nitro UI app (and WhatsApp).
              // ignore: prefer-haptic-feedback-on-interaction
              onTap: onTap,
              child: const DecoratedBox(
                decoration: _circle,
                child: SizedBox.square(
                  dimension: 34,
                  child: Center(
                    // The arrow sits half a point left and down of center.
                    child: Padding(
                      padding: .only(top: 1, right: 1),
                      child: Glyph(
                        AppIcons.send,
                        width: 17,
                        height: 17,
                        color: Palette.white,
                        semanticLabel: 'Envoyer',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
