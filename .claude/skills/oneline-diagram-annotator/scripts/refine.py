"""Fit every element of a topology to the ink, and measure how well it sits."""

from __future__ import annotations

import math

import numpy as np

from geometry import coverage, fit_circle, fit_segment, grow_bar


def refine(ink, topo, window=8, grow=True):
    """Improve `topo` in place.

    Buses first, as line ends are put back on them. `grow=False` keeps the bus
    lengths as given.
    """
    for bus in topo.buses:
        fit = fit_segment(ink, bus.a, bus.b, window, prefer_thick=True)
        if fit:
            bus.a, bus.b, thickness = fit
            if grow:
                bus.a, bus.b = grow_bar(ink, bus.a, bus.b, thickness)
            bus.__post_init__()
    for t in topo.transformers:
        # Each circle stays closest to its own seed, so the two cannot swap.
        ax, ay, ar = fit_circle(ink, *t.a, t.r, min(window, t.r / 3))
        bx, by, br = fit_circle(ink, *t.b, t.r, min(window, t.r / 3))
        t.a, t.b, t.r = (ax, ay), (bx, by), (ar + br) / 2
        t.__post_init__()
    for m in topo.machines:
        x, y, m.r = fit_circle(ink, *m.at, m.r, window)
        m.at = (x, y)
    for line in topo.lines:
        line.points = _refine_path(ink, topo, line.points, window)


def _refine_path(ink, topo, points, window):
    """Fit each leg, then put the corners where neighbouring legs meet."""
    legs = []
    for a, b in zip(points, points[1:]):
        fit = fit_segment(ink, a, b, window)
        a, b = (fit[0], fit[1]) if fit else (a, b)
        legs.append((np.asarray(a, float), np.asarray(b, float)))
    out = [legs[0][0]]
    for (a, b), (c, d), corner in zip(legs, legs[1:], points[1:]):
        meet = _intersection(a, b, c, d)
        ok = meet is not None and math.dist(meet, corner) <= 3 * window
        out.append(meet if ok else (b + c) / 2)
    out.append(legs[-1][1])
    for end, (a, b) in ((0, legs[0]), (-1, legs[-1])):
        bus = topo.bus_at(points[end])
        if bus:
            meet = _intersection(a, b, np.asarray(bus.a, float), np.asarray(bus.b, float))
            if meet is not None and math.dist(meet, points[end]) <= 3 * window:
                out[end] = meet
    return [tuple(map(float, p)) for p in out]


def _intersection(a, b, c, d):
    m = np.column_stack([b - a, c - d])
    if abs(np.linalg.det(m)) <= 0.05 * np.hypot(*(b - a)) * np.hypot(*(d - c)):
        return None  # parallel, or a leg without length
    return a + np.linalg.solve(m, c - a)[0] * (b - a)


def report(ink, topo):
    """(coverage, element) for every bus and line, worst first."""
    rows = [(coverage(ink, [b.a, b.b]), f"bus {b.name}") for b in topo.buses]
    for i, line in enumerate(topo.lines):
        name = f"line {i}" + (f" ({line.label})" if line.label else "")
        rows.append((coverage(ink, line.points), name))
    return sorted(rows)
