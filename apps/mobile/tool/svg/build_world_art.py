#!/usr/bin/env python3
"""Write the game worlds as SVG into apps/mobile/assets/worlds/ (one 390 x 844 file per world).

Run from apps/mobile:  python3 -I tool/svg/build_world_art.py [--check]

Each world is its artboard in design/preview/project (Pitch.dc.html, Minefield.dc.html, ...) redrawn
as scenery: what is always there, in the world's quiet (neutral) look. Geometry is copied from the
artboard. What changes with the game state stays out, because it belongs to the Flutter world
engine (lib/core/design/worlds/): glows, the colour tint, lamps, players, seats, shirts, the ball,
trails and per-mode colours. tool/svg/worlds.md lists those, per world, with their numbers.

Why a generator and not hand-written files: rings, ticks, dot grids and seat circles are computed on
the artboard too, and a script keeps their numbers reviewable. The output is deterministic.
Standard library only; no rgba() colours (colour + opacity attributes), no filters, no masks.
"""
import argparse
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))  # `python3 -I` leaves the script folder out
from svg_paths import fix_quadratics_in_markup  # noqa: E402
from theme_colors import recolor_hex, recolor_svg  # noqa: E402

OUT = Path(__file__).resolve().parent.parent.parent / "assets" / "worlds"

CHALK, AMBER, BLUE, RED, GREEN = "#EEF3EA", "#FFB21A", "#5BB8FF", "#F0443A", "#2FD36B"
CREAM = "#FFF2D1"
CARD = "#0E1B14"


def n(value):
    """A short number: 12.0 -> 12, 0.1 + 0.2 -> 0.3."""
    text = f"{value:.2f}".rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


def opacity(value):
    """An opacity with 3 decimals; vector_graphics_compiler fails on exactly 0, so never write that."""
    return f"{max(value, 0.001):.3f}".rstrip("0").rstrip(".")


def ink(color, alpha, kind="stroke"):
    return f'{kind}="{color}" {kind}-opacity="{opacity(alpha)}"'


def svg(base, body, defs="", fade=None):
    """A world file. [fade] = (height, solid share, opacity): the bottom fade the artboards end with."""
    pieces = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 390 844" fill="none" '
              'stroke-linecap="round" stroke-linejoin="round">']
    if defs or fade:
        pieces.append("<defs>")
        pieces.append(defs)
        if fade:
            height, solid, opacity = fade
            pieces.append(
                f'<linearGradient id="bottomFade" x1="0" y1="1" x2="0" y2="0">'
                f'<stop offset="0" stop-color="{base}" stop-opacity="{n(opacity)}"/>'
                f'<stop offset="{n(solid)}" stop-color="{base}" stop-opacity="{n(opacity)}"/>'
                f'<stop offset="1" stop-color="{base}" stop-opacity="0"/></linearGradient>'
            )
        pieces.append("</defs>")
    pieces.append(body)
    if fade:
        pieces.append(f'<rect x="0" y="{n(844 - fade[0])}" width="390" height="{n(fade[0])}" fill="url(#bottomFade)"/>')
    pieces.append("</svg>")
    return fix_quadratics_in_markup("".join(pieces)) + "\n"


def blob_gradient(name, color, alpha):
    """The soft ellipse the artboards call radial-gradient(closest-side, colour, transparent)."""
    return (f'<radialGradient id="{name}"><stop offset="0" stop-color="{color}" stop-opacity="{n(alpha)}"/>'
            f'<stop offset="1" stop-color="{color}" stop-opacity="0"/></radialGradient>')


def blob(name, left, top, width, height):
    return f'<ellipse cx="{n(left + width / 2)}" cy="{n(top + height / 2)}" rx="{n(width / 2)}" ry="{n(height / 2)}" fill="url(#{name})"/>'


def line(x1, y1, x2, y2, extra=""):
    return f'<line x1="{n(x1)}" y1="{n(y1)}" x2="{n(x2)}" y2="{n(y2)}" {extra}/>'


