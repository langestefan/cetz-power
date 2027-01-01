// Capacitor — two parallel plates with a lead at each end.
//
// Default form is the symmetric two-pole textbook capacitor: a lead
// from `in` up to the bottom plate, the two plates, then a matching
// upper lead ending at `out`. This is the natural shape for inline /
// series-capacitor wiring and what readers expect when they see a
// capacitor symbol on its own.
//
// Single-line / one-line diagrams sometimes draw a *shunt* cap without
// a return-to-ground wire — pass `lead-out: 0` to suppress the upper
// lead and the `out` anchor.

#import "/src/deps.typ": cetz
#import "/src/utils.typ": or-auto
#import "/src/symbols/electrical/axial.typ": axial-symbol

/// Capacitor — two parallel plates with a lead at each end (the
/// default symmetric form). Pass `lead-out: 0` for a single-lead shunt
/// cap (no top lead, no `out` anchor).
///
/// Default orientation: `in` is at the bottom and `out` is at the top
/// (when present); the plates lie horizontally between them. Pass
/// `angle:` to rotate (`180deg` flips the symbol upside-down, `-90deg`
/// makes it horizontal with the lead extending right and plates
/// vertical).
///
/// Anchors: `in` (= `default`, = `south`), `out` (top of the upper
/// lead — present only when `lead-out > 0`), `north` (top of the upper
/// lead if `lead-out > 0`, else the top plate), `east` and `west`
/// (right / left plate ends), `center` (between the plates).
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): connection point — the `in` anchor lands here.
/// - plate-width (float): width of each plate (style override).
/// - plate-gap (float): distance between the two plates.
/// - lead-in (float): length of the lead from `in` up to the bottom plate.
/// - lead-out (float): length of the lead above the top plate. Default
///   is non-zero (symmetric two-pole cap, `out` anchor exposed). Set
///   to `0` to suppress the upper lead and the `out` anchor — the
///   shunt / single-line form.
/// - stroke: stroke for both leads and plates (style override).
/// - plate-stroke: separate stroke override for the plates (defaults to
///   `stroke`). Useful when you want thicker plates than the lead.
/// - label: standard label dict.
/// - angle (angle): rotation around the connection point.
/// -> content
#let capacitor(name, ..args) = axial-symbol(
  "capacitor",
  name,
  args,
  length: style => style.plate-gap,
  sides: style => (east: style.plate-width / 2, west: -style.plate-width / 2),
  draw: (y, style) => {
    let hw = style.plate-width / 2
    let stroke = or-auto(style.plate-stroke, style.stroke)
    for y in (y, y + style.plate-gap) {
      cetz.draw.line((-hw, y), (hw, y), stroke: stroke)
    }
  },
)
