// Diode — equilateral triangle pointing in the conventional current
// direction (from anode to cathode), with a perpendicular cathode bar
// at the tip. Default form has both leads (`in` at the anode, `out`
// at the cathode beyond the bar). Pass `lead-out: 0` to suppress the
// upper lead and the `out` anchor.

#import "/src/deps.typ": cetz
#import "/src/utils.typ": or-auto
#import "/src/symbols/electrical/axial.typ": axial-symbol

/// Diode — anode-to-cathode triangle with a cathode bar.
///
/// Default orientation: `in` at the bottom (anode side), `out` at the
/// top (cathode side); current flows upward from `in` to `out`. Pass
/// `angle:` to rotate (`180deg` flips the diode so current flows
/// downward, `-90deg` lays it flat with current flowing right).
///
/// Anchors: `in` (= `default`, = `south`) at the anode, `out` (top of
/// the upper lead — present only when `lead-out > 0`), `north` (top
/// of the upper lead, or the cathode bar if `lead-out: 0`), `east`
/// and `west` (right / left ends of the triangle base, at the anode
/// side), `center` (centre of the triangle).
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): connection point — the `in` anchor lands here.
/// - width (float): width of the triangle's base.
/// - height (float): height of the triangle from base to tip.
/// - bar-width (float): width of the cathode bar (defaults to `width`).
/// - lead-in (float): length of the lead from `in` up to the triangle base.
/// - lead-out (float): length of the lead from the cathode bar to `out`.
///   Default non-zero (symmetric two-pole). Set to `0` to suppress.
/// - stroke: stroke for leads, triangle outline, and bar.
/// - fill: triangle fill (default `none`; pass `black` for the filled form).
/// - label: standard label dict.
/// - angle (angle): rotation around the connection point.
/// -> content
#let diode(name, ..args) = axial-symbol(
  "diode",
  name,
  args,
  length: style => style.height,
  // East/west sit on the triangle's base corners.
  sides: style => (east: style.width / 2, west: -style.width / 2, at: 0),
  draw: (y, style) => {
    let (hw, tip) = (style.width / 2, y + style.height)
    let hb = or-auto(style.bar-width, style.width) / 2
    cetz.draw.line(
      (-hw, y),
      (hw, y),
      (0, tip),
      close: true,
      stroke: style.stroke,
      fill: style.fill,
    )
    cetz.draw.line((-hb, tip), (hb, tip), stroke: style.stroke)
  },
)