def circle(cx, cy, r, extra=""):
    return f'<circle cx="{n(cx)}" cy="{n(cy)}" r="{n(r)}" {extra}/>'


def rect(x, y, w, h, extra="", rx=0):
    rounded = f' rx="{n(rx)}"' if rx else ""
    return f'<rect x="{n(x)}" y="{n(y)}" width="{n(w)}" height="{n(h)}"{rounded} {extra}/>'


def pitch_lines(alpha):
    """The pitch of the pitch-line worlds: outline, halfway line and circle, and the two boxes."""
    parts = [rect(18, 96, 354, 700, rx=2), line(18, 446, 372, 446), circle(195, 446, 64),
             rect(100, 96, 190, 96), rect(100, 700, 190, 96)]
    return f'<g {ink(CHALK, alpha)} stroke-width="1.4">' + "".join(parts) + "</g>"


# ---------------------------------------------------------------- the worlds

def pitch():
    a = 0.10
    marks = [
        circle(195, 298, 149.25),
        line(0, 297.75, 390, 297.75),
        f'<path d="M140.75 745 A54.25 54.25 0 0 1 249.25 745"/>',
        rect(75.75, 744.75, 238.5, 118.5),
    ]
    spot = circle(195, 298, 4, f'{ink(CHALK, a, "fill")} stroke="none"')
    return "#07110C", svg("#07110C", f'<g {ink(CHALK, a)} stroke-width="1.5">' + "".join(marks) + "</g>" + spot)


def studio():
    lit = "#FFF4D6"
    dots = []
    for row in range(23):
        y = 524 + 7 + row * 14
        fade = 0.95 * (y - 524) / 320
        if 0.10 * fade < 0.001:
            continue
        dots.append(f'<g {ink(lit, 0.10 * fade, "fill")}>' + "".join(circle(7 + 14 * c, y, 1.5) for c in range(28)) + "</g>")
    body = (
        rect(0, 40, 390, 2, f'{ink(CHALK, 0.08, "fill")} stroke="none"')
        + f'<g {ink(lit, 0.06)} stroke-width="1">' + circle(195, 554, 199.5) + circle(195, 554, 159.5) + "</g>"
        + circle(195, 554, 119.25, f'{ink(lit, 0.06)} stroke-width="1.5"')
        + "".join(dots)
    )
    return "#060F0B", svg("#060F0B", body)


def minefield():
    base = "#07110C"
    defs = blob_gradient("p1", "#15261C", 0.55) + blob_gradient("p2", "#15261C", 0.50) + blob_gradient("p3", "#15261C", 0.45)
    mines = []
    for cx, cy, r, ring in ((88, 288, 11, 22), (304, 364, 11, 24)):
        mines.append(circle(cx, cy, r) + circle(cx, cy, ring, 'stroke-dasharray="3 5"'))
        d = f"M{cx} {cy - 16}v-5 M{cx} {cy + 16}v5 M{cx - 16} {cy}h-5 M{cx + 16} {cy}h5"
        d += f" M{cx - 11} {cy - 11}l-4-4 M{cx + 11} {cy + 11}l4 4 M{cx + 11} {cy - 11}l4-4 M{cx - 11} {cy + 11}l-4 4"
        mines.append(f'<path d="{d}"/>')
    for cx, cy in ((122, 596), (286, 656)):
        mines.append(circle(cx, cy, 10) + circle(cx, cy, 20, 'stroke-dasharray="3 5"'))
        mines.append(f'<path d="M{cx} {cy - 15}v-4 M{cx} {cy + 15}v4 M{cx - 15} {cy}h-4 M{cx + 15} {cy}h4"/>')
    body = (
        blob("p1", 26, 190, 150, 96) + blob("p2", 206, 470, 170, 110) + blob("p3", 72, 610, 190, 100)
        + f'<g {ink(CHALK, 0.06)} stroke-width="1.4">' + rect(18, 108, 354, 680, rx=12) + line(18, 448, 372, 448)
        + circle(195, 448, 76) + rect(95, 108, 200, 92) + rect(95, 696, 200, 92) + "</g>"
        + f'<g {ink(CHALK, 0.07)} stroke-width="1.2">' + circle(195, 410, 118, 'stroke-dasharray="6 8"')
        + circle(195, 410, 176, 'stroke-dasharray="4 10"') + circle(195, 410, 236) + "</g>"
        + f'<g {ink(CHALK, 0.10)} stroke-width="1.6">' + "".join(mines) + "</g>"
    )
    return base, svg(base, body, defs, fade=(280, 0.45, 0.96))


