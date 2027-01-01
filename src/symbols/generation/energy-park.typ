// Energy park — a solid pictogram of wind turbines, rows of solar panels and a
// battery, in any combination, in a square box.
//
// The geometry lives on a 4 x 4 grid with the origin in the lower left
// corner. Everything visible is a filled shape rather than a stroke, so the
// line weights follow `size` and `scale`.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors, inline-leads
#import "/src/utils.typ": normalise-scale, or-auto, solid-paint

// ── Layouts ──────────────────────────────────────────────────────────
// One per combination of technologies:
//
// - turbines: per number of turbines, each as (x, hub height, blade length,
//   mast foot). With solar rows the foot is left out: the mast ends behind the
//   rearmost row. A mast is 1.6 to 2 blade lengths.
// - field: the solar rows, as (scale, left edge, foot).
// - batteries: per number of turbines, as (scale, left edge, foot). A battery
//   stands beside the masts, never in front of one.
#let _layouts = (
  wind: (
    turbines: (
      ((2, 2.45, 1.5, 0.05),),
      ((0.98, 2.43, 1.12, 0.43), (3.02, 2.43, 1.12, 0.43)),
      ((0.7, 1.75, 0.8, 0.3), (3.3, 1.75, 0.8, 0.3), (2, 2.5, 1.2, 0.3)),
    ),
  ),
  solar: (field: (1.22, 0.06, 0.77)),
  battery: (batteries: ((1.85, 0.98, 0.15),)),
  wind-solar: (
    turbines: (
      ((2, 2.85, 1.1),),
      ((1, 2.85, 1.1), (3, 2.85, 1.1)),
      ((0.83, 2.42, 0.83), (3.17, 2.42, 0.83), (2, 3.02, 0.93)),
    ),
    field: (1, 0.41, 0),
  ),
  wind-battery: (
    turbines: (
      ((1.55, 2.7, 1.25, 0.35),),
      ((0.98, 2.7, 1.12, 0.55), (3.02, 2.7, 1.12, 0.55)),
      ((0.68, 2, 0.78, 0.55), (3.31, 2.33, 0.78, 0.7), (1.75, 2.86, 1.04, 0.7)),
    ),
    batteries: ((1, 2.5, 0), (1, 1.45, 0), (0.93, 2.02, 0)),
  ),
  solar-battery: (
    field: (0.84, 0.03, 0.93),
    batteries: ((1.08, 2.78, 0.93),),
  ),
  wind-solar-battery: (
    turbines: (
      ((1.35, 2.78, 1.15),),
      ((0.98, 2.95, 0.98), (2.3, 2.5, 0.87)),
      ((0.7, 2.37, 0.76), (2.34, 2.37, 0.76), (1.52, 2.98, 0.8)),
    ),
    field: (0.86, 0.02, 0),
    batteries: ((1, 2.88, 0), (1, 2.88, 0), (1, 2.88, 0)),
  ),
)

// Solar rows as (near low, near high, far high, far low), front to back, per
// number of rows. They recede to the upper left; `depth` is the distance along
// a row relative to the distance to its near edge, which spaces the joints.
#let _rows = (
  (
    depth: 0.4035,
    quads: (((2.185, 0.1), (3.182, 0.975), (0.709, 1.92), (0, 1.271)),),
  ),
  (
    depth: 0.3587,
    quads: (
      ((1.135, 0.1), (1.792, 0.724), (0.485, 1.701), (0, 1.24)),
      ((2.457, 0.46), (3.141, 1.084), (1.566, 1.953), (1.061, 1.492)),
    ),
  ),
  (
    depth: 0.3587,
    quads: (
      ((0.838, 0.1), (1.319, 0.615), (0.353, 1.647), (0, 1.265)),
      ((1.834, 0.264), (2.306, 0.767), (1.232, 1.685), (0.882, 1.305)),
      ((2.706, 0.603), (3.177, 1.083), (1.983, 1.903), (1.633, 1.547)),
    ),
  ),
)
// A single row is shorter when it shares the box with a battery.
#let _short-row = (
  depth: 0.269,
  quads: (((1.959, 0.1), (3.172, 1.164), (0.954, 2.011), (0, 1.149)),),
)

