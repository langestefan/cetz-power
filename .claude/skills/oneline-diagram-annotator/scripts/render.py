"""Draw a topology over the image, in colours that do not rely on red and green."""

from __future__ import annotations

import numpy as np
from PIL import Image, ImageDraw, ImageFont

COLOURS = dict(
    bus=(230, 159, 0),
    line=(204, 0, 122),
    switch=(0, 134, 139),
    transformer=(120, 70, 200),
    machine=(60, 70, 200),
    box=(150, 90, 30),
    load=(0, 0, 0),
    tap=(240, 200, 0),
)


def render(image, ink, topo, path, fade=0.35):
    """Write the overlay. `fade` lightens the original so the overlay stands out."""
    canvas = Image.blend(image, Image.new("RGB", image.size, "white"), fade)
    d = ImageDraw.Draw(canvas)
    font = ImageFont.load_default(size=max(11, round(min(image.size) / 60)))

    def text(p, body, kind):
        d.text(p, body, fill=COLOURS[kind], font=font, stroke_width=2, stroke_fill="white")

    for bus in topo.buses:
        d.line([bus.a, bus.b], fill=COLOURS["bus"], width=5)
        text((bus.b[0] + 5, bus.b[1] - 6), bus.name, "bus")
    for line in topo.lines:
        d.line(line.points, fill=COLOURS["line"], width=3, joint="curve")
        if line.label:
            (x0, y0), (x1, y1) = max(
                zip(line.points, line.points[1:]), key=lambda s: np.hypot(*np.subtract(*s))
            )
            text(((x0 + x1) / 2 + 5, (y0 + y1) / 2 + 3), line.label, "line")
        for p in (line.points[0], line.points[-1]):
            _dot(d, p, 4, COLOURS["tap"])
    for t in topo.transformers:
        for c in (t.a, t.b):
            _circle(d, c, t.r, COLOURS["transformer"])
        text((max(t.a[0], t.b[0]) + t.r + 4, (t.a[1] + t.b[1]) / 2 - 6), t.name, "transformer")
    for m in topo.machines:
        _circle(d, m.at, m.r, COLOURS["machine"])
        text((m.at[0] - m.r, m.at[1] + m.r + 2), m.name, "machine")
    for b in topo.boxes:
        x0, x1 = sorted((b.a[0], b.b[0]))
        y0, y1 = sorted((b.a[1], b.b[1]))
        d.rectangle([x0, y0, x1, y1], outline=COLOURS["box"], width=3)
        text((x1 + 4, y0), f"{b.name} ({b.kind})", "box")
    for load in topo.loads:
        _load(d, load)
        text((load.tip[0] + 6, load.tip[1] - 8), load.name, "load")
    for s in topo.switches:
        x, y = s.at
        if s.kind == "breaker":
            d.rectangle([x - 7, y - 7, x + 7, y + 7], outline=COLOURS["switch"], width=4)
        else:
            up = 8 if (s.lean or lean(ink, s.at)) == "/" else -8
            d.line([x - 8, y + up, x + 8, y - up], fill=COLOURS["switch"], width=4)
        text((x + 11, y - 16), s.name, "switch")
    canvas.save(path)


def _dot(d, p, r, fill):
    d.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=fill, outline=(60, 40, 0))


def _circle(d, c, r, colour):
    d.ellipse([c[0] - r, c[1] - r, c[0] + r, c[1] + r], outline=colour, width=3)


def _load(d, load):
    (x0, y0), (x1, y1) = load.at, load.tip
    colour = COLOURS["load"]
    dx, dy = {"down": (0, 1), "up": (0, -1), "left": (-1, 0), "right": (1, 0)}[load.direction]
    # The arrow points along (dx, dy); any step aside comes first.
    corner = (x1, y0) if dy else (x0, y1)
    d.line([(x0, y0), corner, (x1, y1)], fill=colour, width=3)
    d.polygon([(x1, y1), (x1 - 9 * dx + 5 * dy, y1 - 9 * dy + 5 * dx),
               (x1 - 9 * dx - 5 * dy, y1 - 9 * dy - 5 * dx)], fill=colour)


def lean(ink, at, reach=11):
    """Whether the switch blade in the image leans like "/" or "\\"."""
    x, y = (int(round(v)) for v in at)
    x0, y0 = max(0, x - reach), max(0, y - reach)
    ys, xs = np.nonzero(ink[y0 : y + reach + 1, x0 : x + reach + 1])
    upper, lower = xs[ys < y - y0], xs[ys > y - y0]
    if not len(upper) or not len(lower):
        return "/"
    return "\\" if upper.mean() < lower.mean() else "/"