def vault():
    base = "#0A120F"
    steel = "#C8D7CD"
    cx, cy = 195, 300
    ticks = "".join(
        line(cx + 191 * math.cos(math.radians(a)), cy + 191 * math.sin(math.radians(a)),
             cx + 210 * math.cos(math.radians(a)), cy + 210 * math.sin(math.radians(a)))
        for a in [i * 7.5 for i in range(48)]
    )
    bolts = "".join(
        circle(round(cx + 205 * math.cos(2 * math.pi * i / 8 + math.pi / 8)), round(cy + 205 * math.sin(2 * math.pi * i / 8 + math.pi / 8)),
               6.25, f'fill="{base}" fill-opacity="0.9" {ink(steel, 0.14)} stroke-width="1.5"')
        for i in range(8)
    )
    defs = ('<radialGradient id="dialFace" gradientUnits="userSpaceOnUse" cx="195" cy="300" r="227">'
            '<stop offset="0" stop-color="#141E1A" stop-opacity="0.9"/><stop offset="1" stop-color="#0C1411" stop-opacity="0.9"/></radialGradient>')
    body = (
        circle(cx, cy, 229, f'fill="url(#dialFace)" {ink(steel, 0.14)} stroke-width="2"')
        + f'<g {ink(steel, 0.12)} stroke-width="3" stroke-linecap="butt">' + ticks + "</g>"
        + circle(cx, cy, 189.5, f'{ink(steel, 0.14)} stroke-width="1"') + bolts
        + f'<g {ink(steel, 0.14)} stroke-width="1.5">' + rect(-13.25, 190.75, 32.5, 68.5, rx=8) + rect(-13.25, 340.75, 32.5, 68.5, rx=8) + "</g>"
    )
    return base, svg(base, body, defs, fade=(360, 0.55, 1))


def spotlight():
    base = "#07110C"
    defs = ('<linearGradient id="pole" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#EEF3EA" stop-opacity="0.10"/>'
            '<stop offset="1" stop-color="#EEF3EA" stop-opacity="0.02"/></linearGradient>')
    body = (
        circle(195, 470, 119.25, f'fill="#0B1A12" {ink(CREAM, 0.20)} stroke-width="1.5"')
        + circle(195, 470, 59.5, f'{ink(CHALK, 0.08)} stroke-width="1" stroke-dasharray="4 4"')
        + rect(190, 0, 10, 96, 'fill="url(#pole)" stroke="none"')
        + f'<path d="M165 110.33 A18.33 18.33 0 0 1 183.33 92 H206.67 A18.33 18.33 0 0 1 225 110.33 A3.67 3.67 0 0 1 221.33 114 '
          f'H168.67 A3.67 3.67 0 0 1 165 110.33 Z" fill="#15261C" {ink(CHALK, 0.12)} stroke-width="1"/>'
    )
    return base, svg(base, body, defs, fade=(280, 0.5, 0.97))


