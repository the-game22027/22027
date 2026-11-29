#!/usr/bin/env python3
"""Write oswald_digits.py: the outlines of the digits 0-9 of assets/fonts/Oswald-700.ttf.

Run once (needs fontTools, which the build never does):
  python3 tool/svg/extract_oswald_digits.py        # from apps/mobile; not -I, so it finds fontTools

build_tab_world_art.py turns the numbers on the canvas (shirt numbers, podium places) into paths with
these outlines, because an exported SVG must not contain text (TEAM-RULES §5). Oswald is OFL licensed.
"""
from pathlib import Path

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.ttLib import TTFont

HERE = Path(__file__).resolve().parent
FONT = HERE.parent.parent / "assets" / "fonts" / "Oswald-700.ttf"


def main():
    font = TTFont(FONT)
    glyphs = font.getGlyphSet()
    cmap = font.getBestCmap()
    lines = [
        '"""Outlines of the digits of Oswald 700 (OFL), made by extract_oswald_digits.py. Do not edit."""',
        f"UNITS_PER_EM = {font['head'].unitsPerEm}",
        "# digit: (advance width, SVG path data with y pointing up, in font units)",
        "DIGITS = {",
    ]
    for digit in "0123456789":
        glyph = glyphs[cmap[ord(digit)]]
        pen = SVGPathPen(glyphs)
        glyph.draw(pen)
        lines.append(f'    "{digit}": ({glyph.width}, "{pen.getCommands()}"),')
    lines.append("}")
    (HERE / "oswald_digits.py").write_text("\n".join(lines) + "\n", encoding="utf8")


if __name__ == "__main__":
    main()
