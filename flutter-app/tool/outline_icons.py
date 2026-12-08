"""Turns the Nitro UI app's SVG icons into glyph sources for the AppIcons font.

The icon font generator only reads filled paths, and it maps a glyph's viewBox
height onto the em square. So each icon is:
  1. placed in a square viewBox whose side is the longest side of the box the
     Nitro UI app draws it in, scaled the way that app scales it ("contain",
     or "stretch" for the waveforms), and centered;
  2. flattened by picosvg: strokes become filled outlines, shapes become paths,
     transforms are applied.

Drawn with `SizedBox(width: w, height: h, child: Icon(glyph, size: max(w, h)))`,
a glyph then lands exactly where the Nitro UI app draws the SVG.

Run from flutter-app/, with picosvg installed (pip install picosvg):
  python3 tool/outline_icons.py && dart run icon_font_generator:generator
"""

import pathlib
import re

# A dev-only dependency, installed in a virtualenv: pip install picosvg
from picosvg.svg import SVG  # pyright: ignore[reportMissingImports]

SOURCE = pathlib.Path("../nitro-ui/src/assets")
OUT = pathlib.Path("icons")

# name: (source file, width, height, mode), the box the Nitro UI app draws it in.
ICONS = {
    "back": ("icons/back.svg", 13, 22, "contain"),
    "video": ("icons/video.svg", 28, 20, "contain"),
    "phone": ("icons/phone.svg", 22, 22, "contain"),
    "plus": ("icons/plus.svg", 22, 22, "contain"),
    "sticker": ("icons/sticker.svg", 21, 21, "contain"),
    "camera": ("icons/camera.svg", 25, 21, "contain"),
    "mic": ("icons/mic.svg", 17, 24, "contain"),
    "send": ("icons/send.svg", 17, 17, "contain"),
    "play": ("icons/play.svg", 20, 22, "contain"),
    "ticks": ("icons/ticks.svg", 17, 11, "contain"),
    "tail_in": ("icons/tail_in.svg", 8, 13, "contain"),
    "tail_out": ("icons/tail_out.svg", 8, 13, "contain"),
    # A voice bubble is 262 wide, so its waveform is always 194 x 26.
    **{f"wave_{i}": (f"wave/wave_{i}.svg", 194, 26, "stretch") for i in range(6)},
}


def match(pattern: str, text: str) -> re.Match[str]:
    found = re.search(pattern, text)
    if found is None:
        raise ValueError(f"{pattern} not found")
    return found


def view_box(svg: str) -> tuple[float, float, float, float]:
    x, y, w, h = map(float, match(r'viewBox="([^"]+)"', svg).group(1).split())
    return x, y, w, h


def main() -> None:
    OUT.mkdir(exist_ok=True)
    for name, (file, w, h, mode) in ICONS.items():
        svg = (SOURCE / file).read_text()
        vx, vy, vw, vh = view_box(svg)
        if mode == "contain":
            kx = ky = min(w / vw, h / vh)
        else:
            kx, ky = w / vw, h / vh
        side = max(w, h)
        dx = (side - vw * kx) / 2 - vx * kx
        dy = (side - vh * ky) / 2 - vy * ky
        root = match(r"<svg[^>]*>", svg)
        body = svg[root.end() : svg.rindex("</svg>")]
        # The waveform's fill sits on the root element: keep it on the group.
        fill = re.search(r'fill="([^"]+)"', root.group(0))
        fill_attr = f' fill="{fill.group(1)}"' if fill else ""
        placed = (
            f'<svg xmlns="http://www.w3.org/2000/svg" width="{side}" height="{side}" '
            f'viewBox="0 0 {side} {side}"><g{fill_attr} '
            f'transform="translate({dx:.4f} {dy:.4f}) scale({kx:.6f} {ky:.6f})">'
            f"{body}</g></svg>"
        )
        flat = SVG.fromstring(placed).topicosvg(ndigits=3)
        (OUT / f"{name}.svg").write_text(flat.tostring() + "\n")
        print(f"{name}: {w}x{h} in a {side}pt square")


if __name__ == "__main__":
    main()