def auction_hall():
    base = "#07110C"
    edge, fill = 0.10, "#0E1B14"
    step = 24 + 174 / 8
    bars = "".join(rect(12 + 174 / 16 + i * step, 118.5, 24, 3, f'{ink(CHALK, 0.18, "fill")} stroke="none"', rx=1.5) for i in range(8))
    cols = "".join(line(x, 130, x, 760) for x in (65, 130, 195, 260, 325))
    rows = "".join(line(24, y, 366, y, 'stroke-dasharray="4 8"') for y in (220, 340, 460, 580))
    body = (
        rect(0, 108.5, 390, 21, f'{ink(fill, 0.45, "fill")} {ink(CHALK, edge)} stroke-width="1"') + bars
        + f'<g {ink(CHALK, 0.05)} stroke-width="1">' + cols + rows + "</g>"
        + f'<g {ink(CHALK, 0.10)} stroke-width="1.6"><path d="M55 770 A 140 90 0 0 1 335 770"/>'
          f'<path d="M95 770 A 100 62 0 0 1 295 770" stroke-dasharray="5 7"/>' + rect(165, 654, 60, 22, rx=6)
        + line(195, 676, 195, 736) + line(145, 736, 245, 736) + "</g>"
        + rect(0, 742.5, 390, 17, f'{ink(fill, 0.45, "fill")} {ink(CHALK, edge)} stroke-width="1"')
    )
    return base, svg(base, body, fade=(240, 0.45, 0.96))


def dressing_room():
    base = "#07110C"
    shirt = "M-9 -24 Q0 -17 9 -24 L22 -16 L18 -4 L12 -7 L12 24 L-12 24 L-12 -7 L-18 -4 L-22 -16 Z"
    spots = [(32.5 + 65 * i, 196) for i in range(6)] + [(39 + 78 * i, 466) for i in range(5)]
    pegs = "".join(circle(x, y + 4, 4, f'{ink(CHALK, 0.16, "fill")} stroke="none"') for x, y in spots)
    shirts = "".join(
        f'<path transform="translate({n(x)} {n(y + 40)})" d="{shirt}" {ink(CHALK, 0.04, "fill")} {ink(CHALK, 0.16)} stroke-width="1.5"/>'
        for x, y in spots)
    lines = (
        line(0, 150, 390, 150) + "".join(line(x, 150, x, 330) for x in (65, 130, 195, 260, 325)) + rect(8, 330, 374, 14, rx=4)
        + line(0, 420, 390, 420) + "".join(line(x, 420, x, 600) for x in (78, 156, 234, 312)) + rect(8, 600, 374, 14, rx=4)
        + '<path d="M60 760 H 330 M80 760 V 790 M310 760 V 790"/>'
    )
    return base, svg(base, f'<g {ink(CHALK, 0.06)} stroke-width="1.4">' + lines + "</g>" + pegs + shirts, fade=(300, 0.5, 0.97))


def forged_desk():
    base = "#07110C"
    sheet = lambda alpha: rect(44, 196, 302, 470, f'fill="{CARD}" fill-opacity="{alpha}" {ink(CHALK, 0.08)} stroke-width="1.2"', rx=16)
    ruled = "".join(line(70, y, x2, y) for y, x2 in ((270, 320), (310, 290), (350, 306), (390, 270)))
    body = (
        f'<g {ink(CHALK, 0.05)} stroke-width="1.4">' + rect(18, 96, 354, 700, rx=2) + line(18, 446, 372, 446) + circle(195, 446, 64) + "</g>"
        + f'<g transform="rotate(-5 195 430)">{sheet(0.45)}</g>'
        + f'<g transform="rotate(3.5 195 430)">{sheet(0.55)}<g {ink(CHALK, 0.05)} stroke-width="1">{ruled}</g></g>'
        + f'<g {ink(AMBER, 0.10)} stroke-width="2.2">' + line(372, 604, 292, 700) + f'<path d="M292 700 L 283 716 L 299 706 Z" {ink(AMBER, 0.10, "fill")}/></g>'
        + circle(280, 724, 3, f'{ink(AMBER, 0.08, "fill")} stroke="none"') + circle(266, 732, 2, f'{ink(AMBER, 0.08, "fill")} stroke="none"')
        + f'<g {ink(BLUE, 0.08)} stroke-width="2.4">' + circle(96, 636, 54) + line(58, 676, 26, 712, 'stroke-width="7"') + "</g>"
    )
    return base, svg(base, body, fade=(300, 0.5, 0.97))


