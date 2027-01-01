// Load — filled downward arrow, the standard "generic load" symbol on a bus.

#import "/src/deps.typ": cetz
#import "/src/drop.typ": drop-symbol
#import "/src/shapes.typ": compass-anchors
#import "/src/utils.typ": or-auto, solid-paint

/// Generic load — filled arrow pointing away from the connection point.
///
/// By default the arrow points south (so, dangling below the connection).
/// Rotate with `angle:` to make it point elsewhere.
///
/// - name (str): CeTZ group name
/// - size (float): arrow length
/// - lead (float): length of the stub wire from the connection point to the arrow's base
/// - elbow (float): if non-zero, route the lead as an L-shape — stepping
///   horizontally by `elbow` units and then dropping down to the arrow
/// -> content
#let load(name, ..args) = drop-symbol(
  "load",
  name,
  args,
  draw: (ctx, top, style) => {
    let (x, y) = top
    let h = style.size / 2
    let tip = (x, y - style.size)
    cetz.draw.line(
      (x - h, y),
      (x + h, y),
      tip,
      close: true,
      stroke: style.stroke,
      fill: or-auto(style.fill, solid-paint(style.stroke)),
    )
    compass-anchors(h, h, at: (x, y - h))
    cetz.draw.anchor("tip", tip)
  },
)
