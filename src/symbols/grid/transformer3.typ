// Three-winding transformer — the conventional trefoil of three
// mutually-overlapping circles. Unlike the two-winding `transformer`
// (which is a two-node element that orients itself along its in→out
// line), a three-winding transformer has THREE terminals, so it is a
// one-node symbol: place it at a point and rotate with `angle:`.
//
// Default orientation is "vertex-left": the primary (HV) circle sits on
// the left and the two secondaries are stacked on the right — upper
// (LV) and lower (TV) — so the symbol drops straight into a left→right
// feed that splits into two branches (e.g. the stator + rotor paths of
// a doubly-fed induction generator).

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/utils.typ": or-auto
#import "/src/symbols/grid/winding-mark.typ": vector-marks, winding-spacing

/// Three-winding transformer (trefoil of three overlapping circles).
///
/// A one-node symbol: place with a single position plus optional
/// `angle:`. The three circle centres form an equilateral triangle
/// whose centroid is the symbol origin; `distance` is the centre-to-
/// centre spacing (triangle side) and `radius` the circle radius.
///
/// Terminal anchors sit where each winding's wire exits its circle:
///
///   * `hv` / `primary` / `in` — left circle (high voltage)
///   * `lv` / `secondary`      — upper-right circle
///   * `tv` / `tertiary`       — lower-right circle
///
/// plus `center`, `north`, `south`, `east`, `west`.
///
/// By default each terminal exits its circle radially from the centroid
/// (HV at 180°, LV at 60°, TV at −60°). Control where the connection
/// points land with the per-terminal `hv-angle` / `lv-angle` / `tv-angle`
/// exit directions, and push them further out (with a drawn lead stub)
/// via `lead`. Both are backward-compatible: the defaults reproduce the
/// flush-on-the-circle terminals.
///
/// Each winding can be styled independently — `primary-stroke` /
/// `primary-fill`, `secondary-stroke` / `secondary-fill`, and
/// `tertiary-stroke` / `tertiary-fill` — all defaulting to the unified
/// `stroke` / `fill`. A lead stub picks up its winding's stroke.
///
/// - name (str): CeTZ group name.
/// - radius (float): radius of each circle (style override).
/// - distance (float): centre-to-centre spacing of the circles.
/// - lead (float): length of the lead stub drawn from each circle edge
///   to its terminal anchor. `0` (default) keeps the anchor on the edge.
/// - vector (array | none): winding marks drawn inside the circles —
///   three entries (hv, lv, tv), each `"delta"`, `"wye"`, `"zigzag"`
///   or `none`, e.g. `vector: ("delta", "wye", "wye")`. Marks stay
///   upright regardless of `angle:`. vector-size / vector-stroke as
///   on `transformer`.
/// - hv-angle / lv-angle / tv-angle (angle): direction in which each
///   terminal exits its circle, measured CCW from +x. Defaults
///   `180deg` / `60deg` / `-60deg`.
/// - stroke / fill: applied to ALL three circles unless overridden
///   per winding.
/// - primary-stroke / primary-fill: override for the HV (left) circle.
/// - secondary-stroke / secondary-fill: override for the LV (upper) circle.
/// - tertiary-stroke / tertiary-fill: override for the TV (lower) circle.
/// - label: optional label.
/// - angle (angle): rotation about the placement point.
/// -> content
#let transformer3(name, ..args) = symbol(
  "transformer3",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let r = style.radius
    let d = winding-spacing(style)
    // Circle centres: an equilateral triangle around the origin with one
    // vertex pointing left.
    let R = d / calc.sqrt(3)
    let windings = (
      (key: "primary", alias: "hv", c: (-R, 0)),
      (key: "secondary", alias: "lv", c: (R / 2, d / 2)),
      (key: "tertiary", alias: "tv", c: (R / 2, -d / 2)),
    ).map(w => {
      let a = style.at(w.alias + "-angle")
      let out(dist) = (
        w.c.at(0) + dist * calc.cos(a),
        w.c.at(1) + dist * calc.sin(a),
      )
      (
        w
          + (
            stroke: or-auto(style.at(w.key + "-stroke"), style.stroke),
            fill: or-auto(style.at(w.key + "-fill"), style.fill),
            edge: out(r),
            terminal: out(r + style.lead),
          )
      )
    })

    // Fills first, so no circle's fill can hide another's outline.
    for w in windings {
      cetz.draw.circle(w.c, radius: r, stroke: none, fill: w.fill)
    }
    for w in windings {
      cetz.draw.circle(w.c, radius: r, stroke: w.stroke, fill: none)
    }
    vector-marks(ctx, style, windings.map(w => (w.c, w.stroke, w.fill)))
    for w in windings {
      if style.lead > 0 {
        cetz.draw.line(w.edge, w.terminal, stroke: w.stroke)
      }
      cetz.draw.anchor(w.key, w.terminal)
      cetz.draw.anchor(w.alias, w.terminal)
    }

    // `in` aliases the HV terminal; there is no single `out`.
    let hv = windings.first().terminal
    cetz.draw.anchor("in", hv)
    cetz.draw.anchor("west", hv)
    cetz.draw.anchor("east", (R / 2 + r, 0))
    cetz.draw.anchor("north", (0, d / 2 + r + 0.05))
    cetz.draw.anchor("south", (0, -d / 2 - r - 0.05))
    for a in ("center", "default") { cetz.draw.anchor(a, (0, 0)) }
  },
)
