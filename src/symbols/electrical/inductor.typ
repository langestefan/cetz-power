// Inductor — the IEEE/American "looped" form: a series of semicircular
// bumps along the lead axis. The European IEC rectangle form would
// look identical to the resistor symbol on its own, so we ship the
// looped form by default — it's unambiguous in single-line diagrams.
//
// Default form is the symmetric two-pole textbook inductor: a lead
// from `in`, four bumps, then a matching upper lead ending at `out`.
// Pass `lead-out: 0` for the single-pole / shunt form.

#import "/src/deps.typ": cetz
#import "/src/symbols/electrical/axial.typ": axial-symbol

/// Inductor — a chain of semicircular bumps with a lead at each end.
///
/// Default orientation: `in` at the bottom, `out` at the top, bumps
/// stacked along the centerline bulging out to the right (positive x
/// in the local frame). Pass `angle:` to rotate.
///
/// Anchors: `in` (= `default`, = `south`), `out` (top of the upper
/// lead — present only when `lead-out > 0`), `north` (top of the
/// upper lead, or the top of the bumps if `lead-out: 0`), `east` and
/// `west` (sides at the midpoint of the bump column), `center`
/// (midpoint of the bump column on the centerline).
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): connection point — the `in` anchor lands here.
/// - bumps (int): number of semicircular bumps (default `4`).
/// - bump-radius (float): radius of each bump.
/// - lead-in (float): length of the lead from `in` up to the first bump.
/// - lead-out (float): length of the lead after the last bump. Default
///   non-zero (symmetric two-pole). Set to `0` for the single-pole
///   / shunt form.
/// - stroke: stroke for both leads and the bumps.
/// - label: standard label dict.
/// - angle (angle): rotation around the connection point.
/// -> content
#let inductor(name, ..args) = axial-symbol(
  "inductor",
  name,
  args,
  length: style => style.bumps * 2 * style.bump-radius,
  // The bumps bulge to +x only.
  sides: style => (east: style.bump-radius, west: 0),
  draw: (y, style) => {
    let r = style.bump-radius
    for i in range(style.bumps) {
      cetz.draw.arc(
        (0, y + i * 2 * r),
        start: -90deg,
        stop: 90deg,
        radius: r,
        stroke: style.stroke,
        anchor: "start",
      )
    }
  },
)
