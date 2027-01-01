"""Fit lines, bars and circles to the ink of an image.

One method serves straight and tilted elements: `fit_segment` slides and tilts a
seed across a narrow strip and keeps the position with the most ink under it.
The winner is one connected band of ink, so the result can never end up in the
white gap between two parallel bars.
"""

from __future__ import annotations

import math

import numpy as np
from PIL import Image
from scipy import ndimage
from scipy.signal import fftconvolve


def read_ink(path, threshold=140):
    """(image, ink): ink is True where any channel is dark, so coloured lines
    count and pale backgrounds do not."""
    with Image.open(path) as source:
        image = source.convert("RGBA")
    white = Image.new("RGBA", image.size, "white")
    image = Image.alpha_composite(white, image).convert("RGB")
    return image, np.asarray(image).min(axis=2) < threshold


def read_weight(image):
    """Ink as a weight from 0 to 1. Adds up to the true width of a stroke, where
    counting pixels makes a thin stroke look thicker than it is."""
    return 1 - np.asarray(image).min(axis=2) / 255


def _sample(ink, x, y):
    """Values of `ink` at float coordinates; False outside the image."""
    xi, yi = np.rint(x).astype(int), np.rint(y).astype(int)
    h, w = ink.shape
    inside = (xi >= 0) & (xi < w) & (yi >= 0) & (yi < h)
    return np.where(inside, ink[yi.clip(0, h - 1), xi.clip(0, w - 1)], False)


def _strip(ink, a, b, half, margin=0):
    """Ink along a→b as an array [offset, distance]; offsets run -half..half to
    the left-hand side of the direction (image coordinates)."""
    a, b = np.asarray(a, float), np.asarray(b, float)
    length = float(np.hypot(*(b - a)))
    u = (b - a) / max(length, 1e-9)
    n = np.array([-u[1], u[0]])
    along = np.arange(-margin, length + margin + 1)
    off = np.arange(-half, half + 1)[:, None]
    return _sample(ink, a[0] + along * u[0] + off * n[0], a[1] + along * u[1] + off * n[1]), u, n


def coverage(ink, points, half=2):
    """Fraction of a polyline that has ink within `half` pixels."""
    hit = total = 0
    for a, b in zip(points, points[1:]):
        strip, _, _ = _strip(ink, a, b, half)
        hit += strip.any(axis=0).sum()
        total += strip.shape[1]
    return hit / total if total else 0.0


