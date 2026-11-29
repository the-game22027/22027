#!/usr/bin/env python3
"""Write the tab worlds as SVG into apps/mobile/assets/worlds/ from their artboards.

Run from apps/mobile:  python3 -I tool/svg/build_tab_world_art.py [--canvas DIR] [--check]

Unlike the game worlds (build_world_art.py), the tab worlds are already one static SVG on the canvas
("export as one SVG", design/preview/project/<Name>.dc.html). This script converts that drawing and
changes nothing else, so a change on the canvas is one re-run:
  - the `{{ placeholder }}` values take the entry's numbers (Full presence; the engine fades a world
    with WorldPresence, so the file is always the full look);
  - `rgba(r,g,b,a)` colours become `#rrggbb` + `fill-opacity` / `stroke-opacity`;
  - `<text>` becomes paths, from the Oswald 700 outlines of oswald_digits.py (digits only);
  - the artboard's size, style and presence attributes are dropped.
Each world is one entry in TAB_WORLDS, so changing or removing one touches one line.
No light beams, cones or rays anywhere (TEAM-RULES §3): the script refuses a drawing that has one.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))  # `python3 -I` leaves the script folder out
from oswald_digits import DIGITS, UNITS_PER_EM  # noqa: E402
from svg_paths import fix_quadratics_in_markup  # noqa: E402

OUT = Path(__file__).resolve().parent.parent.parent / "assets" / "worlds"
DEFAULT_CANVAS = Path(__file__).resolve().parent.parent.parent.parent.parent / "design" / "preview" / "project"

# file name: (artboard, the values of its {{ placeholders }})
TAB_WORLDS = {
    "stadium": ("StadiumWorld", {"presence": 1, "haze": 1}),  # matches tab
    "trophy-room": ("TrophyRoomWorld", {"presence": 1}),  # ranking tab
    "tunnel": ("TunnelWorld", {"presence": 1, "exit": 0.7}),  # play tab, idle (searching = 1)
    "dugout": ("DugoutWorld", {"presence": 1}),  # squad tab
    "stands": ("StandsWorld", {"presence": 1}),  # network tab
    "locker": ("LockerWorld", {"presence": 1}),  # side menu
}


def hex_of(r, g, b):
    return f"#{int(r):02X}{int(g):02X}{int(b):02X}"


def number(value):
    return f"{value:.3f}".rstrip("0").rstrip(".")


def replace_rgba(markup):
    def swap(match):
        kind, r, g, b, alpha = match.groups()
        return f'{kind}="{hex_of(r, g, b)}" {kind}-opacity="{number(max(float(alpha), 0.001))}"'

    return re.sub(r'(fill|stroke)="rgba\((\d+),\s*(\d+),\s*(\d+),\s*([\d.]+)\)"', swap, markup)


def text_to_paths(markup):
    """Each <text> inside an Oswald 700 group becomes the outlines of its digits."""
    group = re.compile(
        r'<g font-family="Oswald, sans-serif" font-weight="700" font-size="([\d.]+)" text-anchor="middle">(.*?)</g>', re.S
    )
    label = re.compile(r'<text x="([\d.]+)" y="([\d.]+)" fill="([^"]+)">(\d+)</text>')

    def one_group(match):
        scale = float(match.group(1)) / UNITS_PER_EM
        paths = []
        found = label.findall(match.group(2))
        if len(found) != match.group(2).count("<text"):
            sys.exit("a <text> inside an Oswald group is not <text x y fill>digits</text>")
        for x, y, fill, digits in found:
            width = sum(DIGITS[d][0] for d in digits)
            pen = float(x) - width * scale / 2
            body = "".join(
                f'<path transform="translate({number(sum(DIGITS[e][0] for e in digits[:i]))} 0)" d="{DIGITS[d][1]}"/>'
                for i, d in enumerate(digits)
            )
            paths.append(f'<g transform="translate({number(pen)} {y}) scale({number(scale)} {number(-scale)})" {fill_attrs(fill)}>{body}</g>')
        return "".join(paths)

    converted = group.sub(one_group, markup)
    if "<text" in converted:
        sys.exit("a <text> is left that is not digits in Oswald 700 inside a text-anchor=middle group")
    return converted


def fill_attrs(fill):
    return replace_rgba(f'fill="{fill}"')


def convert(artboard, values, canvas):
    source = (canvas / f"{artboard}.dc.html").read_text(encoding="utf8")
    block = re.search(r"<x-dc>.*?(<svg\b.*?</svg>)", source, re.S).group(1)
    inner = re.sub(r"^<svg\b[^>]*>", "", block)[: -len("</svg>")]
    inner = re.sub(r'\sopacity="\{\{\s*(\w+)\s*\}\}"', lambda m: "" if values[m.group(1)] >= 1 else f' opacity="{number(values[m.group(1)])}"', inner)
    inner = re.sub(r"\{\{\s*(\w+)\s*\}\}", lambda m: str(values[m.group(1)]), inner)
    inner = fix_quadratics_in_markup(replace_rgba(text_to_paths(inner)))
    inner = re.sub(r"\s+", " ", inner).strip()
    inner = re.sub(r">\s+<", "><", inner)
    inner = re.sub(r"<(\w+)([^>]*)></\1>", r"<\1\2/>", inner)
    if re.search(r'(?<![\w-])(fill-|stroke-)?opacity="0"', inner):
        sys.exit(f"{artboard}: an opacity of exactly 0 crashes vector_graphics_compiler; use a smaller number")
    if re.search(r"beam|cone|rotate\(", inner, re.I):
        sys.exit(f"{artboard}: a beam, cone or rotated light rectangle is refused (TEAM-RULES §3)")
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 390 844">{inner}</svg>\n'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--canvas", type=Path, default=DEFAULT_CANVAS, help="folder with the .dc.html artboards")
    parser.add_argument("--check", action="store_true", help="fail when the files on disk differ")
    args = parser.parse_args()
    differing = []
    for name, (artboard, values) in TAB_WORLDS.items():
        text = convert(artboard, values, args.canvas)
        path = OUT / f"{name}.svg"
        if not path.exists() or path.read_text(encoding="utf8") != text:
            differing.append(name)
            if not args.check:
                path.write_text(text, encoding="utf8")
        print(f"{name:12} {len(text):6} bytes  from {artboard}")
    if args.check and differing:
        sys.exit(f"tab worlds on disk differ from the canvas: {differing}")


if __name__ == "__main__":
    main()
