// Voltage transformer (VT / PT) — instrument transformer for voltage
// measurement. IEC one-line convention: a small two-winding
// transformer (two overlapping circles) hanging off a tap on the
// measured conductor.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors

/// Voltage transformer. One-node: the tap point is `in` (the origin);
/// a short lead runs down to the primary circle and the secondary
/// circle overlaps below it — the whole symbol hangs below the tap.
/// Rotate with `angle:` (`180deg` points it upward).
///
/// Anchors: `in` / `north` (the tap), `out` / `south` (bottom of the
/// secondary circle — wire the measurement drop from here), `center`
/// (between the circles), `east`, `west`.
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): tap point on the measured conductor.
/// - radius (float): circle radius.
/// - distance (float): centre-to-centre spacing of the two circles.
/// - lead (float): stub from the tap down to the primary circle.
/// - stroke / fill: standard style overrides.
/// - label: standard label dict.
/// - angle (angle): rotation around the tap point.
/// -> content
#let vt(name, ..args) = symbol(
  "vt",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let (r, d, lead, s) = (
      style.radius,
      style.distance,
      style.lead,
      style.stroke,
    )
    let c1 = -(lead + r) // primary circle centre
    let c2 = c1 - d // secondary circle centre
    if lead > 0 { cetz.draw.line((0, 0), (0, -lead), stroke: s) }
    for y in (c1, c2) {
      cetz.draw.circle((0, y), radius: r, stroke: s, fill: style.fill)
    }
    compass-anchors(r, d / 2 + r, at: (0, (c1 + c2) / 2))
    for a in ("default", "in", "north") { cetz.draw.anchor(a, (0, 0)) }
    cetz.draw.anchor("out", (0, c2 - r))
  },
)
