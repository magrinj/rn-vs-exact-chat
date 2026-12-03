import 'package:flutter_app/gen/app_icons.dart';
import 'package:flutter_app/src/ui/theme/glyph.dart';
import 'package:flutter_app/src/ui/theme/palette.dart';
import 'package:flutter_app/src/ui/theme/text_styles.dart';
import 'package:material_ui/material_ui.dart';

/// The rounded text field, with the sticker button inside. It grows with its
/// text up to 120pt, then scrolls.
class MessageField extends StatelessWidget {
  const new({required this.controller, super.key});

  final TextEditingController controller;

  static const _pill = BoxDecoration(
    color: Palette.white,
    border: .fromBorderSide(BorderSide(color: Color(0xFFD1D1D6), width: 0.5)),
    borderRadius: .all(.circular(18)),
  );

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: _pill,
    child: Padding(
      // The border's width: the pill is 36pt tall around a 35pt field.
      padding: const .all(0.5),
      child: Row(
        crossAxisAlignment: .end,
        children: [
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 35, maxHeight: 120),
              child: Semantics(
                // The app speaks French only, like the Nitro UI one.
                // ignore: prefer-localized-semantic-labels
                label: 'Message',
                // A message: nothing to autofill.
                // ignore: provide-autofill-hints
                child: TextField(
                  key: const ValueKey('composer'),
                  controller: controller,
                  maxLines: null,
                  keyboardType: .multiline,
                  textCapitalization: .sentences,
                  style: TextStyles.body,
                  decoration: const InputDecoration(
                    isCollapsed: true,
                    border: .none,
                    contentPadding: .fromLTRB(10, 7.5, 4, 7.5),
                  ),
                ),
              ),
            ),
          ),
          const Padding(
            padding: .only(right: 9),
            child: SizedBox(
              height: 35,
              child: Center(
                child: Glyph(
                  AppIcons.sticker,
                  width: 21,
                  height: 21,
                  semanticLabel: 'Autocollants',
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
