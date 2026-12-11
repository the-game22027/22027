"""Path data helpers shared by the SVG tools (standard library only).

vector_graphics_compiler 1.3.0 draws a quadratic curve wrong. When a filled path goes through its
path-ops step (a translucent fill does), a curve that is a quadratic, or a cubic that is exactly a
degree-elevated quadratic, comes back as a quad and is then turned into a cubic whose two control
points are both the quad's control point: the curve bulges (a Tunnel arch came out 7 px too high).

Until the package fixes that, every file we write has its quadratics rewritten as a cubic
(c1 = p0 + 2/3 (q - p0), c2 = p + 2/3 (q - p)) with the second control point moved by NUDGE, so the
cubic is not exactly a quad and the path-ops step leaves it alone. 0.2 px is invisible.
"""
import re

_NUMBER = re.compile(r"[-+]?(?:\d*\.\d+|\d+\.?)(?:[eE][-+]?\d+)?")
_ARGUMENT_COUNT = {"M": 2, "L": 2, "H": 1, "V": 1, "C": 6, "S": 4, "Q": 4, "T": 2, "A": 7, "Z": 0}
NUDGE = 0.2
_D_ATTRIBUTE = re.compile(r'(\sd=")([^"]*)(")')


def _format(value):
    text = f"{value:.3f}".rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


def cubics_for_quadratics(path_data):
    """The same path with every Q, q, T and t as an absolute C; other commands are kept as written.

    A T (smooth quadratic) takes as control point the previous quadratic's control point reflected
    through the current point, or the current point itself when the previous command was no Q or T.
    """
    if not re.search(r"[QqTt]", path_data):
        return path_data
    tokens = re.findall(r"[MmLlHhVvCcSsQqTtAaZz]|" + _NUMBER.pattern, path_data)
    out = []
    x = y = start_x = start_y = 0.0
    index = 0
    command = None
    last_quadratic_control = None
    while index < len(tokens):
        if tokens[index].isalpha():
            command = tokens[index]
            index += 1
            if command in "Zz":
                out.append("Z")
                x, y = start_x, start_y
                continue
        count = _ARGUMENT_COUNT[command.upper()]
        args = [float(t) for t in tokens[index : index + count]]
        index += count
        relative = command.islower()
        kind = command.upper()
        if kind in "QT":
            if kind == "Q":
                qx, qy, ex, ey = args
                if relative:
                    qx, qy = qx + x, qy + y
            else:
                ex, ey = args
                qx, qy = (2 * x - last_quadratic_control[0], 2 * y - last_quadratic_control[1]) if last_quadratic_control else (x, y)
            if relative:
                ex, ey = ex + x, ey + y
            c1 = (x + 2 / 3 * (qx - x), y + 2 / 3 * (qy - y))
            c2 = (ex + 2 / 3 * (qx - ex) + NUDGE, ey + 2 / 3 * (qy - ey) + NUDGE)
            out.append("C" + " ".join(_format(v) for v in (*c1, *c2, ex, ey)))
            x, y = ex, ey
            last_quadratic_control = (qx, qy)
            continue
        last_quadratic_control = None
        text = command + " ".join(_format(v) for v in args)
        out.append(text)
        if kind == "M":
            x, y = (x + args[0], y + args[1]) if relative else (args[0], args[1])
            start_x, start_y = x, y
            command = "l" if relative else "L"  # more pairs after a moveto are linetos
        elif kind == "H":
            x = x + args[0] if relative else args[0]
        elif kind == "V":
            y = y + args[0] if relative else args[0]
        else:
            ex, ey = args[-2], args[-1]
            x, y = (x + ex, y + ey) if relative else (ex, ey)
    return "".join(out)


def fix_quadratics_in_markup(markup):
    """Applies [cubics_for_quadratics] to every `d="…"` attribute."""
    return _D_ATTRIBUTE.sub(lambda m: m.group(1) + cubics_for_quadratics(m.group(2)) + m.group(3), markup)
