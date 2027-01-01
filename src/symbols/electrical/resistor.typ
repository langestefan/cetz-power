// Resistor — IEC rectangular form (the convention used in European
// power-system single-line diagrams). The IEEE zigzag is sometimes
// preferred in North American schematics but the rectangle is the
// dominant style in SLDs, so we ship the rectangle as the default.
//
// Default form is the symmetric two-pole textbook resistor: a lead
// from `in` up to the bottom edge of the rectangle, the body, then a
// matching upper lead ending at `out`. Pass `lead-out: 0` to suppress
// the upper lead and the `out` anchor (single-pole / shunt form).

#import "/src/deps.typ": cetz
#import "/src/symbols/electrical/axial.typ": axial-symbol

/// Resistor — IEC rectangle with a lead at each end.
///
/// Default orientation: `in` at the bottom, `out` at the top. Pass
/// `angle:` to rotate (`-90deg` lays it flat with leads horizontal).
///
/// Anchors: `in` (= `default`, = `south`), `out` (top of the upper
/// lead — present only when `lead-out > 0`), `north` (top of the
/// upper lead, or the top edge of the body if `lead-out: 0`), `east`
/// and `west` (right / left edges at body midpoint), `center` (centre
/// of the body).
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): connection point — the `in` anchor lands here.
/// - width (float): width of the rectangle (style override).
/// - length (float): length of the rectangle along the lead axis.
/// - lead-in (float): length of the lead from `in` up to the body.
/// - lead-out (float): length of the lead above the body. Default
///   non-zero (symmetric two-pole). Set to `0` for the single-pole
///   / shunt form.
/// - stroke: stroke for both leads and the body outline.
/// - fill: body fill (default `none`).
/// - label: standard label dict.
/// - angle (angle): rotation around the connection point.
/// -> content
#let resistor(name, ..args) = axial-symbol(
  "resistor",
  name,
  args,
  length: style => style.length,
  sides: style => (east: style.width / 2, west: -style.width / 2),
  draw: (y, style) => cetz.draw.rect(
    (-style.width / 2, y),
    (style.width / 2, y + style.length),
    stroke: style.stroke,
    fill: style.fill,
  ),
)
