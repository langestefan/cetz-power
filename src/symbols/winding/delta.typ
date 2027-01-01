// Delta winding (Δ / D / d) — equilateral triangle with the three phase
// terminals at its vertices. Default orientation matches IEC clock 0:
// V at the top vertex, U bottom-left, W bottom-right. Use `angle:` to
// rotate for other clock numbers (`angle: -clock * 30deg`).

#import "/src/deps.typ": cetz
#import "/src/symbols/winding/terminals.typ": winding-symbol

/// Delta winding configuration.
///
/// Anchors: `u`, `v`, `w` (the three triangle vertices, suitable as
/// wire endpoints), `mid-uv`, `mid-vw`, `mid-wu` (midpoints of each
/// side — handy for placing a component on a side, e.g.
/// `currentsource(name, "d.u", "d.v")` runs along the U-V side and
/// `mid-uv` names its centre point), plus `center`, `north`,
/// `south`, `east`, `west`, and the standard `in` / `out` aliases.
///
/// The three vertex labels follow the `terminals` style key (default
/// `("U", "V", "W")`). Pass `terminals: ("u", "v", "w")` for a
/// secondary winding.
///
/// Pass `body: false` to skip drawing the triangle outline and the
/// per-vertex labels — the anchors are still exposed, so the symbol
/// becomes a placement scaffold for components you draw on the sides
/// (current sources between vertices, for instance).
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): centre of the triangle.
/// - size (float): circumradius — distance from centre to each vertex.
/// - terminals (array): three label strings/contents in (U, V, W) order.
/// - body (bool): draw the triangle outline and vertex labels (default
///   `true`). Set to `false` to keep only the anchors.
/// - stroke / fill: passed straight to the triangle outline.
/// - angle (angle): rotation around the centre.
/// - label (content | dict | none): outer caption.
/// -> content
#let delta(name, ..args) = winding-symbol(
  name,
  args,
  glyph: (p, style) => cetz.draw.line(
    p.u.at,
    p.v.at,
    p.w.at,
    close: true,
    stroke: style.stroke,
    fill: style.fill,
  ),
  mids: (p, style) => {
    let mid(a, b) = cetz.vector.lerp(a.at, b.at, 0.5)
    (
      "mid-uv": mid(p.u, p.v),
      "mid-vw": mid(p.v, p.w),
      "mid-wu": mid(p.w, p.u),
    )
  },
)
