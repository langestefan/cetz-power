"""Turn a topology into a netlist or into a cetz-power diagram."""

from __future__ import annotations

import math
import re

from topology import distance_to_path

# ── Netlist ─────────────────────────────────────────────────────────────────

NUMBER = r"\d*\.?\d+(?:e[+-]?\d+)?"


def parse_label(label):
    """Impedance and length in a label: "0.002 + j0.025 pu", "2.8 km", "35 m"."""
    text = label.lower().replace(" ", "").replace(",", ".").replace("−", "-")
    values = {}
    z = re.search(rf"(?:({NUMBER}))?([+-]?)j({NUMBER})", text)
    if z:
        x = float(z[3])
        values.update(r=float(z[1] or 0), x=-x if z[2] == "-" else x)
    length = re.search(rf"({NUMBER})(km|m)(?![a-z])", text)
    if length:
        values["km"] = float(length[1]) / (1 if length[2] == "km" else 1000)
    return values


def _ends_on_circle(topo, line, c, r, slack=8):
    """Index (0 or -1) of the line's end on the circle, or None.

    An end on a bus belongs to the bus, also when a circle is right beside it.
    """
    near = [(abs(math.dist(line.points[i], c) - r), i) for i in (0, -1)
            if not topo.bus_at(line.points[i], within=3)]
    if not near:
        return None
    off, i = min(near)
    return i if off <= slack else None


def _bus_of(topo, c, r, exclude=()):
    """Bus behind a winding or machine: along its lead, else the bar it touches."""
    for line in topo.lines:
        i = _ends_on_circle(topo, line, c, r)
        if i is not None:
            bus = topo.bus_at(line.points[-1 - i])
            if bus and bus.name not in exclude:
                return bus.name
    bus = topo.bus_at(c, within=r + 10)
    return bus.name if bus and bus.name not in exclude else None


def netlist(topo):
    """Buses, branches, machines and loads, connected by bus name.

    A connection that cannot be found is None, and listed under "problems".
    """
    problems = topo.check()
    circles = [(c, t.r) for t in topo.transformers for c in (t.a, t.b)]
    circles += [(m.at, m.r) for m in topo.machines]
    branches = []
    for i, line in enumerate(topo.lines):
        if any(_ends_on_circle(topo, line, c, r) is not None for c, r in circles):
            continue  # the lead of a device
        if any(topo.box_at(p) and not topo.bus_at(p) for p in (line.points[0], line.points[-1])):
            continue
        ends = [topo.bus_at(p) for p in (line.points[0], line.points[-1])]
        if not all(ends):
            problems.append(f"line {i} ({line.label or 'no label'}) does not join two buses")
        on_line = [s.name for s in topo.switches if distance_to_path(s.at, line.points) <= 8]
        branches.append(dict(type="line", ends=[e and e.name for e in ends], label=line.label,
                             **parse_label(line.label), **({"switches": on_line} if on_line else {})))
    for t in topo.transformers:
        a = _bus_of(topo, t.a, t.r)
        # The two circles overlap: a lead of one may pass for the other's.
        b = _bus_of(topo, t.b, t.r, exclude=(a,))
        if _nearer(topo, t, a, b):
            a = _bus_of(topo, t.a, t.r, exclude=(b,))
        if not a or not b:
            problems.append(f"transformer {t.name} is not connected on both sides")
        branches.append(dict(type="transformer", ends=[a, b], label=t.name))
    machines = []
    for m in topo.machines:
        bus = _bus_of(topo, m.at, m.r)
        if not bus:
            problems.append(f"machine {m.name} is not connected")
        machines.append(dict(name=m.name, bus=bus))
    loads = []
    for load in topo.loads:
        bus = topo.bus_at(load.at)
        loads.append(dict(name=load.name, bus=bus and bus.name))
    return dict(buses=[b.name for b in topo.buses], branches=branches, machines=machines,
                loads=loads, problems=problems)


def _nearer(topo, t, a, b):
    """True when winding a took the bus on b's side and b was left empty."""
    if a is None or b is not None:
        return False
    bus = next(x for x in topo.buses if x.name == a)
    return bus.distance(t.b) < bus.distance(t.a)


def netlist_text(net):
    out = ["buses: " + ", ".join(net["buses"]), "", "branches:"]
    for b in net["branches"]:
        extra = "  ".join(f"{k}={b[k]}" for k in ("r", "x", "km", "switches") if k in b)
        ends = " - ".join(e or "?" for e in b["ends"])
        out.append(f"  {b['type']:<12}{ends:<12}{b['label']}  {extra}".rstrip())
    for group in ("machines", "loads"):
        out += ["", f"{group}:"] + [f"  {e['name']:<12}{e['bus'] or '?'}" for e in net[group]]
    if net["problems"]:
        out += ["", "problems:"] + [f"  {p}" for p in net["problems"]]
    return "\n".join(out)


# ── cetz-power ──────────────────────────────────────────────────────────────


