"""Draft a network from an image.

Finds what can be told apart by shape alone: thick bars are buses, circles are
machines or (in overlapping pairs) transformers, solid triangles are load arrows,
and ink that connects two of them is a line. Everything else is reported, not
guessed.
"""

from __future__ import annotations

import math

import numpy as np
from scipy import ndimage
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra

from geometry import find_circles, read_weight
from topology import Bus, Line, Load, Machine, Topology, Transformer, show

AROUND = np.ones((3, 3), bool)
name_of = {(0, 1): "down", (0, -1): "up", (-1, 0): "left", (1, 0): "right"}


def detect(image, ink, min_bus=20, rmax=40):
    """Return (topology, notes): a draft, and what needs a look."""
    notes = []
    topo = Topology(size=(ink.shape[1], ink.shape[0]))
    wire, bars = _bars(ink, read_weight(image) * ndimage.binary_dilation(ink), min_bus)
    if not bars:
        notes.append("no buses found: no bar is clearly thicker than the lines. Add them by hand")

    # `owner` marks the pixels of everything recognised; the rest is conductors.
    owner = np.zeros(ink.shape, np.int32)
    found = []

    def claim(kind, element, mask):
        found.append((kind, element))
        owner[mask & (owner == 0)] = len(found)

    yy, xx = np.indices(ink.shape, sparse=True)
    for i, (a, b, thick) in enumerate(bars, 1):
        bus = Bus(str(i), a, b)
        topo.buses.append(bus)
        half = thick / 2 + 1
        (x0, x1), (y0, y1) = sorted((a[0], b[0])), sorted((a[1], b[1]))
        claim("bus", bus, (xx >= x0 - half) & (xx <= x1 + half) & (yy >= y0 - half) & (yy <= y1 + half))

    _circles(topo, find_circles(ink & (owner == 0), rmin=max(8, round(4 * wire)), rmax=rmax), claim, xx, yy, wire)
    arrows = _arrows(ink & (owner == 0), wire, claim)
    _conductors(ink & (owner == 0), owner, found, arrows, topo, notes, min_bus)
    return topo, notes


def _straight_runs(ink, length):
    """Boxes (horizontal, slice_y, slice_x, thickness) of straight ink."""
    runs = []
    for horizontal in (True, False):
        shape = (1, length) if horizontal else (length, 1)
        labels, _ = ndimage.label(ndimage.binary_opening(ink, np.ones(shape)), AROUND)
        for i, (sy, sx) in enumerate(ndimage.find_objects(labels), 1):
            span = (sx if horizontal else sy).stop - (sx if horizontal else sy).start
            runs.append((horizontal, sy, sx, (labels[sy, sx] == i).sum() / span))
    return runs


def _bars(ink, weight, min_bus):
    """(line thickness, [(a, b, thickness)]) with the bars that are buses."""
    runs = _straight_runs(ink, min_bus)
    if not runs:
        return 1, []
    # Lines: the thinnest weight that makes up a fair share of all straight ink.
    lengths = {}
    for horizontal, sy, sx, thick in runs:
        size = sx.stop - sx.start if horizontal else sy.stop - sy.start
        lengths[round(thick)] = lengths.get(round(thick), 0) + size
    wire = min(t for t, n in lengths.items() if n >= 0.15 * sum(lengths.values()))

    def width(horizontal, sy, sx):
        box = weight[max(0, sy.start - 1) : sy.stop + 1, max(0, sx.start - 1) : sx.stop + 1]
        return float(np.median(box.sum(axis=0 if horizontal else 1)))

    light = float(np.median([width(h, sy, sx) for h, sy, sx, t in runs if round(t) == wire]))
    least = wire + 1
    bars = []
    for horizontal in (True, False):
        shape = (least, min_bus) if horizontal else (min_bus, least)
        labels, _ = ndimage.label(ndimage.binary_opening(ink, np.ones(shape)), AROUND)
        for sy, sx in ndimage.find_objects(labels):
            w, h = sx.stop - sx.start, sy.stop - sy.start
            if max(w, h) < 3 * min(w, h) or (w > h) != horizontal:
                continue
            if width(horizontal, sy, sx) < 1.6 * light:
                continue
            # Ink along a whole side: a slice of an arrowhead or a filled box.
            beside = [(ink[k, sx] if horizontal else ink[sy, k]).mean()
                      for s in (sy if horizontal else sx,) for k in (s.start - 2, s.stop + 1)
                      if 0 <= k < ink.shape[0 if horizontal else 1]]
            if max(beside, default=0) > 0.4:
                continue
            cx, cy = (sx.start + sx.stop - 1) / 2, (sy.start + sy.stop - 1) / 2
            # Whole numbers are pixel centres, so the ink ends half a pixel further.
            ends = (((sx.start - 0.5, cy), (sx.stop - 0.5, cy)) if horizontal
                    else ((cx, sy.start - 0.5), (cx, sy.stop - 0.5)))
            bars.append((*ends, min(w, h)))
    return wire, sorted(bars, key=lambda b: (round(b[0][1] / 8), b[0][0]))


