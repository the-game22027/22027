#!/usr/bin/env python3
"""Copy one Lucide icon (ISC licence) into apps/mobile/assets/icons/ in our normalised form.

Run from apps/mobile:
  python3 -I tool/svg/add_lucide_icon.py <lucide-static icons folder> <lucide-name> [<our-name>]

Get the folder with `npm pack lucide-static@<version>` (take a release at least two weeks old) and
unpack it into a new folder outside the repo. Then record the icon in assets/LICENSES.md.
extract_canvas_icons.py never touches a file that starts with the `<!-- lucide` marker.
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))  # `python3 -I` leaves the script folder out
from svg_paths import fix_quadratics_in_markup  # noqa: E402

OUT = Path(__file__).resolve().parent.parent.parent / "assets" / "icons"
KEEP = ("viewBox", "fill", "stroke", "stroke-width", "stroke-linecap", "stroke-linejoin")


def read_attr(tag, name):
    found = re.search(r'(?<![\w-])' + re.escape(name) + r'="([^"]*)"', tag)
    return found.group(1) if found else None


def main():
    if len(sys.argv) not in (3, 4):
        sys.exit(__doc__)
    folder, lucide_name = Path(sys.argv[1]), sys.argv[2]
    our_name = sys.argv[3] if len(sys.argv) == 4 else lucide_name
    text = (folder / f"{lucide_name}.svg").read_text(encoding="utf8")
    version = re.search(r"lucide-static (v[\d.]+)", text)
    tag = re.search(r"<svg\b[^>]*>", text, re.S).group(0)
    inner = text[text.index(tag) + len(tag) : text.rindex("</svg>")]
    inner = re.sub(r"\s+", " ", inner).strip()
    inner = re.sub(r">\s+<", "><", inner).replace(" />", "/>")
    attrs = " ".join(f'{n}="{read_attr(tag, n)}"' for n in KEEP if read_attr(tag, n))
    marker = f"<!-- lucide {lucide_name} {version.group(1) if version else ''} ISC -->".replace("  ", " ")
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / f"{our_name}.svg").write_text(
        fix_quadratics_in_markup(f'{marker}<svg xmlns="http://www.w3.org/2000/svg" {attrs}>{inner}</svg>') + "\n", encoding="utf8"
    )
    print(f"wrote assets/icons/{our_name}.svg")


if __name__ == "__main__":
    main()
