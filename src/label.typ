// The one label form of the package, shared by symbols, wires, links, notes,
// flow arrows and areas:
//
//     label: [text]
//     label: (content: [text], side: "east", distance: 0.2, …)
//
// Keys (defaults cascade from `styles.typ`):
//   content   what to show
//   side      compass direction (world frame), or `auto` for the free side
//   distance  gap between the labelled thing and the text
//   size      font size
//   align     alignment of multi-line text: `left`, `center`, `right`, `auto`
//   upright   turn the text to read along a vertical run; `auto` turns it
//             whenever it sits east or west
//   at        where along a wire the label sits, e.g. `30%`

#import "deps.typ": cetz
#import "layout.typ": compass-of-angle, compass-opposites, perp-of, upright
#import "utils.typ": check-keys

#let label-keys = (
  "content",
  "side",
  "distance",
  "size",
  "align",
  "upright",
  "at",
)

/// Overlay a `label:` argument on the resolved defaults.
/// Returns `none` when there is nothing to draw.
#let resolve-label(label, defaults) = {
  let own = if type(label) == dictionary { label } else { (content: label) }
  check-keys("label", own, label-keys)
  let l = defaults + own
  assert(
    l.side == auto or l.side in compass-opposites,
    message: "label side must be a compass direction such as \"north\" or "
      + "\"south-east\", got "
      + repr(l.side)
      + ". To label a named anchor, use note(\"<name>.<anchor>\", …)",
  )
  if l.at("content", default: none) != none { l }
}

/// Draw a resolved label on `side` of `pos`.
#let put-label(pos, side, l) = {
  let body = if l.align == auto {
    l.content
  } else {
    std.align(l.align, l.content)
  }
  if l.upright == true or l.upright == auto { body = upright(body, side) }
  cetz.draw.content(
    pos,
    anchor: compass-opposites.at(side),
    padding: l.distance,
    text(size: l.size, body),
  )
}

/// Draw a resolved label beside the polyline through the resolved points
/// `pts`: on its longest leg, by default on the perpendicular (north of a
/// horizontal leg, east of a vertical one).
#let put-segment-label(pts, l) = {
  let legs = pts.windows(2)
  let (a, b) = legs.sorted(key: ((a, b)) => -cetz.vector.dist(a, b)).first()
  let side = if l.side != auto {
    l.side
  } else {
    compass-of-angle(perp-of(cetz.vector.angle2(a, b)))
  }
  put-label(cetz.vector.lerp(a, b, float(l.at)), side, l)
}
