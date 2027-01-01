// Protection relay — the function box of a protection scheme, carrying
// the ANSI device number or IEC function code ("50/51", "87T", "21",
// "U<", …). Drawn as a rectangle (IEC style, default) or a circle
// (ANSI style). Wire its input from a CT/VT secondary and its trip
// command to a breaker with a dashed arrow (`flow-arrow`).

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": circle-anchors, compass-anchors

/// Protection relay (function box).
///
/// Positional: `relay(name, pos)` or `relay(name, pos, code)`. A named
/// `code:` argument (if given) takes precedence. The code stays
/// upright under rotation.
///
/// Anchors: `center`, edge midpoints (`north`, `south`, `east`,
/// `west`) plus the four corners (box kind) or the 45° circle points
/// (circle kind) — all safe as wire endpoints for measurement inputs
/// and trip outputs.
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): where to place the symbol.
/// - code (str | content | none): function code drawn inside —
///   `"50/51"`, `[87T]`, `[U<]`, ….
/// - kind (str): `"box"` (IEC rectangle, default) or `"circle"`
///   (ANSI device circle).
/// - width, height (float): box dimensions (box kind).
/// - radius (float): circle radius (circle kind).
/// - stroke: outline stroke.
/// - fill: body fill.
/// - code-size (length): font size for string codes.
/// - label: external label (standard label dict).
/// - angle (angle): rotation.
/// -> content
#let relay(name, pos, ..args) = {
  let (positional, named) = (args.pos(), args.named())
  assert(
    positional.len() <= 1,
    message: "relay() takes a position and an optional code",
  )
  let code = named.at("code", default: positional.at(0, default: none))
  if "code" in named { let _ = named.remove("code") }

  let draw(ctx, positions, style) = {
    let s = (stroke: style.stroke, fill: style.fill)
    if style.kind == "circle" {
      cetz.draw.circle((0, 0), radius: style.radius, ..s)
      circle-anchors(style.radius)
    } else if style.kind == "box" {
      let (hw, hh) = (style.width / 2, style.height / 2)
      cetz.draw.rect((-hw, -hh), (hw, hh), ..s)
      compass-anchors(hw, hh, corners: true)
    } else {
      assert(
        false,
        message: "relay kind must be \"box\" or \"circle\", got "
          + repr(style.kind),
      )
    }
    if code != none {
      cetz.draw.content((0, 0), text(size: style.code-size, code))
    }
  }

  symbol("relay", name, pos, ..named, draw: draw)
}
