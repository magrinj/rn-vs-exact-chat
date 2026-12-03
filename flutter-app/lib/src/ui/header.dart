import 'package:flutter/widgets.dart';
import 'package:flutter_app/gen/app_icons.dart';
import 'package:flutter_app/gen/photos.dart';
import 'package:flutter_app/src/ui/theme/glyph.dart';
import 'package:flutter_app/src/ui/theme/palette.dart';
import 'package:flutter_app/src/ui/theme/text_styles.dart';

/// The navigation bar: back to the 12 other chats, the contact, the calls.
class Header extends StatelessWidget {
  const new({super.key});

  static const _avatarSize = 36.0;

  /// Léa's profile picture.
  static const _avatarPhoto = 7;

  @override
  Widget build(BuildContext context) {
    final avatarPixels = (_avatarSize * MediaQuery.devicePixelRatioOf(context))
        .round();
    return ColoredBox(
      color: Palette.bar,
      child: Column(
        crossAxisAlignment: .stretch,
        children: [
          // The status bar. Not paddingOf: its bottom moves with the
          // keyboard, which would rebuild the header on every frame.
          SizedBox(height: MediaQuery.viewPaddingOf(context).top),
          SizedBox(
            height: 52,
            child: Padding(
              padding: const .only(left: 8, right: 16),
              child: Row(
                children: [
                  const Glyph(
                    AppIcons.back,
                    width: 13,
                    height: 22,
                    semanticLabel: 'Retour',
                  ),
                  const Padding(
                    padding: .only(left: 5, right: 8),
                    child: Text('12', style: TextStyle(color: Palette.blue)),
                  ),
                  SizedBox.square(
                    dimension: _avatarSize,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: .circle,
                        image: DecorationImage(
                          image: ResizeImage(
                            ExactAssetImage(photo(_avatarPhoto).asset),
                            width: avatarPixels,
                          ),
                          fit: .cover,
                        ),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Padding(
                      padding: .only(left: 9),
                      child: Column(
                        mainAxisSize: .min,
                        crossAxisAlignment: .start,
                        children: [
                          Text(
                            'Léa Martin',
                            style: TextStyles.name,
                            maxLines: 1,
                            overflow: .ellipsis,
                          ),
                          Text(
                            'en ligne',
                            style: TextStyles.status,
                            maxLines: 1,
                            overflow: .ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Glyph(
                    AppIcons.video,
                    width: 28,
                    height: 20,
                    semanticLabel: 'Appel vidéo',
                  ),
                  const SizedBox(width: 24),
                  const Glyph(
                    AppIcons.phone,
                    width: 22,
                    height: 22,
                    semanticLabel: 'Appel',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 0.33,
            child: ColoredBox(color: Palette.hairline),
          ),
        ],
      ),
    );
  }
}
