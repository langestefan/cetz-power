// Battery — the IEC cell symbol: a long thin line (positive plate)
// over a short one (negative plate), optionally repeated for a
// multi-cell stack. The single-line-diagram shorthand for BESS units
// and DC auxiliaries.

#import "/src/deps.typ": cetz
#import "/src/symbols/electrical/axial.typ": axial-symbol

/// Battery — IEC cell(s). Default form is the symmetric two-pole
/// battery: a lead from `in` up to the bottom (negative, short) plate,
/// `cells` long/short plate pairs, then a matching upper lead ending
/// at `out`. Pass `lead-out: 0` for a single-lead form (no top lead,
/// `out` lands on the top plate).
///
/// Default orientation: `in` at the bottom (negative terminal), `out`
/// at the top (positive terminal); plates lie horizontally. Rotate
/// with `angle:` (`-90deg` lays it horizontal, `in` left).
///
/// Anchors: `in` (= `default`, = `south`, the negative terminal),
/// `out` / `north` (the positive terminal), `east` / `west` (long-
/// plate ends at mid-height), `center`.
///
/// - name (str): CeTZ group name.
/// - pos (coordinate): connection point — the `in` anchor lands here.
/// - cells (int): number of cell pairs. Default `1`; `2` draws the
///   common double-cell form.
/// - long-width (float): width of the long (positive) plate.
/// - short-width (float): width of the short (negative) plate.
/// - gap (float): vertical distance between the plates of one cell.
/// - cell-gap (float): vertical distance between consecutive cells.
/// - lead-in / lead-out (float): lead lengths below / above the stack.
/// - stroke: stroke for leads and plates.
/// - label: standard label dict.
/// - angle (angle): rotation around the connection point.
/// -> content
#let battery(name, ..args) = axial-symbol(
  "battery",
  name,
  args,
  length: style => {
    assert(
      type(style.cells) == int and style.cells >= 1,
      message: "battery cells must be an integer >= 1, got "
        + repr(style.cells),
    )
    style.cells * style.gap + (style.cells - 1) * style.cell-gap
  },
  sides: style => (east: style.long-width / 2, west: -style.long-width / 2),
  draw: (y, style) => {
    let (lw, sw, s) = (style.long-width, style.short-width, style.stroke)
    for i in range(style.cells) {
      // Negative (short) plate below the positive (long) one.
      let lo = y + i * (style.gap + style.cell-gap)
      let hi = lo + style.gap
      cetz.draw.line((-sw / 2, lo), (sw / 2, lo), stroke: s)
      cetz.draw.line((-lw / 2, hi), (lw / 2, hi), stroke: s)
      if i + 1 < style.cells {
        cetz.draw.line((0, hi), (0, hi + style.cell-gap), stroke: s)
      }
    }
  },
)
