// Base for the two-lead passives (capacitor, resistor, inductor, diode,
// battery). With one position they grow along local +y from `in`, a lead on
// either side of the body; with two, the leads fill the distance.

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/utils.typ": take

/// Like `symbol()`, for a body between two leads.
///
/// Handles `lead:` (shorthand for both `lead-in` and `lead-out`), draws the
/// leads and registers the anchors. `out`/`north` sit at the far end, also in
/// the single-pole form (`lead-out: 0`), so chained wiring always works.
///
/// - length (function): `style => float`, the body's extent along +y.
/// - draw (function): `(y, style) => …` draws the body upward from `y`.
/// - sides (function): `style => (east:, west:)` x-positions, plus an optional
///   `at:` fraction of the body height (default: halfway).
#let axial-symbol(family, name, args, length: none, draw: none, sides: none) = {
  let (own, overrides) = take(args.named(), (lead: none))
  if own.lead != none {
    overrides = ("lead-in": own.lead, "lead-out": own.lead) + overrides
  }

  let render(ctx, positions, style) = {
    let (li, lo) = (style.lead-in, style.lead-out)
    let len = length(style)
    let two = positions.len() == 2
    if two {
      // Lay local +y along the run, with the body's +x side up.
      let span = cetz.vector.dist(..positions)
      li = calc.max(0, (span - len) / 2)
      lo = li
      cetz.draw.rotate(-90deg)
      cetz.draw.scale(x: -1)
      cetz.draw.translate((0, -li - len / 2))
    }
    let top = li + len
    if li > 0 { cetz.draw.line((0, 0), (0, li), stroke: style.stroke) }
    draw(li, style)
    if lo > 0 { cetz.draw.line((0, top), (0, top + lo), stroke: style.stroke) }

    let s = sides(style)
    let side-y = li + s.at("at", default: 0.5) * len
    if two {
      // Like every symbol with two positions: `east` is at the out end.
      cetz.draw.anchor("west", (0, 0))
      cetz.draw.anchor("east", (0, top + lo))
      cetz.draw.anchor("north", (s.east, side-y))
      cetz.draw.anchor("south", (s.west, side-y))
      cetz.draw.anchor("center", (0, li + len / 2))
      return
    }
    for a in ("default", "in", "south") { cetz.draw.anchor(a, (0, 0)) }
    for a in ("out", "north") {
      cetz.draw.anchor(a, (0, top + calc.max(lo, 0)))
    }
    cetz.draw.anchor("center", (0, li + len / 2))
    cetz.draw.anchor("east", (s.east, side-y))
    cetz.draw.anchor("west", (s.west, side-y))
  }

  symbol(
    family,
    name,
    ..args.pos(),
    ..overrides,
    label-dir: 0deg,
    draw: render,
  )
}
