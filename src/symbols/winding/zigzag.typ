// Zigzag winding (Z / z) — each of the three arms has a single
// perpendicular kink halfway along its length, giving the
// "broken Y" shape used for interconnected-star transformer
// secondaries. Default orientation matches IEC clock 0.

#import "/src/deps.typ": cetz
#import "/src/symbols/winding/terminals.typ": polar, winding-symbol

/// Zigzag winding configuration.
///
/// Anchors: `u`, `v`, `w` (the three terminal endpoints), `mid-u`,
/// `mid-v`, `mid-w` (the kink point on each arm), `neutral` (the
/// common centre), plus the standard cardinals and `in`/`out`.
///
/// Pass `body: false` to skip drawing the three kinked arms and the
/// per-terminal labels — anchors are still exposed so the symbol can
/// act as a placement scaffold.
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): centre / neutral point.
/// - size (float): radial reach from centre to each terminal.
/// - zigzag-kink (float): fraction along the arm (0..1) where the
///   kink sits. Default 0.5 (mid-arm).
/// - zigzag-offset (float): lateral offset of the kink, as a fraction
///   of `size`. Sign of the offset determines which way the kink jogs;
///   the same sense is used for all three arms so the rotational
///   handedness stays consistent.
/// - terminals (array): three label strings/contents in (U, V, W) order.
/// - body (bool): draw the arm geometry and terminal labels (default
///   `true`). Set to `false` to keep only the anchors.
/// - stroke: stroke for the three arms.
/// - angle (angle): rotation around the centre.
/// - label (content | dict | none): outer caption.
/// -> content
#let zigzag(name, ..args) = {
  // The kink: partway along the arm, offset sideways (CCW).
  let kink(dir, style) = cetz.vector.add(
    polar(dir, style.zigzag-kink * style.size),
    polar(dir + 90deg, style.zigzag-offset * style.size),
  )
  winding-symbol(
    name,
    args,
    glyph: (p, style) => {
      for (at, dir) in p.values() {
        cetz.draw.line((0, 0), kink(dir, style), at, stroke: style.stroke)
      }
    },
    mids: (p, style) => {
      (neutral: (0, 0))
      for (k, (dir, ..)) in p { (("mid-" + k): kink(dir, style)) }
    },
  )
}