def hex_field():
    base = "#07110C"
    mesh = [
        "95,150 135,173 135,219 95,242 55,219 55,173", "175,150 215,173 215,219 175,242 135,219 135,173",
        "255,150 295,173 295,219 255,242 215,219 215,173", "335,150 375,173 375,219 335,242 295,219 295,173",
        "55,219 95,242 95,288 55,311 15,288 15,242", "135,219 175,242 175,288 135,311 95,288 95,242",
        "215,219 255,242 255,288 215,311 175,288 175,242", "295,219 335,242 335,288 295,311 255,288 255,242",
        "95,288 135,311 135,357 95,380 55,357 55,311", "175,288 215,311 215,357 175,380 135,357 135,311",
        "255,288 295,311 295,357 255,380 215,357 215,311", "335,288 375,311 375,357 335,380 295,357 295,311",
        "55,357 95,380 95,426 55,449 15,426 15,380", "135,357 175,380 175,426 135,449 95,426 95,380",
        "215,357 255,380 255,426 215,449 175,426 175,380", "295,357 335,380 335,426 295,449 255,426 255,380",
    ]
    body = (
        f'<g {ink(CHALK, 0.055)} stroke-width="1.2">' + rect(16, 92, 358, 700, rx=4) + line(195, 92, 195, 792) + circle(195, 442, 56)
        + rect(16, 292, 52, 300) + rect(322, 292, 52, 300) + "</g>"
        + f'<g {ink(CHALK, 0.07)} stroke-width="1">' + "".join(f'<polygon points="{p}"/>' for p in mesh) + "</g>"
    )
    return base, svg(base, body, fade=(290, 0.46, 0.98))


def high_press():
    base = "#07110C"
    rings = "".join(circle(195, 446, 330 - i * 52, f'{ink(CHALK, 0.04)} stroke-width="1" stroke-dasharray="4 4"') for i in range(1, 6))
    body = (
        f'<g {ink(CHALK, 0.07)} stroke-width="1.4">' + rect(18, 96, 354, 700, rx=2) + line(18, 446, 372, 446) + circle(195, 446, 64)
        + rect(100, 96, 190, 96) + rect(150, 96, 90, 36) + '<path d="M160 192 A 44 44 0 0 0 230 192"/>'
        + rect(100, 700, 190, 96) + rect(150, 760, 90, 36) + "</g>" + rings
        + circle(195, 446, 10.5, f'fill="#F3F6EF" {ink(CHALK, 0.9)} stroke-width="3"')
    )
    return base, svg(base, body, fade=(300, 0.5, 0.97))


def rally_pitch():
    base = "#07110C"
    player = lambda x, color: (circle(x + 12, 520, 19, f'{ink(color, 0.03, "fill")} stroke="none"')
                               + circle(x + 12, 520, 10.5, f'fill="{CARD}" {ink(color, 0.35)} stroke-width="3"'))
    body = (
        pitch_lines(0.07)
        + f'<path d="M300 520 C 250 470, 140 470, 90 520" {ink(CHALK, 0.10)} stroke-width="2.4" stroke-dasharray="8 8"/>'
        + player(288, AMBER) + player(78, BLUE)
    )
    return base, svg(base, body, fade=(300, 0.5, 0.97))


def sync_radar():
    base = "#07110C"
    body = (
        f'<g {ink(CHALK, 0.06)} stroke-width="1.2">' + circle(195, 400, 60) + circle(195, 400, 120) + circle(195, 400, 180)
        + line(195, 190, 195, 610) + line(-15, 400, 405, 400) + "</g>"
    )
    return base, svg(base, body, fade=(300, 0.5, 0.97))


