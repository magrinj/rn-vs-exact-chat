import 'package:flutter/widgets.dart';
import 'package:flutter_app/gen/assets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vector_graphics/vector_graphics_compat.dart';

/// The doodles behind the conversation, drawn once into an image: the list
/// scrolls over it without redrawing its paths.
class Wallpaper extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const SvgPicture(
    AssetBytesLoader(Assets.ASSETS_VEC_WALLPAPER_SVG_VEC),
    fit: .cover,
    excludeFromSemantics: true,
    renderingStrategy: .raster,
  );
}