def _circles(topo, circles, claim, xx, yy, wire):
    def disc(x, y, r):
        return (xx - x) ** 2 + (yy - y) ** 2 <= (r + wire / 2 + 1) ** 2

    left = sorted(circles, key=lambda c: (c[1], c[0]))
    while left:
        x, y, r, _ = first = left.pop(0)
        partners = [c for c in left if abs(c[2] - r) <= max(2, 0.15 * r)
                    and 0.5 * r < math.dist(c[:2], (x, y)) < 1.7 * r]
        if partners:
            other = max(partners, key=lambda c: c[3])
            left.remove(other)
            n = len(topo.transformers) + 1
            radius = (r + other[2]) / 2
            t = Transformer(f"T{n}", first[:2], other[:2], radius)
            topo.transformers.append(t)
            claim("transformer", t, disc(x, y, r) | disc(*other[:3]))
        else:
            m = Machine(f"G{len(topo.machines) + 1}", (x, y), r)
            topo.machines.append(m)
            claim("machine", m, disc(x, y, r))


def _arrows(ink, wire, claim):
    """Solid triangles, as {index in found: (tip, direction)}."""
    k = max(3, int(round(wire)) + 2)
    solid = ndimage.binary_opening(ink, np.ones((k, k)))
    labels, _ = ndimage.label(solid, AROUND)
    arrows = []
    for i, (sy, sx) in enumerate(ndimage.find_objects(labels), 1):
        blob = labels[sy, sx] == i
        h, w = blob.shape
        fill = blob.mean()
        if not (0.45 < w / h < 2.2 and max(w, h) < 60 and 0.4 < fill < 0.85):
            continue
        cy, cx = ndimage.center_of_mass(blob)
        shift = ((cx - (w - 1) / 2) / w, (cy - (h - 1) / 2) / h)
        axis = 0 if abs(shift[0]) > abs(shift[1]) else 1
        if abs(shift[axis]) < 0.05:  # symmetric: a dot or a filled box
            continue
        # The weight of a triangle is at its base: the tip is the other way.
        d = (-int(np.sign(shift[0])), 0) if axis == 0 else (0, -int(np.sign(shift[1])))
        x = sx.start + (w - 1) / 2 if axis == 0 else float(sx.start + cx)
        y = sy.start + (h - 1) / 2 if axis == 1 else float(sy.start + cy)
        while (0 <= round(y + d[1]) < ink.shape[0] and 0 <= round(x + d[0]) < ink.shape[1]
               and ink[round(y + d[1]), round(x + d[0])]):
            x, y = x + d[0], y + d[1]
        mask = np.zeros(ink.shape, bool)
        mask[max(0, sy.start - 1) : sy.stop + 1, max(0, sx.start - 1) : sx.stop + 1] = True
        arrow = dict(tip=(x, y), direction=d, used=False)
        arrows.append(arrow)
        claim("arrow", arrow, mask)
    return arrows


def _conductors(ink, owner, found, arrows, topo, notes, min_bus):
    """Turn each connected piece of remaining ink into lines and loads."""
    near = ndimage.grey_dilation(owner, size=(5, 5))
    pieces, _ = ndimage.label(ink, AROUND)
    for i, (sy, sx) in enumerate(ndimage.find_objects(pieces), 1):
        piece = pieces[sy, sx] == i
        if piece.sum() < 4:
            continue
        touching = np.where(piece, near[sy, sx], 0)
        contacts = []
        for k in np.unique(touching[touching > 0]):
            spots, count = ndimage.label(touching == k, AROUND)
            for cy, cx in ndimage.center_of_mass(spots > 0, spots, range(1, count + 1)):
                contacts.append((*found[k - 1], (round(cy), round(cx))))
        if not contacts:
            continue  # text, or something that stands alone
        buses = [c for c in contacts if c[0] == "bus"]
        # An arrow is an end, never a place to start.
        contacts.sort(key=lambda c: (c[0] == "arrow", c[0] != "bus"))
        start, *rest = contacts
        if not rest:
            w, h = sx.stop - sx.start, sy.stop - sy.start
            if max(w, h) > 12:
                what = f"{start[0]} {getattr(start[1], 'name', '')}".strip()
                notes.append(f"unrecognised, on {what}: x {sx.start}..{sx.stop}, y {sy.start}..{sy.stop}")
            continue
        for kind, element, pixel in rest:
            if element is start[1] and math.dist(pixel, start[2]) < min_bus:
                continue  # a speck that touches the same bar twice
            path = _trace(piece, start[2], pixel)
            points = [(float(x + sx.start), float(y + sy.start)) for y, x in path]
            points[0] = _land(start, points[0])
            if kind == "arrow":
                element["used"] = True
                if start[0] != "bus":
                    notes.append(f"load arrow at {show(element['tip'])} hangs on a {start[0]}, not on a bus")
                topo.loads.append(Load(f"L{len(topo.loads) + 1}", points[0], element["tip"], name_of[element["direction"]]))
            else:
                points[-1] = _land((kind, element), points[-1])
                topo.lines.append(Line(_straighten(points)))
        if len(buses) > 2:
            names = ", ".join(b[1].name for b in buses)
            notes.append(f"one conductor joins buses {names}: drawn as separate lines from the first")
    for arrow in arrows:
        if not arrow["used"]:
            notes.append(f"solid arrowhead at {show(arrow['tip'])} without a lead to a bus")