def fit_segment(ink, a, b, window=8, prefer_thick=False):
    """Move and tilt the segment a→b onto the ink near it.

    Returns (a, b, thickness) or None when less than half the segment has ink.
    `window` is the largest shift in pixels at either end.
    """
    strip, u, n = _strip(ink, a, b, 2 * window)
    size, length = strip.shape
    if length < 4:
        return None
    limit = min(window, length // 5)  # a short segment says little about tilt
    position = np.linspace(-0.5, 0.5, length)
    columns = np.arange(length)
    rows = np.arange(-window, window + 1)[:, None] + size // 2
    best = None
    for tilt in np.arange(-2 * limit, 2 * limit + 1):
        shifted = rows + np.rint(position * tilt).astype(int)
        profile = strip[shifted.clip(0, size - 1), columns].mean(axis=1)
        sharpness = float((profile**2).sum()) - 0.002 * abs(tilt)
        if best is None or sharpness > best[0]:
            best = (sharpness, tilt, profile)
    _, tilt, profile = best
    if profile.max() < 0.5:
        return None
    # Bands of adjacent offsets with ink; the seed's own band wins when unsure.
    bands, count = ndimage.label(profile >= 0.6 * profile.max())
    offsets = np.arange(-window, window + 1)

    def quality(k):
        inside = bands == k
        centre = np.average(offsets[inside], weights=profile[inside])
        q = profile[inside].max() * (1 - 0.4 * abs(centre) / window)
        return q * (math.sqrt(inside.sum()) if prefer_thick else 1), centre, int(inside.sum())

    _, centre, thickness = max(quality(k) for k in range(1, count + 1))
    a, b = np.asarray(a, float), np.asarray(b, float)
    return (
        tuple(map(float, a + n * (centre - tilt / 2))),
        tuple(map(float, b + n * (centre + tilt / 2))),
        thickness,
    )


def grow_bar(ink, a, b, thickness, max_gap=1, reach=60):
    """Ends of the bar through a→b: where it stops being as thick as a bar.

    A conductor that continues in line with the bar is thinner, so it does not
    lengthen it.
    """
    strip, u, _ = _strip(ink, a, b, thickness // 2, margin=reach)
    solid = strip.mean(axis=0) >= 0.8
    middle = len(solid) // 2
    if not solid[middle]:
        near = np.flatnonzero(solid)
        if not len(near):
            return a, b
        middle = int(near[np.abs(near - middle).argmin()])

    def walk(step):
        end = i = middle
        while 0 <= i < len(solid) and abs(i - end) <= max_gap:
            if solid[i]:
                end = i
            i += step
        return end

    a = np.asarray(a, float)
    start, stop = walk(-1) - reach - 0.5, walk(1) - reach + 0.5
    return tuple(map(float, a + u * start)), tuple(map(float, a + u * stop))


# ── Circles ─────────────────────────────────────────────────────────────────


def ring_maps(ink, radii):
    """For each radius an image: how much of a circle centred there is inked."""
    soft = ndimage.binary_dilation(ink, iterations=1).astype(np.float32)
    exact = ink.astype(np.float32)
    source = 0.5 * soft + 0.5 * exact
    maps = {}
    for r in radii:
        angles = np.linspace(0, 2 * math.pi, max(24, int(8 * r)), endpoint=False)
        x, y = np.rint(r * np.cos(angles)).astype(int), np.rint(r * np.sin(angles)).astype(int)
        ring = np.zeros((2 * r + 1, 2 * r + 1), np.float32)
        ring[y + r, x + r] = 1
        maps[r] = fftconvolve(source, ring / ring.sum(), mode="same")
    return maps


def find_circles(ink, rmin=7, rmax=40, minimum=0.92, gap=4):
    """Drawn circles as (x, y, r, score). Filled discs are not circles."""
    rmax = min(rmax, min(ink.shape) // 2 - gap - 1)
    if rmax < rmin:
        return []
    maps = ring_maps(ink, range(rmin - gap, rmax + gap + 1))
    found = []
    for r in range(rmin, rmax + 1):
        here = maps[r]
        # A circle is a line: much less ink just inside and just outside it.
        around = np.maximum(maps[r - gap], maps[r + gap])
        peaks = (here >= minimum) & (around < 0.6) & (here == ndimage.maximum_filter(here, 5))
        found += [(float(x), float(y), r, float(here[y, x])) for y, x in zip(*np.nonzero(peaks))]
    found.sort(key=lambda c: -c[3])
    kept = []
    for c in found:
        if all(math.dist(c[:2], k[:2]) > 0.45 * k[2] for k in kept):
            kept.append(c)
    return kept


def fit_circle(ink, x, y, r, window=8):
    """The drawn circle nearest to a seed, as (x, y, r)."""
    r = int(round(r))
    pad = r + 2 * math.ceil(window) + 6
    x0, y0 = max(0, int(x) - pad), max(0, int(y) - pad)
    crop = ink[y0 : int(y) + pad, x0 : int(x) + pad]
    best = None
    for radius, scores in ring_maps(crop, range(max(3, r - math.ceil(window)), r + math.ceil(window) + 1)).items():
        yy, xx = np.indices(scores.shape)
        far = np.hypot(xx + x0 - x, yy + y0 - y)
        scores = np.where(far <= window, scores - 0.01 * far, -1)
        cy, cx = np.unravel_index(scores.argmax(), scores.shape)
        if best is None or scores[cy, cx] > best[0]:
            best = (scores[cy, cx], float(cx + x0), float(cy + y0), float(radius))
    return best[1:] if best and best[0] > 0.6 else (float(x), float(y), float(r))


# ── Whole image ─────────────────────────────────────────────────────────────


def skew(ink, limit=6.0):
    """Angle in degrees by which the drawing is turned counter-clockwise."""
    ys, xs = np.nonzero(ink)
    if len(xs) > 40000:
        pick = np.random.default_rng(0).choice(len(xs), 40000, replace=False)
        ys, xs = ys[pick], xs[pick]

    def sharpness(angle):
        c, s = math.cos(math.radians(angle)), math.sin(math.radians(angle))
        total = 0.0
        for v in (ys * c + xs * s, xs * c - ys * s):
            counts = np.bincount(np.rint(v - v.min()).astype(int))
            total += float((counts.astype(float) ** 2).sum())
        return total

    best = 0.0
    for step, reach in ((0.5, limit), (0.1, 0.5), (0.02, 0.1)):
        options = best + np.arange(-reach, reach + step / 2, step)
        best = float(max(options, key=lambda a: (sharpness(a), -abs(a))))
    return round(best, 2)