def tactics_board():
    base = "#0A1712"
    defs = blob_gradient("b1", CHALK, 0.035) + blob_gradient("b2", CHALK, 0.03)
    chalk = ('<path d="M44 142 l22 22 M66 142 l-22 22"/>' + circle(334, 118, 13) + '<path d="M312 612 l20 20 M332 612 l-20 20"/>'
             + circle(66, 706, 12) + '<path d="M78 176 Q 160 96 296 124" stroke-dasharray="7 8"/><path d="M296 124 l-12 -8 M296 124 l-13 5"/>'
             + '<path d="M316 648 Q 220 730 96 700" stroke-dasharray="7 8"/><path d="M96 700 l12 -6 M96 700 l11 8"/>'
             + '<path d="M95 844 V 748 H 295 V 844"/><path d="M150 748 A 45 45 0 0 1 240 748"/><path d="M20 40 H 370" stroke-dasharray="2 10"/>')
    body = (
        blob("b1", -60, 80, 320, 260) + blob("b2", 110, 520, 360, 280)
        + rect(10.5, 10.5, 369, 823, f'{ink(CHALK, 0.06)} stroke-width="1"', rx=20)
        + f'<g {ink(CHALK, 0.07)} stroke-width="2.2">{chalk}</g>'
        + circle(66, 176, 7, f'{ink(AMBER, 0.35, "fill")} stroke="none"') + circle(316, 648, 7, f'{ink(BLUE, 0.35, "fill")} stroke="none"')
        + circle(180, 790, 7, f'{ink(AMBER, 0.35, "fill")} stroke="none"') + circle(250, 806, 7, f'{ink(BLUE, 0.35, "fill")} stroke="none"')
    )
    return base, svg(base, body, defs)


def thread_line():
    base = "#07110C"
    amber = ink(AMBER, 0.85)
    unlit = f'{ink(CHALK, 0.08)} stroke-width="1.5"'
    segments = [
        "M120 720 C 120 650, 270 660, 270 590", "M270 590 C 270 520, 120 530, 120 460",
        "M120 460 C 120 390, 270 400, 270 330", "M270 330 C 270 260, 195 270, 195 200",
    ]
    doors = "".join(
        f'<path d="M{x - 27.5} {y + 35.5} V {y - 8} a27.5 27.5 0 0 1 55 0 V {y + 30} a5.5 5.5 0 0 1 -5.5 5.5 Z" fill="#0B1A12" {ink(CHALK, 0.10)} stroke-width="1"/>'
        for x, y in ((120, 720), (270, 590), (120, 460), (270, 330), (195, 200)))
    body = (
        f'<path d="M120 844 L120 720" {amber} stroke-width="3"/>'
        + "".join(f'<path d="{d}" {unlit}/>' for d in segments) + f'<path d="M195 200 L195 110" {unlit} stroke-dasharray="2 8"/>'
        + doors
    )
    return base, svg(base, body, fade=(300, 0.5, 0.97))


WORLDS = {
    "pitch": pitch, "studio": studio, "auction-hall": auction_hall, "dressing-room": dressing_room,
    "forged-desk": forged_desk, "hex-field": hex_field, "high-press": high_press, "minefield": minefield,
    "rally-pitch": rally_pitch, "spotlight": spotlight, "sync-radar": sync_radar, "tactics-board": tactics_board,
    "thread-line": thread_line, "vault": vault,
}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="fail when the files on disk differ")
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    differing = []
    for name, build in WORLDS.items():
        _, text = build()
        text = recolor_svg(text)
        path = OUT / f"{name}.svg"
        if not path.exists() or path.read_text(encoding="utf8") != text:
            differing.append(name)
            if not args.check:
                path.write_text(text, encoding="utf8")
        print(f"{name:14} {len(text):6} bytes  base {recolor_hex(build()[0])}")
    if args.check and differing:
        sys.exit(f"worlds on disk differ from the generator: {differing}")


if __name__ == "__main__":
    main()
