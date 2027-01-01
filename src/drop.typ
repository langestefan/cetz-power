// Base for "drop" symbols: one-terminal devices that hang off a tap point
// by a lead (load, pv-panel, factory, ev-charger).

#import "deps.typ": cetz
#import "core.typ": symbol
#import "utils.typ": resolve-style, take

/// Work out which way a drop hangs from its surroundings.
/// Returns the named arguments (`angle:`, and `elbow:` when the lead must
/// bend) for the plain call.
#let _orientation(ctx, tap, on, towards, side, elbow) = {
  if towards != none {
    let (_, t, target) = cetz.coordinate.resolve(ctx, tap, towards)
    // The tip points along local -y, hence the quarter turn.
    return (angle: cetz.vector.angle2(t, target) + 90deg)
  }
  let (_, a, b) = cetz.coordinate.resolve(ctx, on + ".start", on + ".end")
  let (dx, dy, ..) = cetz.vector.sub(b, a)
  let vertical = calc.abs(dy) > calc.abs(dx)
  let sides = if vertical { ("east", "west") } else { ("south", "north") }
  assert(
    side == auto or side in sides,
    message: "side must be \""
      + sides.join("\" or \"")
      + "\" on a "
      + (if vertical { "vertical" } else { "horizontal" })
      + " bus, got "
      + repr(side),
  )
  if vertical {
    // Design rule 8: leave a vertical bar perpendicular, then turn down.
    (angle: 0deg, elbow: if side == "west" { -elbow } else { elbow })
  } else {
    (angle: if side == "north" { 180deg } else { 0deg })
  }
}

/// Like `symbol()`, for a device on a lead. Handles the arguments every drop
/// shares and draws the lead; the symbol only draws its body.
///
/// Shared arguments: `lead:` (length), `elbow:` (sideways step before the lead
/// turns down), and the context-aware placement `on: "<bus>"` (with `side:`)
/// or `towards: <coordinate>`.
///
/// - draw (function): `(ctx, top, style) => …` with `top` the lead's end,
///   i.e. the point the body hangs from.
#let drop-symbol(family, name, args, draw: none) = {
  let positions = args.pos()
  let (own, overrides) = take(
    args.named(),
    (elbow: none, on: none, towards: none, side: auto),
  )
  let (elbow, on, towards, side) = own
  let fail(msg) = assert(false, message: family + "(): " + msg)

  let place(elbow, overrides) = symbol(
    family,
    name,
    ..positions,
    ..overrides,
    label-dir: -90deg,
    draw: (ctx, positions, style) => {
      let top = (elbow, -style.lead)
      if elbow != 0 {
        cetz.draw.line((0, 0), (elbow, 0), top, stroke: style.stroke)
      } else if style.lead > 0 {
        cetz.draw.line((0, 0), top, stroke: style.stroke)
      }
      draw(ctx, top, style)
      // Registered last: the connection point is the symbol's north.
      for a in ("default", "in", "north") { cetz.draw.anchor(a, (0, 0)) }
    },
  )

  if on == none and towards == none {
    if side != auto { fail("`side:` requires `on:`") }
    return place(if elbow == none { 0 } else { elbow }, overrides)
  }
  if on != none and towards != none {
    fail("pass `on:` or `towards:`, not both")
  }
  if positions.len() != 1 { fail("`on:`/`towards:` need exactly one position") }
  if "angle" in overrides { fail("`angle:` conflicts with `on:`/`towards:`") }
  cetz.draw.get-ctx(ctx => {
    let bend = if elbow != none {
      calc.abs(elbow)
    } else {
      resolve-style(ctx, family, (:)).elbow
    }
    let o = _orientation(ctx, positions.first(), on, towards, side, bend)
    place(
      o.at("elbow", default: if elbow == none { 0 } else { elbow }),
      overrides + (angle: o.angle),
    )
  })
}
