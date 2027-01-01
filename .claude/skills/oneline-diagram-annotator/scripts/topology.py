"""The network description: what `detect` drafts, you correct, and the rest reads.

All coordinates are image pixels as (x, y): x to the right, y DOWN.
"""

from __future__ import annotations

import json
import math
from dataclasses import asdict, dataclass, field, fields

BOX_KINDS = ("grid", "pv", "block")
SWITCH_KINDS = ("switch", "breaker")


@dataclass
class Bus:
    """Busbar from a to b. Stored left to right, or bottom to top."""

    name: str
    a: tuple
    b: tuple

    def __post_init__(self):
        (ax, ay), (bx, by) = self.a, self.b
        swap = bx < ax if self.horizontal else by > ay
        if swap:
            self.a, self.b = self.b, self.a

    @property
    def horizontal(self):
        return abs(self.b[0] - self.a[0]) >= abs(self.b[1] - self.a[1])

    def fraction(self, p):
        """Position of p along the bar: 0 at a, 1 at b; outside 0..1 beyond it."""
        dx, dy = self.b[0] - self.a[0], self.b[1] - self.a[1]
        return ((p[0] - self.a[0]) * dx + (p[1] - self.a[1]) * dy) / (dx * dx + dy * dy)

    def point(self, t):
        return (self.a[0] + t * (self.b[0] - self.a[0]), self.a[1] + t * (self.b[1] - self.a[1]))

    def distance(self, p):
        return math.dist(p, self.point(min(1, max(0, self.fraction(p)))))


@dataclass
class Line:
    """Conductor through two or more points. Leads of devices are lines too."""

    points: list
    label: str = ""


@dataclass
class Transformer:
    """Two circles of radius r, centred at a and b."""

    name: str
    a: tuple
    b: tuple
    r: float

    def __post_init__(self):
        # A pixel of difference between two fitted centres is noise, not tilt.
        (ax, ay), (bx, by) = self.a, self.b
        if abs(ax - bx) <= 2:
            self.a, self.b = ((ax + bx) / 2, ay), ((ax + bx) / 2, by)
        elif abs(ay - by) <= 2:
            self.a, self.b = (ax, (ay + by) / 2), (bx, (ay + by) / 2)


@dataclass
class Machine:
    """One circle: generator, motor, synchronous condenser."""

    name: str
    at: tuple
    r: float


@dataclass
class Load:
    """Arrow from the point `at` on its bus to `tip`.

    `direction` is where the arrow points. When `tip` is not straight ahead, the
    lead first steps aside and then turns into that direction.
    """

    name: str
    at: tuple
    tip: tuple
    direction: str | None = None  # "down", "up", "left", "right"

    def __post_init__(self):
        if self.direction is None:
            dx, dy = self.tip[0] - self.at[0], self.tip[1] - self.at[1]
            if abs(dy) < 4 <= abs(dx):
                self.direction = "right" if dx > 0 else "left"
            else:
                self.direction = "down" if dy > 0 else "up"


@dataclass
class Switch:
    """Switch or breaker at a point on a line, which runs on through it."""

    name: str
    at: tuple
    kind: str = "switch"
    lean: str | None = None  # "/" or "\\"; None reads it from the image


@dataclass
class Box:
    """Rectangle with corners a and b: external grid, PV panel, other device."""

    name: str
    a: tuple
    b: tuple
    kind: str = "block"


