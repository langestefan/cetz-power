// Photovoltaic panel — a rectangle with a small downward-pointing
// triangle inside the top, indicating a (DC) source flowing out of the
// connection point at the top of the rectangle.
//
// Single-terminal: connect at the `in` anchor at the top of the panel.
// Use `elbow:` to route the lead as an L-shape (across, then down).

#import "/src/deps.typ": cetz
#import "/src/drop.typ": drop-symbol
#import "/src/shapes.typ": compass-anchors

/// Solar / photovoltaic panel.
///
/// - name (str): CeTZ group name
/// - size (float): panel width
/// - aspect (float): height-to-width ratio of the panel rectangle
/// - lead (float): stub from connection point to the top of the panel
/// - elbow (float): if non-zero, route the lead as an L-shape — step
///   horizontally by `elbow` units, then drop down to the panel
/// -> content
#let pv-panel(name, ..args) = drop-symbol(
  "pv-panel",
  name,
  args,
  draw: (ctx, top, style) => {
    let (x, y) = top
    let (hw, h, s) = (style.size / 2, style.size * style.aspect, style.stroke)
    let (left, right) = ((x - hw, y), (x + hw, y))
    let apex = (x, y - h * style.triangle-height)
    cetz.draw.rect((x - hw, y - h), right, stroke: s, fill: style.fill)
    if style.triangle-fill != none {
      cetz.draw.line(
        left,
        right,
        apex,
        close: true,
        stroke: none,
        fill: style.triangle-fill,
      )
    }
    // Only the two diagonals: the panel's top edge is the triangle's base,
    // and stroking it twice would make the corner joins stick out.
    cetz.draw.line(left, apex, stroke: s)
    cetz.draw.line(right, apex, stroke: s)
    compass-anchors(hw, h / 2, at: (x, y - h / 2))
  },
)