// Half the width of a mast, and the gap around a part in front of another.
#let _mast = 0.065
#let _gap = 0.1

// ── Parts ────────────────────────────────────────────────────────────

#let _lerp(a, b, t) = a.zip(b).map(((a, b)) => a + t * (b - a))

#let _shape(points, fill, stroke: none) = cetz.draw.line(
  ..points,
  close: true,
  fill: fill,
  stroke: stroke,
)

#let _turbine((x, hub, blade, foot), fill, mask) = {
  cetz.draw.rect((x - _mast, foot), (x + _mast, hub), fill: fill, stroke: none)
  for a in (90deg, 210deg, 330deg) {
    let (c, s) = (calc.cos(a) * blade, calc.sin(a) * blade)
    let outline = (
      (0, -0.045),
      (1, -0.02),
      (1, 0.03),
      (0.27, 0.14),
      (0, 0.045),
    )
    _shape(
      outline.map(((u, v)) => (x + u * c - v * s, hub + u * s + v * c)),
      fill,
    )
  }
  cetz.draw.circle((x, hub), radius: 0.175, fill: mask, stroke: none)
  cetz.draw.circle((x, hub), radius: 0.125, fill: fill, stroke: none)
}

/// A joint of width `w` between two panels, from `p` on an edge with direction
/// `dp` to `q` on an edge with direction `dq`. Its ends follow those edges.
#let _joint(p, dp, q, dq, w, fill) = {
  let axis = cetz.vector.sub(q, p)
  let along(d) = {
    let sine = calc.abs(axis.at(0) * d.at(1) - axis.at(1) * d.at(0))
    cetz.vector.scale(d, w / 2 * cetz.vector.len(axis) / sine)
  }
  let (a, b) = (along(dp), along(dq))
  let (add, sub) = (cetz.vector.add, cetz.vector.sub)
  _shape((sub(p, a), add(p, a), add(q, b), sub(q, b)), fill)
}

/// One row: `count` panels along it, `high` (1 or 2) up the slope.
#let _solar-row((a, b, c, d), depth, count, high, fill, mask) = {
  // The post under the raised near edge.
  let (x, y) = _lerp(a, b, 0.75)
  cetz.draw.rect(
    (x - 0.135, a.at(1) - 0.04),
    (x - 0.025, y),
    fill: fill,
    stroke: none,
  )
  _shape((a, b, c, d), fill)

  let w = if high == 1 { 0.055 } else { 0.038 }
  let (low, top) = (cetz.vector.sub(d, a), cetz.vector.sub(c, b))
  for i in range(1, count) {
    // Equal panels, seen in perspective.
    let z = i / count
    let t = z * (1 + depth) / (1 + z * depth)
    _joint(_lerp(a, d, t), low, _lerp(b, c, t), top, w, mask)
  }
  if high == 2 {
    let (near, far) = (cetz.vector.sub(b, a), cetz.vector.sub(c, d))
    _joint(_lerp(a, b, 0.5), near, _lerp(d, c, 0.5), far, w, mask)
  }
}

/// Where a mast at `x` can end unseen: inside the rearmost row at that place.
#let _foot-behind(quads, x) = {
  let foot = 1.3
  for (a, b, c, d) in quads {
    let (near, far) = (_lerp(a, b, 0.5), _lerp(d, c, 0.5))
    let t = (x - near.at(0)) / (far.at(0) - near.at(0))
    if t < 1 {
      let edge = _lerp(a, b, (x - a.at(0)) / (b.at(0) - a.at(0)))
      foot = calc.max(_lerp(near, far, t).at(1), edge.at(1) + 0.05)
    }
  }
  foot
}

#let _battery((k, x, y), fill, mask, halo) = {
  let box(a, b, fill, ..style) = cetz.draw.rect(
    (x + k * a.at(0), y + k * a.at(1)),
    (x + k * b.at(0), y + k * b.at(1)),
    fill: fill,
    stroke: none,
    ..style,
  )
  box((0, 0.05), (1.1, 1.75), mask, stroke: halo)
  box((0.33, 1.7), (0.77, 1.95), mask, stroke: halo)
  box((0.33, 1.7), (0.77, 1.95), fill)
  box((0, 0.05), (1.1, 1.765), fill, radius: 0.065 * k)
  box((0.13, 0.18), (0.97, 1.635), mask)
  for bar in (0.3, 0.76, 1.22) { box((0.25, bar), (0.85, bar + 0.29), fill) }
}

