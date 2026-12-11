#!/usr/bin/env python3
"""Extract every icon drawn on the design canvas into apps/mobile/assets/icons/.

Run from apps/mobile:  python3 -I tool/svg/extract_canvas_icons.py [--check] [--strict]

Reads design/preview/project/*.dc.html, takes each inline <svg> that is an icon (not a world
drawing and not a board piece), normalises it, removes duplicates and writes one file per icon.
Names come from tool/svg/icon_names.json (normalised-markup hash -> English kebab-case name).
An icon with no name gets `unnamed-<hash>` and a warning (--strict turns the warning into a failure).
Standard library only. The output is deterministic: the same canvas gives the same files.

Directional icons (a chevron, an arrow) are kept as the canvas draws them, for right-to-left;
AppIcon mirrors them in left-to-right.
"""
import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))  # `python3 -I` leaves the script folder out
from svg_paths import fix_quadratics_in_markup  # noqa: E402

HERE = Path(__file__).resolve().parent
MOBILE = HERE.parent.parent
CANVAS = MOBILE.parent.parent / "design" / "preview" / "project"
ICONS_OUT = MOBILE / "assets" / "icons"
NAMES_FILE = HERE / "icon_names.json"
# Icons copied by hand (tool/svg/README.md) are never overwritten or removed by this script.
LUCIDE_MARKER = "<!-- lucide "
# Hand-drawn icons that are not on the canvas (`<!-- drawn by us … -->`).
DRAWN_MARKER = "<!-- drawn "


def _kept_by_hand(markup: str) -> bool:
    return LUCIDE_MARKER in markup or DRAWN_MARKER in markup

SVG_BLOCK = re.compile(r"<svg\b[^>]*>.*?</svg>", re.S)
PLACEHOLDER = re.compile(r"\{\{[^}]*\}\}")
ROOT_KEEP = ("viewBox", "fill", "stroke", "stroke-width", "stroke-linecap", "stroke-linejoin")
COLOR_VALUE = re.compile(r"^(#[0-9A-Fa-f]{3,8}|rgba?\([^)]*\))$")

# PlayHome draws each game card's icon as path data inside its script: game('<Arabic name>', ..., '<path>').
GAME_ICON_NAMES = {
    "البازر": "game-buzzer",
    "مين اللاعب؟": "game-who-is-player",
    "إكس أو": "game-grid",
    "الخزنة": "game-vault",
    "لغم": "game-mines",
    "المزاد": "game-auction",
    "الهجمة": "game-hex",
    "التشكيلة": "game-lineup",
    "وان تو": "game-one-two",
    "الكوبري": "game-bridge",
    "الخيط": "game-thread",
    "الضغط العالي": "game-high-press",
    "المندس": "game-imposter",
}
# The side menu does the same in its script: item('<Arabic label>', '<link>', '<path>', ...).
MENU_ICON_NAMES = {
    "حسابي": "menu-account",
    "الدوريات": "menu-leagues",
    "الإعدادات": "menu-settings",
    "الأجهزة": "menu-devices",
    "اللغة": "menu-language",
}
MENU_CALL = re.compile(r"item\('([^']+)',\s*'[^']*',\s*'([^']+)'")
GAME_CALL = re.compile(r"game\('([^']+)',\s*'[^']*',\s*'[^']*',\s*'[^']*',\s*'[^']*',\s*'([^']+)'\)")
GAME_ICON_ROOT = (
    '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" '
    'stroke-linecap="round" stroke-linejoin="round"><path d="{d}"/></svg>'
)

# Icons drawn once with a state colour placeholder: the filled variant is the same shape with a fill.
FILLED_VARIANTS = {"heart": "heart-filled"}


def read_attr(tag, name):
    found = re.search(r'(?<![\w-])' + re.escape(name) + r'="([^"]*)"', tag)
    return found.group(1) if found else None


def is_icon(tag):
    width, height = read_attr(tag, "width"), read_attr(tag, "height")
    if not (width and height and width.isdigit() and height.isdigit()):
        return False
    style = read_attr(tag, "style") or ""
    if "inset: 0" in style:  # a full-bleed or board-cell drawing, not an icon
        return False
    return max(int(width), int(height)) <= 64 and "filter" not in style


def normalise_color(value):
    if value is None or value == "none" or value == "currentColor":
        return value
    if PLACEHOLDER.search(value) or COLOR_VALUE.match(value):
        return "currentColor"
    return value


def normalise_children(inner):
    inner = re.sub(r"\s+", " ", inner).strip()
    inner = re.sub(r">\s+<", "><", inner)
    inner = re.sub(r'\s(?:style|aria-[a-z]+|class|id)="[^"]*"', "", inner)
    # `<path d="…"></path>` -> `<path d="…"/>`
    inner = re.sub(r"<(\w+)([^>]*)></\1>", r"<\1\2/>", inner)
    return inner


def child_colors(inner):
    return sorted(set(re.findall(r'(?:fill|stroke)="(#[0-9A-Fa-f]{3,8}|rgba?\([^)]*\))"', inner)))


