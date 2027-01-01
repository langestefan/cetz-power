// DALI-style metering unit: a current clamp around a line, a voltage
// transformer on a tap, and the meter box below.

#import "/src/deps.typ": cetz
#import "/src/coords.typ": shift
#import "/src/symbols/grid/transformer.typ": transformer
#import "/src/symbols/grid/wire.typ": wire
#import "/src/utils.typ": or-auto, resolve-style

/// Draw a metering unit hanging from a horizontal line.
///
/// Top to bottom: line, `lead`, transformer, `tail`, box. The clamp sits
/// around the line, which the caller draws.
///
/// - name (str): names the box; the clamp is `<name>-ct`, the transformer
///   `<name>-vt`. Caption them with `note("<name>-ct.west", [I])`.
/// - pos (coordinate): point on the line midway between the two taps.
/// - width (float): distance between the current and the voltage tap.
/// - lead, tail (float): gap above and below the transformer.
/// - box-width (float | auto): `auto` is `width + 0.6`.
/// - box-height (float): box height.
/// - clamp-radius (float): radius of the clamp.
/// - tx (dictionary): style of the transformer, e.g. `(radius: 0.2)`.
/// - body (content): text in the box.
/// - stroke (stroke): folds over the wire stroke.
/// - fill (color | none): box fill.
/// -> content
#let dali(
  name,
  pos,
  width: 0.9,
  lead: 0.35,
  tail: 0.4,
  box-width: auto,
  box-height: 0.7,
  clamp-radius: 0.14,
  tx: (:),
  body: [DALI],
  stroke: auto,
  fill: none,
) = cetz.draw.get-ctx(ctx => {
  let s = resolve-style(ctx, "wire", (stroke: stroke)).stroke
  let tx = (radius: 0.16, distance: 0.18, stroke: s) + tx
  let hw = width / 2
  let bw = or-auto(box-width, width + 0.6) / 2
  let p(x, y) = shift(pos, x: x, y: -y)
  let tx-end = lead + tx.distance + 2 * tx.radius
  let top = tx-end + tail

  // Current: the clamp, and its secondary down to the box.
  cetz.draw.circle(
    p(-hw, 0),
    radius: clamp-radius,
    stroke: s,
    name: name + "-ct",
  )
  wire(p(-hw, clamp-radius), p(-hw, top), stroke: s)

  // Voltage: tap, transformer, box.
  wire(p(hw, 0), p(hw, lead), stroke: s)
  transformer(name + "-vt", p(hw, lead), p(hw, tx-end), ..tx)
  wire(p(hw, tx-end), p(hw, top), stroke: s)

  cetz.draw.rect(
    p(-bw, top),
    p(bw, top + box-height),
    stroke: s,
    fill: fill,
    name: name,
  )
  cetz.draw.content(p(0, top + box-height / 2), body)
})