def _n(v, digits=2):
    text = f"{v:.{digits}f}"
    if "." in text:
        text = text.rstrip("0").rstrip(".")
    return "0" if text == "-0" else text


def _str(s):
    return '"' + str(s).replace("\\", "\\\\").replace('"', '\\"') + '"'


def _content(s):
    return "[" + re.sub(r"([\\\[\]#$*_`<>@~])", r"\\\1", str(s)) + "]"


class _Typst:
    """Writes the diagram; names are made valid and unique as CeTZ names."""

    def __init__(self, topo, scale):
        self.topo, self.scale = topo, scale
        self.out, self.names = [], {}

    def name(self, element, prefix=""):
        key = id(element)
        if key not in self.names:
            base = prefix + re.sub(r"[^\w-]+", "-", element.name).strip("-")
            name, i = base or prefix or "x", 2
            while name in self.names.values():
                name, i = f"{base}-{i}", i + 1
            self.names[key] = name
        return self.names[key]

    def p(self, p):
        return f"P({_n(p[0], 1)}, {_n(p[1], 1)})"

    def length(self, pixels):
        return _n(pixels * self.scale)

    def section(self, title, rows):
        if rows:
            self.out += ["", f"  // {title}"] + ["  " + r for r in rows]

    def end(self, p, toward):
        """Coordinate of a line end: on its bus, opposite the next point."""
        bus = self.topo.bus_at(p)
        if not bus:
            return self.p(p)
        name = _str(self.name(bus, "b"))
        t = min(0.98, max(0.02, bus.fraction(p)))
        dx, dy = toward[0] - p[0], toward[1] - p[1]
        squarely = abs(dx if bus.horizontal else dy) <= 2 and 0 <= bus.fraction(toward) <= 1
        return f"bus-at({name}, {self.p(toward)})" if squarely else f"bus-frac({name}, {_n(t, 3)})"

    def wire(self, points, label=""):
        caption = f", label: {_content(label)}" if label else ""
        first, last = self.topo.bus_at(points[0]), self.topo.bus_at(points[-1])
        (x0, y0), (x1, y1) = points[0], points[-1]
        if len(points) == 2 and first and last and first is not last:
            across = first.horizontal == last.horizontal and (
                abs(x1 - x0) if first.horizontal else abs(y1 - y0)) <= 2
            if across:
                a, b = _str(self.name(first, "b")), _str(self.name(last, "b"))
                return f"link({a}, {b}, from: {_n(first.fraction(points[0]))}{caption})"
        coords = [self.end(points[0], points[1]), *map(self.p, points[1:-1]),
                  self.end(points[-1], points[-2])]
        return f"wire({', '.join(coords)}{caption})"


def cetz(topo, scale=None, package="/src/lib.typ"):
    """Typst source of a first version of the diagram.

    `scale` is centimetres per pixel; by default the shortest bus becomes 0.8 cm,
    within a figure of 8 to 24 cm wide.
    """
    width, height = topo.size
    if scale is None:
        shortest = min((math.dist(b.a, b.b) for b in topo.buses), default=40)
        scale = min(max(0.8 / max(shortest, 1), 8 / width), 24 / width)
    w = _Typst(topo, scale)
    w.section("Buses", [
        f"bus({_str(w.name(b, 'b'))}, {w.p(b.a)}, {w.p(b.b)}, label: "
        f"(content: {_content(b.name)}, side: {_str('east' if b.horizontal else 'north')}, distance: 0.1))"
        for b in topo.buses])

    used = set()
    w.section("Transformers", [_transformer(w, t, used) for t in topo.transformers])
    w.section("Machines", [
        f'machine({_str(w.name(m))}, {w.p(m.at)}, "G", radius: {w.length(m.r)}, '
        f"label: (content: {_content(m.name)}, distance: 0.1))" for m in topo.machines])
    w.section("Other devices", [_box(w, b) for b in topo.boxes])
    rows = []
    placed = set()
    for line in topo.lines:
        if id(line) not in used:
            rows += _line(w, line, placed)
    w.section("Lines", rows)
    w.section("Switches that are on no line", [
        f"// {s.kind} {s.name} near pixel ({_n(s.at[0], 0)}, {_n(s.at[1], 0)})"
        for s in topo.switches if id(s) not in placed])
    w.section("Loads", [_load(w, load) for load in topo.loads])
    head = [
        f'#import "{package}": *',
        "#set page(margin: 10pt, width: auto, height: auto)",
        "#set text(size: 8pt)",
        "",
        "// Generated from an image: a starting point. Positions are image pixels.",
        "#diagram(length: 1cm, {",
        f"  let s = {scale:.4f} // cm per pixel",
        f"  let P = pixel-map(s, height: {_n(height, 0)})",
    ]
    return "\n".join(head + w.out + ["})", ""])