/// Energy park: wind, solar and battery in any combination.
///
/// Anchors: `in`, `out`, `center`, and the edges and corners of the box.
///
/// - name (str): CeTZ group name.
/// - pos-in, pos-out (coordinates): one position (centred) or two
///   (inline with leads, oriented along in→out).
/// - wind (int): number of turbines, 0 to 3.
/// - solar (int): rows of solar panels, 0 to 3.
/// - battery (bool): show a battery.
/// - panels (int): panels up the slope of each solar row, 1 or 2.
/// - size (float): side of the square.
/// - box (bool): draw the box around the pictogram.
/// - wind-fill, solar-fill, battery-fill (color): colour of each part;
///   `auto` follows the stroke paint.
/// - stroke: box outline.
/// - fill: box fill. Gaps between the parts take this colour too, or white
///   without a fill.
/// - label: standard label dict (default side `"south"`).
/// -> content
#let energy-park(name, ..args) = symbol(
  "energy-park",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let (wind, solar, battery, panels) = (
      style.wind,
      style.solar,
      style.battery,
      style.panels,
    )
    let check(key, allowed) = assert(
      style.at(key) in allowed,
      message: "energy-park(): "
        + key
        + " must be "
        + allowed.map(repr).join(", ", last: " or ")
        + ", got "
        + repr(style.at(key)),
    )
    check("wind", (0, 1, 2, 3))
    check("solar", (0, 1, 2, 3))
    check("battery", (true, false))
    check("panels", (1, 2))
    let present = (
      if wind > 0 { "wind" },
      if solar > 0 { "solar" },
      if battery { "battery" },
    ).filter(x => x != none)
    assert(
      present.len() > 0,
      message: "energy-park(): set at least one of wind, solar and battery",
    )

    let h = style.size / 2
    let paint(fill) = or-auto(fill, solid-paint(style.stroke))
    let mask = if style.fill == none { white } else { style.fill }

    inline-leads(ctx, positions, h)
    if style.box {
      cetz.draw.rect((-h, -h), (h, h), stroke: style.stroke, fill: style.fill)
    }

    cetz.draw.group({
      // From here on in units of the 4 x 4 grid.
      let unit = style.size / 4 * if style.box { 0.86 } else { 1 }
      cetz.draw.scale(unit)
      cetz.draw.translate((-2, -2))
      let halo = (
        paint: mask,
        thickness: 2
          * _gap
          * unit
          * ctx.length
          * normalise-scale(style.scale).x,
        join: "round",
      )

      let layout = _layouts.at(present.join("-"))
      let rows = if solar == 1 and battery {
        _short-row
      } else if solar > 0 {
        _rows.at(solar - 1)
      }
      let quads = if solar > 0 {
        let (k, x0, y0) = layout.field
        rows.quads.map(q => q.map(((x, y)) => (x0 + k * x, y0 + k * y)))
      }

      if wind > 0 {
        for t in layout.turbines.at(wind - 1) {
          let t = if solar > 0 {
            (..t, _foot-behind(quads, t.at(0)))
          } else {
            t
          }
          _turbine(t, paint(style.wind-fill), mask)
        }
      }
      if solar > 0 {
        // Chosen so that every panel is clearly taller than wide.
        let count = if solar == 1 and battery { (3, 5) } else { (4, 8) }
        for q in quads { _shape(q, mask, stroke: halo) }
        for q in quads {
          _solar-row(
            q,
            rows.depth,
            count.at(panels - 1),
            panels,
            paint(style.solar-fill),
            mask,
          )
        }
      }
      if battery {
        let place = layout.batteries.at(calc.max(wind, 1) - 1)
        _battery(place, paint(style.battery-fill), mask, halo)
      }
    })
    compass-anchors(h, h, corners: true)
  },
)
