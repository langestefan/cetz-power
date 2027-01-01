// Rotating-machine / source / meter — a stroked circle with an optional
// character inside. Single-line convention: circled V = voltage source,
// A = asynchronous machine, G = generator, M = motor, W = wattmeter, etc.
// The letter is just content, so you can pass anything ($\Phi$, "DG", …).

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": circle-anchors

/// Machine symbol (circle with optional inner content).
///
/// Anchors: `center`, `north`, `south`, `east`, `west` (cardinal edges
/// on the circle), plus `north-east`, `south-east`, `south-west`,
/// `north-west` (the 45° diagonal points). All eight sit on the circle
/// and are safe as wire endpoints or label attachment points.
///
/// Positional: `machine(name, pos)` or `machine(name, pos, letter)`.
/// A named `letter:` argument (if given) takes precedence.
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): where to place the symbol.
/// - letter (str | content | none): content drawn inside the circle —
///   a string like `"V"`, math content like `[$Phi$]`, or any content.
/// - radius (float): circle radius (style override).
/// - stroke: stroke override.
/// - fill: fill override (default none).
/// - letter-size (length): font size for string letters.
/// - label: external label (standard label dict).
/// - angle (angle): rotation.
/// -> content
#let machine(name, pos, ..args) = {
  let (positional, named) = (args.pos(), args.named())
  assert(
    positional.len() <= 1,
    message: "machine() takes a position and an optional letter",
  )
  let letter = named.at("letter", default: positional.at(0, default: none))
  if "letter" in named { let _ = named.remove("letter") }

  let draw(ctx, positions, style) = {
    let r = style.radius
    cetz.draw.circle((0, 0), radius: r, stroke: style.stroke, fill: style.fill)
    if letter != none {
      cetz.draw.content((0, 0), if type(letter) == str {
        text(size: style.letter-size, letter)
      } else {
        letter
      })
    }
    circle-anchors(r)
  }

  symbol("machine", name, pos, ..named, draw: draw)
}