def _transformer(w, t, used):
    """Between its two buses when both leads are straight, else body only."""
    length = math.dist(t.a, t.b) or 1
    u = ((t.b[0] - t.a[0]) / length, (t.b[1] - t.a[1]) / length)
    ends = []
    for c, other, sign in ((t.a, t.b, -1), (t.b, t.a, 1)):
        edge = (c[0] + sign * u[0] * t.r, c[1] + sign * u[1] * t.r)
        ends.append(w.p(edge))
        for line in w.topo.lines:
            i = _ends_on_circle(w.topo, line, c, t.r)
            if i is None or len(line.points) != 2:
                continue
            p, far = line.points[i], line.points[-1 - i]
            bus = w.topo.bus_at(far)
            away = (far[0] - c[0]) * u[0] * sign + (far[1] - c[1]) * u[1] * sign
            aside = abs((far[0] - c[0]) * u[1] - (far[1] - c[1]) * u[0])
            busy = any(distance_to_path(s.at, line.points) <= 8 for s in w.topo.switches)
            if bus and away > 0 and aside <= 4 and not busy and math.dist(p, other) > t.r:
                ends[-1] = w.end(far, c)
                used.add(id(line))
                break
        else:
            # No lead found: the symbol may sit right on the bar.
            bus = w.topo.bus_at(edge)
            if bus and 0 <= bus.fraction(c) <= 1:
                ends[-1] = f"bus-at({_str(w.name(bus, 'b'))}, {w.p(c)})"
    return (f"transformer({_str(w.name(t))}, {ends[0]}, {ends[1]}, radius: {w.length(t.r)}, "
            f"distance: {w.length(length)}, label: {_content(t.name)})")


def _line(w, line, placed, half=11):
    """A line, interrupted at each switch on it."""
    on_it = []
    for s in w.topo.switches:
        legs = [(distance_to_path(s.at, leg), k)
                for k, leg in enumerate(zip(line.points, line.points[1:]))]
        off, k = min(legs)
        if off <= 8 and id(s) not in placed:
            a, b = line.points[k], line.points[k + 1]
            length = math.dist(a, b) or 1
            u = ((b[0] - a[0]) / length, (b[1] - a[1]) / length)
            t = (s.at[0] - a[0]) * u[0] + (s.at[1] - a[1]) * u[1]
            t = min(max(t, half + 1), length - half - 1)
            on_it.append((k, t, s, a, u))
            placed.add(id(s))
    if not on_it:
        return [w.wire(line.points, line.label)]
    rows, start, index = [], [line.points[0]], 0
    for k, t, s, a, u in sorted(on_it, key=lambda e: e[:2]):
        pins = [(a[0] + (t + d) * u[0], a[1] + (t + d) * u[1]) for d in (-half, half)]
        rows.append(w.wire(start + line.points[index + 1 : k + 1] + [pins[0]]))
        rows.append(f"{s.kind}({_str(w.name(s))}, {w.p(pins[0])}, {w.p(pins[1])}, "
                    f"label: {_content(s.name)})")
        start, index = [pins[1]], k
    rows.append(w.wire(start + line.points[index + 1 :], line.label))
    return rows


def _box(w, b):
    x0, x1 = sorted((b.a[0], b.b[0]))
    y0, y1 = sorted((b.a[1], b.b[1]))
    wide, high = w.length(x1 - x0), w.length(y1 - y0)
    name, label = _str(w.name(b)), _content(b.name)
    if b.kind == "grid":
        foot = w.p(((x0 + x1) / 2, y1))
        return f"external-grid({name}, {foot}, width: {wide}, height: {high}, lead: 0, label: {label})"
    if b.kind == "pv":
        top = w.p(((x0 + x1) / 2, y0))
        aspect = _n((y1 - y0) / max(1, x1 - x0))
        return f"pv-panel({name}, {top}, size: {wide}, aspect: {aspect}, lead: 0, label: {label})"
    middle = w.p(((x0 + x1) / 2, (y0 + y1) / 2))
    return f"block({name}, {middle}, width: {wide}, height: {high}, body: {label})"


def _load(w, load):
    dx, dy = load.tip[0] - load.at[0], load.tip[1] - load.at[1]
    angle = {"down": 0, "right": 90, "up": 180, "left": 270}[load.direction]
    # Distance along the arrow, and the step aside before it (`elbow:`, which
    # counts to the right of a downward arrow and turns with it).
    run, aside = {"down": (dy, dx), "up": (-dy, -dx), "right": (dx, -dy), "left": (-dx, dy)}[
        load.direction]
    run = abs(run) * w.scale
    size = min(0.18, 0.6 * run)
    extra = f", angle: {angle}deg" if angle else ""
    if abs(aside) >= 4:
        extra += f", elbow: {_n(aside * w.scale)}"
    bus = w.topo.bus_at(load.at)
    at = w.p(load.at)
    if bus:
        t = min(0.98, max(0.02, bus.fraction(load.at)))
        at = f"bus-frac({_str(w.name(bus, 'b'))}, {_n(t, 3)})"
    return (f"load({_str(w.name(load))}, {at}{extra}, size: {_n(size)}, "
            f"lead: {_n(run - size)}, label: {_content(load.name)})")
