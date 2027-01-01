// Wye / star winding (Y / y) — three straight arms from a common
// neutral point to the phase terminals. Default orientation matches
// IEC clock 0: V at the top, U bottom-left, W bottom-right.

#import "/src/deps.typ": cetz
#import "/src/symbols/winding/terminals.typ": polar, winding-symbol

/// Wye (star) winding configuration.
///
/// Anchors: `u`, `v`, `w` (the three terminal endpoints), `mid-u`,
/// `mid-v`, `mid-w` (midpoint of each arm — handy for dropping a
/// component on an arm, e.g. `currentsource(name, "y.neutral",
/// "y.mid-v")`), `neutral` (the common centre), plus `center`,
/// `north`, `south`, `east`, `west` and the standard `in` / `out`
/// aliases.
///
/// Pass `body: false` to skip drawing the three arm lines and the
/// per-terminal labels — anchors are still exposed, so the symbol
/// becomes a placement scaffold for components you draw yourself
/// (current sources radiating from the neutral, for instance).
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): centre / neutral point.
/// - size (float): arm length.
/// - terminals (array): three label strings/contents in (U, V, W) order.
/// - body (bool): draw the arm geometry and terminal labels (default
///   `true`). Set to `false` to keep only the anchors.
/// - stroke: stroke for the three arms.
/// - angle (angle): rotation around the centre.
/// - label (content | dict | none): outer caption.
/// -> content
#let wye(name, ..args) = winding-symbol(
  name,
  args,
  glyph: (p, style) => {
    for (at, ..) in p.values() {
      cetz.draw.line((0, 0), at, stroke: style.stroke)
    }
  },
  mids: (p, style) => {
    (neutral: (0, 0))
    for (k, (dir, ..)) in p { (("mid-" + k): polar(dir, style.size / 2)) }
  },
)
