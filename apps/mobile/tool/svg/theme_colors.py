"""The midnight theme (ADR-0035): the canvas draws the old night-match colours, the app shows these.

The world generators pass their finished SVG through `recolor_svg`, so the artboards stay the geometry
source and the theme lives in one place. `NightMatchColors` in lib/core/design holds the same values.

- Fixed colours first: the UI tokens and the accent, rival, right and wrong colours.
- Then by kind: a dark grey-green becomes navy, a saturated grass green becomes a teal pitch, a pale
  green-white becomes a cool white, a warm light becomes a cool floodlight, amber becomes the accent
  green and sky blue becomes the rival orange.
"""

import colorsys
import re

FIXED = {
    # backgrounds and surfaces
    "#050D09": "#060A17", "#07110C": "#080D1C", "#060F0B": "#070C1A", "#0E1B14": "#0F1529",
    "#15261C": "#161E36", "#1D3326": "#1F2944", "#2A4033": "#283350", "#3E5446": "#3D4A6B",
    # text and lines
    "#F3F6EF": "#F2F5FB", "#EEF3EA": "#E2E9FA", "#93A89A": "#8F9AB6",
    # the accent ("me", buttons, points) and the text on it
    "#FFB21A": "#4ADE80", "#FFC54D": "#7AE7A1", "#FFD36B": "#92EBB3", "#E09400": "#38B866",
    "#1A1200": "#052E16",
    # right, wrong, rival, floodlight
    "#2FD36B": "#2EF2A6", "#F0443A": "#FF4D6A", "#5BB8FF": "#FFA24C",
    "#FFF4D6": "#E6EEFF", "#FFF5DB": "#E8F0FF", "#FFEDB2": "#C4DAFF", "#FFF2D1": "#E4ECFF",
    # the pitch
    "#1E4A2E": "#0C4A3F", "#0A1F14": "#062421",
}

NAVY_HUE = 226 / 360
TEAL_HUE = 168 / 360
COOL_HUE = 222 / 360
ACCENT_HUE = 142 / 360
RIVAL_HUE = 28 / 360


def _to_hex(r, g, b):
    return "#" + "".join(f"{round(max(0.0, min(1.0, v)) * 255):02X}" for v in (r, g, b))


def recolor_hex(value):
    """The midnight colour for one `#rrggbb` of the old theme; colours of no family pass unchanged."""
    key = value.upper()
    if key in FIXED:
        return FIXED[key]
    r, g, b = (int(key[i:i + 2], 16) / 255 for i in (1, 3, 5))
    h, lightness, s = colorsys.rgb_to_hls(r, g, b)
    hue = h * 360
    chroma = max(r, g, b) - min(r, g, b)
    if 90 <= hue <= 175:
        if lightness < 0.35:
            if chroma * 255 >= 24:
                return _to_hex(*colorsys.hls_to_rgb(TEAL_HUE, lightness, s))
            saturation = min(0.5, s * 1.3 + 0.15)
            return _to_hex(*colorsys.hls_to_rgb(NAVY_HUE, min(1.0, lightness * 1.3 + 0.004), saturation))
        if lightness > 0.6:
            return _to_hex(*colorsys.hls_to_rgb(COOL_HUE, lightness, min(1.0, s * 2 + 0.2)))
        return _to_hex(*colorsys.hls_to_rgb(COOL_HUE, lightness, min(1.0, s * 1.4)))
    if 25 <= hue <= 60 and s > 0.4 and lightness > 0.75:
        return _to_hex(*colorsys.hls_to_rgb(COOL_HUE, max(lightness, 0.88), 1.0))
    if 30 <= hue <= 45 and s > 0.4 and lightness >= 0.3:
        return _to_hex(*colorsys.hls_to_rgb(ACCENT_HUE, lightness, 0.69))
    if 195 <= hue <= 215 and s > 0.4:
        return _to_hex(*colorsys.hls_to_rgb(RIVAL_HUE, lightness, s))
    return value


def recolor_svg(text):
    """Every `#rrggbb` in an SVG, recoloured."""
    return re.sub(r"#[0-9A-Fa-f]{6}\b", lambda match: recolor_hex(match.group(0)), text)
