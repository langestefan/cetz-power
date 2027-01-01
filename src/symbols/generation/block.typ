// Device block — a labelled rectangular box for the "black box"
// elements of a network diagram: wind plants, batteries, PV parks,
// controllers, or any device whose internals are out of scope. The
// box carries optional content centred inside it (the device name)
// and is wired up through its compass anchors.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors, inline-leads

/// Device block. One-node: pass a single position and the box centres
/// on it — wire it up via the compass anchors. Two-node: pass `in` and
/// `out` and the body sits at the midpoint with leads to the two
/// endpoints, oriented along in→out.
///
/// Anchors: `in`, `out` (the two endpoints), `center`, `north`,
/// `south`, `east`, `west` (edge midpoints), plus the four corners
/// (`north-west`, `north-east`, `south-west`, `south-east`).
///
/// - name (str): CeTZ group name.
/// - pos-in, pos-out (coordinates): the two endpoints (or one point).
/// - body (content): content drawn centred inside the box (the device
///   name, e.g. `[wind]`). Default `none` — an empty box.
/// - body-size (length): font size for `body`. Default `8pt`.
/// - width, height (float): box dimensions.
/// - radius (float): radius of the corners.
/// - stroke: box outline.
/// - fill: box fill — the conventional way to colour-code devices.
/// - label: standard label dict (default side `"south"`) for a
///   caption *outside* the box.
/// -> content
#let block(name, ..args) = symbol(
  "block",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let (hw, hh) = (style.width / 2, style.height / 2)
    inline-leads(ctx, positions, hw)
    cetz.draw.rect(
      (-hw, -hh),
      (hw, hh),
      stroke: style.stroke,
      fill: style.fill,
      radius: style.radius,
    )
    if style.body != none {
      cetz.draw.content((0, 0), text(size: style.body-size, style.body))
    }
    compass-anchors(hw, hh, corners: true)
  },
)
