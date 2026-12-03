import 'package:flutter/services.dart';
import 'package:flutter_app/src/ui/composer/composer.dart';
import 'package:flutter_app/src/ui/header.dart';
import 'package:flutter_app/src/ui/messages/message_list.dart';
import 'package:flutter_app/src/ui/theme/palette.dart';
import 'package:flutter_app/src/ui/theme/text_styles.dart';
import 'package:flutter_app/src/ui/wallpaper.dart';
import 'package:material_ui/material_ui.dart';

/// The chat with Léa: her header, the conversation, and the composer.
class ChatScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) =>
      // Text keeps its size whatever the reader's text size setting, as in
      // the Nitro UI app, whose bars and rows have fixed heights.
      MediaQuery.withNoTextScaling(
        child: const AnnotatedRegion(
          value: SystemUiOverlayStyle.dark,
          // The text field's selection menu needs a Material; it paints
          // nothing.
          child: Material(
            type: .transparency,
            child: DefaultTextStyle(
              style: TextStyles.body,
              child: ColoredBox(
                color: Palette.wallpaper,
                child: Stack(
                  fit: .expand,
                  children: [
                    Wallpaper(),
                    // The keyboard does not resize the screen: the composer
                    // rises with it and the list above gives it room.
                    Column(
                      children: [
                        Header(),
                        Expanded(child: MessageList()),
                        Composer(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