def _land(contact, p):
    """Move the end of a path onto the bus axis or circle it touches."""
    kind, element = contact[:2]
    if kind == "bus":
        return element.point(element.fraction(p))
    if kind in ("transformer", "machine"):
        centres = (element.a, element.b) if kind == "transformer" else (element.at,)
        x, y = min(centres, key=lambda c: math.dist(c, p))
        k = element.r / max(math.dist((x, y), p), 1)
        return (x + k * (p[0] - x), y + k * (p[1] - y))
    return p


def _trace(piece, start, goal):
    """Corners (y, x) of the shortest way through a piece of ink."""
    ids = np.full(piece.shape, -1)
    ids[piece] = np.arange(piece.sum())
    # Prefer the middle of a stroke to its edges.
    depth = ndimage.distance_transform_edt(np.pad(piece, 1))[1:-1, 1:-1]
    rows, cols, cost = [], [], []
    for dy, dx in ((0, 1), (1, 0), (1, 1), (1, -1)):
        a = ids[: ids.shape[0] - dy, max(0, -dx) : ids.shape[1] - max(0, dx)]
        b = ids[dy:, max(0, dx) : ids.shape[1] - max(0, -dx)]
        both = (a >= 0) & (b >= 0)
        rows.append(a[both])
        cols.append(b[both])
        da = depth[: ids.shape[0] - dy, max(0, -dx) : ids.shape[1] - max(0, dx)][both]
        cost.append(math.hypot(dy, dx) * (1 + 1 / da))
    n = int(piece.sum())
    graph = coo_matrix((np.concatenate(cost), (np.concatenate(rows), np.concatenate(cols))), (n, n))
    ys, xs = np.nonzero(piece)

    def nearest(p):
        return int(np.hypot(ys - p[0], xs - p[1]).argmin())

    source, target = nearest(start), nearest(goal)
    _, previous = dijkstra(graph.tocsr(), directed=False, indices=source, return_predecessors=True)
    path, node = [], target
    while node >= 0:
        path.append((int(ys[node]), int(xs[node])))
        node = previous[node] if node != source else -1
    return _simplify(path[::-1], 2.5)


def _simplify(path, tolerance):
    """Douglas-Peucker: keep only the corners."""
    if len(path) < 3:
        return path
    p = np.asarray(path, float)
    d = p[-1] - p[0]
    length = np.hypot(*d)
    off = (np.abs(d[0] * (p[:, 1] - p[0, 1]) - d[1] * (p[:, 0] - p[0, 0])) / length
           if length else np.hypot(*(p - p[0]).T))
    k = int(off.argmax())
    if off[k] <= tolerance:
        return [path[0], path[-1]]
    return _simplify(path[: k + 1], tolerance)[:-1] + _simplify(path[k:], tolerance)


def _straighten(points, tolerance=4):
    """Drop the detour around a small symbol, and square up the legs."""
    (x0, y0), (x1, y1) = points[0], points[-1]
    for axis, (run, ahead) in enumerate(((y1 - y0, points[1][1] - y0), (x1 - x0, points[1][0] - x0))):
        aside = max(abs(p[axis] - points[0][axis]) for p in points)
        # Sets off toward its end, unlike a line that is routed around something.
        if abs(points[-1][axis] - points[0][axis]) <= tolerance and aside <= 25 and ahead * run > 0:
            if abs(points[1][axis] - points[0][axis]) <= tolerance:
                points = [points[0], points[-1]]
                break
    return square_up(points, tolerance)


def square_up(points, tolerance=3):
    """Make legs that are nearly horizontal or vertical exactly so."""
    points = [list(p) for p in points]
    for p, q in zip(points, points[1:]):
        for axis in (0, 1):
            if abs(p[axis] - q[axis]) <= tolerance < abs(p[1 - axis] - q[1 - axis]):
                q[axis] = p[axis]
    merged = [points[0]]
    for p in points[1:]:
        if math.dist(p, merged[-1]) > tolerance or p is points[-1]:
            merged.append(p)
    return [tuple(p) for p in merged]