def normalise_icon(markup):
    tag = re.match(r"<svg\b[^>]*>", markup).group(0)
    inner = markup[len(tag) : -len("</svg>")]
    inner = normalise_children(inner)
    inner = re.sub(r'(stroke|fill)="[^"]*\{\{[^"]*"', lambda m: m.group(1) + '="currentColor"', inner)
    colored_children = child_colors(inner)
    attrs = []
    for name in ROOT_KEEP:
        value = read_attr(tag, name)
        if value is None:
            continue
        if name == "fill" and PLACEHOLDER.search(value):
            value = "none"  # a state colour on the canvas: the outline is the resting look
        elif name in ("fill", "stroke"):
            value = normalise_color(value)
        attrs.append(f'{name}="{value}"')
    if read_attr(tag, "fill") is None and not colored_children and "fill=" not in inner:
        attrs.append('fill="currentColor"')
    return '<svg xmlns="http://www.w3.org/2000/svg" ' + " ".join(attrs) + ">" + inner + "</svg>", bool(colored_children)


def fingerprint(markup):
    return hashlib.sha256(markup.encode("utf8")).hexdigest()[:8]


# Artboards whose svg is a brand logo, not an icon of ours (ADR-0031: no Sign in with Apple).
SKIPPED_BOARDS = {"SignIn": "brand logo"}


def collect_canvas_icons(skipped, aliases, names_by_hash):
    found = {}  # markup -> [keeps its own colours, artboards, forced name or None]
    for path in sorted(CANVAS.glob("*.dc.html")):
        text = path.read_text(encoding="utf8")
        board = path.name.removesuffix(".dc.html")
        for block in SVG_BLOCK.findall(text):
            tag = re.match(r"<svg\b[^>]*>", block).group(0)
            if not is_icon(tag):
                continue
            if re.search(r'<path d="\{\{', block):  # path data filled in from the artboard's script, below
                continue
            if board in SKIPPED_BOARDS:
                skipped.append((board, SKIPPED_BOARDS[board]))
                continue
            markup, colored = normalise_icon(block)
            if colored:  # an illustration with its own colours (the Hex intro), not a tintable icon
                skipped.append((board, "own colours, an illustration: " + fingerprint(markup)))
                continue
            found.setdefault(markup, [colored, set(), None])[1].add(board)
        scripted = {"PlayHome": (GAME_CALL, GAME_ICON_NAMES), "SideMenu": (MENU_CALL, MENU_ICON_NAMES)}
        if board in scripted:
            call, known_names = scripted[board]
            for arabic_name, path_data in call.findall(text):
                english = known_names.get(arabic_name)
                if english is None:
                    sys.exit(f"{board} draws an icon for '{arabic_name}': add it to its names table")
                markup = GAME_ICON_ROOT.format(d=path_data).replace("<svg ", '<svg xmlns="http://www.w3.org/2000/svg" ', 1)
                entry = found.setdefault(markup, [False, set(), english])
                entry[1].add(board)
                if entry[2] != english:
                    aliases.append((english, entry[2] or names_by_hash.get(fingerprint(markup), "?")))
    return found


def add_filled_variants(found, names):
    for markup, (colored, boards, _) in list(found.items()):
        name = names.get(fingerprint(markup))
        if name in FILLED_VARIANTS:
            filled = markup.replace('fill="none"', 'fill="currentColor"', 1)
            found.setdefault(filled, [colored, set(boards), FILLED_VARIANTS[name]])


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="fail when the files on disk differ from the canvas")
    parser.add_argument("--strict", action="store_true", help="fail on an icon with no name in icon_names.json")
    args = parser.parse_args()

    names = json.loads(NAMES_FILE.read_text(encoding="utf8"))
    skipped, aliases = [], []
    found = collect_canvas_icons(skipped, aliases, names)
    add_filled_variants(found, names)

    wanted = {}
    unnamed = []
    rows = []
    for markup in sorted(found, key=lambda m: (min(found[m][1]), m)):
        colored, boards, forced_name = found[markup]
        name = forced_name or names.get(fingerprint(markup))
        if name is None:
            name = "unnamed-" + fingerprint(markup)
            unnamed.append((name, markup))
        if name in wanted:
            sys.exit(f"two different icons are named '{name}': fix tool/svg/icon_names.json")
        wanted[name] = fix_quadratics_in_markup(markup) + "\n"
        rows.append((name, sorted(boards), colored))

    ICONS_OUT.mkdir(parents=True, exist_ok=True)
    existing = {p.stem: p for p in ICONS_OUT.glob("*.svg")}
    stale = [
        n
        for n, p in existing.items()
        if n not in wanted and not _kept_by_hand(p.read_text(encoding="utf8"))
    ]
    changed = [n for n, text in wanted.items() if n not in existing or existing[n].read_text(encoding="utf8") != text]

    print(f"{'icon':28} artboards")
    for name, boards, colored in rows:
        suffix = "  (keeps its own colours)" if colored else ""
        print(f"{name:28} {', '.join(boards)}{suffix}")
    for english, same_as in aliases:
        print(f"note: the {english} card icon is the same drawing as '{same_as}': use that one")
    for board, why in sorted(set(skipped)):
        print(f"skipped in {board}: {why}")
    print(f"\n{len(wanted)} canvas icons, {len(unnamed)} without a name, {len(changed)} files to write, {len(stale)} stale")
    for name, markup in unnamed:
        print(f"WARNING no name for {name}: {markup}", file=sys.stderr)

    if args.check:
        if changed or stale:
            sys.exit(f"icons on disk differ from the canvas: changed={changed} stale={stale}")
        return
    for name in changed:
        (ICONS_OUT / f"{name}.svg").write_text(wanted[name], encoding="utf8")
    for name in stale:
        existing[name].unlink()
    if args.strict and unnamed:
        sys.exit("some icons have no name")


if __name__ == "__main__":
    main()