@dataclass
class Topology:
    size: tuple  # image width and height
    buses: list[Bus] = field(default_factory=list)
    lines: list[Line] = field(default_factory=list)
    transformers: list[Transformer] = field(default_factory=list)
    machines: list[Machine] = field(default_factory=list)
    loads: list[Load] = field(default_factory=list)
    switches: list[Switch] = field(default_factory=list)
    boxes: list[Box] = field(default_factory=list)

    def bus_at(self, p, within=10):
        """The bus whose bar passes within `within` pixels of p, or None."""
        near = min(self.buses, key=lambda b: b.distance(p), default=None)
        return near if near and near.distance(p) <= within else None

    def box_at(self, p, within=10):
        """The box whose rectangle, widened by `within`, holds p, or None."""
        for box in self.boxes:
            (x0, x1), (y0, y1) = sorted((box.a[0], box.b[0])), sorted((box.a[1], box.b[1]))
            if x0 - within <= p[0] <= x1 + within and y0 - within <= p[1] <= y1 + within:
                return box
        return None

    def check(self):
        """Mistakes in the description itself, as a list of sentences."""
        found = []
        for group in ("buses", "transformers", "machines", "loads", "switches", "boxes"):
            names = [e.name for e in getattr(self, group)]
            for name in sorted({n for n in names if names.count(n) > 1}):
                found.append(f"{group}: the name {name!r} is used more than once")
        for i, line in enumerate(self.lines):
            for p in (line.points[0], line.points[-1]):
                if not self._touches(p):
                    found.append(f"line {i} ({line.label or 'no label'}) ends at nothing: {show(p)}")
                bus = self.bus_at(p)
                if bus and not 0.01 < bus.fraction(p) < 0.99:
                    found.append(f"line {i} ends on the tip of bus {bus.name}, not inside it")
        for load in self.loads:
            if not self._touches(load.at):
                found.append(f"load {load.name} is on no bus: {show(load.at)}")
        for switch in self.switches:
            if not any(distance_to_path(switch.at, ln.points) <= 8 for ln in self.lines):
                found.append(f"{switch.kind} {switch.name} is on no line: {show(switch.at)}")
        for load in self.loads:
            if load.direction not in ("down", "up", "left", "right"):
                found.append(f"load {load.name}: direction must be down, up, left or right")
        for box in self.boxes:
            if box.kind not in BOX_KINDS:
                found.append(f"box {box.name}: kind must be one of {BOX_KINDS}")
        for switch in self.switches:
            if switch.kind not in SWITCH_KINDS:
                found.append(f"switch {switch.name}: kind must be one of {SWITCH_KINDS}")
        return found

    def _touches(self, p, within=10):
        """Whether p lies on a bus, a device, or the end or course of another line."""
        if self.bus_at(p, within):
            return True
        circles = [(c, t.r) for t in self.transformers for c in (t.a, t.b)]
        circles += [(m.at, m.r) for m in self.machines]
        if any(math.dist(p, c) <= r + within for c, r in circles):
            return True
        if self.box_at(p, within):
            return True
        others = [ln for ln in self.lines if p not in (ln.points[0], ln.points[-1])]
        shared = sum(p in (ln.points[0], ln.points[-1]) for ln in self.lines) > 1
        return shared or any(distance_to_path(p, ln.points) <= within for ln in others)


def distance_to_path(p, points):
    """Distance from p to the nearest point of a polyline."""
    best = math.inf
    for (ax, ay), (bx, by) in zip(points, points[1:]):
        dx, dy = bx - ax, by - ay
        t = ((p[0] - ax) * dx + (p[1] - ay) * dy) / ((dx * dx + dy * dy) or 1)
        t = min(1, max(0, t))
        best = min(best, math.dist(p, (ax + t * dx, ay + t * dy)))
    return best


def show(p):
    return f"({p[0]:.0f}, {p[1]:.0f})"


# ── JSON ────────────────────────────────────────────────────────────────────


def save(topo, path):
    """Write JSON with one element per line, so it is easy to edit by hand."""
    data = asdict(topo)
    parts = [f'  "size": {json.dumps(list(topo.size))}']
    for key, items in data.items():
        if key == "size":
            continue
        rows = []
        for item in items:
            row = {k: _round(v) for k, v in item.items() if v is not None}
            rows.append("    " + json.dumps(row, ensure_ascii=False))
        body = "[\n" + ",\n".join(rows) + "\n  ]" if rows else "[]"
        parts.append(f'  "{key}": {body}')
    with open(path, "w", encoding="utf-8") as out:
        out.write("{\n" + ",\n".join(parts) + "\n}\n")


def load(path):
    with open(path, encoding="utf-8") as source:
        data = json.load(source)
    kinds = dict(buses=Bus, lines=Line, transformers=Transformer, machines=Machine,
                 loads=Load, switches=Switch, boxes=Box)
    unknown = set(data) - set(kinds) - {"size"}
    if unknown or "size" not in data:
        raise ValueError(f"{path}: expected 'size' and {sorted(kinds)}; not known: {sorted(unknown)}")
    groups = {}
    for key, kind in kinds.items():
        accepted = {f.name for f in fields(kind)}
        groups[key] = []
        for item in data.get(key, []):
            if set(item) - accepted:
                raise ValueError(f"{path}: {key}: {item} has keys other than {sorted(accepted)}")
            groups[key].append(kind(**{k: _points(v) for k, v in item.items()}))
    return Topology(size=tuple(data["size"]), **groups)


def _round(v):
    if isinstance(v, float):
        return int(v) if v == int(v) else round(v, 1)
    return [_round(x) for x in v] if isinstance(v, (list, tuple)) else v


def _points(v):
    if isinstance(v, list):
        return [tuple(p) for p in v] if v and isinstance(v[0], list) else tuple(v)
    return v
