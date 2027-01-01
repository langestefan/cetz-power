// Fuse — overcurrent protection device. Drawn as a rectangle with a
// straight wire passing through it (the IEC convention). Two-node
// placement only — the fuse always spans between two endpoints.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors, inline-leads

/// Fuse. Two-node: pass `in` and `out` and the body sits at the
/// midpoint with leads to the two endpoints.
///
/// Anchors: `in`, `out` (the two endpoints), `center`, `north`,
/// `south`.
///
/// - name (str): CeTZ group name.
/// - pos-in, pos-out (coordinates): the two endpoints.
/// - length (float): length of the rectangular body along the lead axis.
/// - width (float): width of the body perpendicular to the leads.
/// - stroke: standard style override.
/// - fill: body fill (default `none`).
/// - label: standard label dict.
/// -> content
#let fuse(name, ..args) = symbol(
  "fuse",
  name,
  ..args,
  nodes: 2,
  label-dir: 90deg,
  draw: (ctx, positions, style) => {
    let (hl, hw, s) = (style.length / 2, style.width / 2, style.stroke)
    inline-leads(ctx, positions, hl)
    cetz.draw.rect((-hl, -hw), (hl, hw), stroke: s, fill: style.fill)
    // The conductor through the body.
    cetz.draw.line((-hl, 0), (hl, 0), stroke: s)
    compass-anchors(hl, hw)
  },
)
