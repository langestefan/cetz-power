// Two-winding transformer — drawn as two overlapping circles along the
// connection line. Naturally a two-node element: give it the `in` and
// `out` coordinates and it orients itself along that line, drawing leads
// from each endpoint to the corresponding circle.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": inline-leads, oltc-arrow
#import "/src/utils.typ": or-auto
#import "/src/symbols/grid/winding-mark.typ": vector-marks, winding-spacing

/// Two-winding transformer. Place with two positions (in and out) or one
/// position plus `angle:`.
///
/// The two windings can be styled independently — `primary-stroke` /
/// `primary-fill` apply to the LEFT (in-side) circle and its lead;
/// `secondary-stroke` / `secondary-fill` apply to the RIGHT (out-side)
/// circle and its lead. Both default to the unified `stroke` / `fill`,
/// so callers that don't care about per-winding colouring see the
/// previous behaviour.
///
/// - name (str): CeTZ group name
/// - radius (float): radius of each circle (style override)
/// - distance (float): centre-to-centre distance between the two circles
/// - stroke / fill: stroke and fill applied to BOTH circles (and both
///   leads when `primary-stroke` / `secondary-stroke` aren't set).
/// - primary-stroke / primary-fill: per-side override for the left
///   (in-side) winding. Defaults to `stroke` / `fill`.
/// - secondary-stroke / secondary-fill: per-side override for the right
///   (out-side) winding. Defaults to `stroke` / `fill`.
/// - vector (array | none): winding marks drawn inside the circles —
///   the conventional in-circle vector-group notation. Two entries,
///   (in-side, out-side), each `"delta"`, `"wye"`, `"zigzag"` or
///   `none`, e.g. `vector: ("delta", "wye")` for a Dy transformer.
///   Marks stay upright regardless of the symbol's rotation.
/// - vector-size (float): glyph reach as a fraction of the circle
///   radius. vector-stroke: glyph stroke (`auto` follows each
///   winding's stroke).
/// - oltc (bool): `true` draws the on-load tap-changer arrow — a thin
///   diagonal arrow through both circles, from below the primary side
///   to above the secondary side.
/// - oltc-stroke: stroke for the OLTC arrow (default thinner than the
///   winding stroke).
/// - label: optional label
/// -> content
#let transformer(name, ..args) = symbol(
  "transformer",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let r = style.radius
    let d = winding-spacing(style)
    let ps = or-auto(style.primary-stroke, style.stroke)
    let ss = or-auto(style.secondary-stroke, style.stroke)
    let windings = (
      ((-d / 2, 0), ps, or-auto(style.primary-fill, style.fill)),
      ((d / 2, 0), ss, or-auto(style.secondary-fill, style.fill)),
    )
    let edge = d / 2 + r

    // Each lead takes its winding's stroke, so `primary-stroke: red` gives a
    // red circle on a red lead.
    inline-leads(ctx, positions, edge, stroke: ps, out-stroke: ss)
    // Fills first, so the second circle's fill can't hide the first's outline.
    for (c, _, fill) in windings {
      cetz.draw.circle(c, radius: r, stroke: none, fill: fill)
    }
    for (c, stroke, _) in windings {
      cetz.draw.circle(c, radius: r, stroke: stroke, fill: none)
    }
    vector-marks(ctx, style, windings)
    if style.oltc { oltc-arrow(edge * 1.02, r * 1.55, style.oltc-stroke) }

    for a in ("primary", "west") { cetz.draw.anchor(a, (-edge, 0)) }
    for a in ("secondary", "east") { cetz.draw.anchor(a, (edge, 0)) }
    if positions.len() == 1 {
      cetz.draw.anchor("in", (-edge, 0))
      cetz.draw.anchor("out", (edge, 0))
    }
    for a in ("center", "default") { cetz.draw.anchor(a, (0, 0)) }
    // Slightly outside the circles, so labels clear them.
    cetz.draw.anchor("north", (0, r + 0.05))
    cetz.draw.anchor("south", (0, -r - 0.05))
  },
)
