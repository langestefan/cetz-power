// Building blocks shared by the symbols' `draw` closures.
//
// Everything here works in the symbol's LOCAL frame: origin at the symbol,
// local +x along in→out for a two-node symbol.

#import "deps.typ": cetz
#import "utils.typ": resolve-style

/// The paint of a stroke, for filling glyph parts in the outline colour.
/// -> color | gradient | tiling
#let solid-paint(s) = {
  let paint = std.stroke(s).paint
  if paint == auto { black } else { paint }
}

/// Register `center` plus the four compass anchors of a body with
/// half-width `hw` and half-height `hh`, and optionally its corners.
///
/// - at (array): the body's centre in the local frame.
/// - corners (bool): also register `north-east` … `south-west`.
#let compass-anchors(hw, hh, at: (0, 0), corners: false) = {
  let (x, y) = at
  cetz.draw.anchor("center", (x, y))
  cetz.draw.anchor("north", (x, y + hh))
  cetz.draw.anchor("south", (x, y - hh))
  cetz.draw.anchor("east", (x + hw, y))
  cetz.draw.anchor("west", (x - hw, y))
  if corners {
    cetz.draw.anchor("north-east", (x + hw, y + hh))
    cetz.draw.anchor("north-west", (x - hw, y + hh))
    cetz.draw.anchor("south-east", (x + hw, y - hh))
    cetz.draw.anchor("south-west", (x - hw, y - hh))
  }
}

/// Like `compass-anchors`, with all eight points ON a circle of radius `r`.
#let circle-anchors(r) = {
  compass-anchors(r, r)
  let d = r / calc.sqrt(2)
  cetz.draw.anchor("north-east", (d, d))
  cetz.draw.anchor("north-west", (-d, d))
  cetz.draw.anchor("south-east", (d, -d))
  cetz.draw.anchor("south-west", (-d, -d))
}

/// Draw the leads of an inline (two-node) symbol: from each endpoint to the
/// edge of its body. Draws nothing for a one-node symbol, or where the body
/// already reaches the endpoint.
///
/// - before (float): distance from the origin to the body edge on the in side.
/// - after (float | auto): same on the out side; `auto` = `before`.
/// - stroke (stroke | auto): `auto` = the active wire stroke.
/// - out-stroke (stroke | auto): out-side stroke; `auto` = `stroke`.
#let inline-leads(
  ctx,
  positions,
  before,
  after: auto,
  stroke: auto,
  out-stroke: auto,
) = {
  if positions.len() == 2 {
    let half = cetz.vector.dist(..positions) / 2
    let after = if after == auto { before } else { after }
    let s = if stroke == auto {
      resolve-style(ctx, "wire", (:)).stroke
    } else {
      stroke
    }
    if before == 0 and after == 0 {
      cetz.draw.line((-half, 0), (half, 0), stroke: s)
    } else {
      if half > before { cetz.draw.line((-half, 0), (-before, 0), stroke: s) }
      if half > after {
        cetz.draw.line((after, 0), (half, 0), stroke: if out-stroke == auto {
          s
        } else {
          out-stroke
        })
      }
    }
  }
}

/// Points of one sine period, `width` wide, centred on `at`.
/// -> array
#let sine-points(width, amplitude, at: (0, 0), samples: 32) = range(
  samples + 1,
).map(i => {
  let t = i / samples
  (
    at.at(0) - width / 2 + width * t,
    at.at(1) + amplitude * calc.sin(2 * calc.pi * t),
  )
})

/// The on-load tap-changer arrow: a thin diagonal through the winding
/// circles, from (-x, -y) to (x, y).
#let oltc-arrow(x, y, stroke) = cetz.draw.line(
  (-x, -y),
  (x, y),
  stroke: stroke,
  mark: (end: ">", fill: solid-paint(stroke), scale: 0.5),
)
