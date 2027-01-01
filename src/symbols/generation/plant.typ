// Generation plant — wind / PV / BESS pictograms, alone or side by side
// in one enclosure. `kind:` names the technology mix ("wind", "pv-bess",
// "wind-pv-bess", …; concatenated forms like "windpvbess" also parse) and
// `variant:` numbers the enclosure, so the catalog reads wind-1, pv-2,
// windpvbess-1, … :
//
//   1 — enclosure with one compartment per technology (default)
//   2 — plain enclosure, icons in a row
//   3 — bare icons, no enclosure
//   4 — composite: all technologies overlapping in a single square
//       (turbine left, panel at its foot, upright battery behind)
//   5 — composite, mirrored arrangement (turbine right, panel top-left,
//       battery bottom-left)
//
// Each technology token can carry its own icon-style number ("pv2",
// "wind2", …) for alternative pictograms (variants 1–3; the composite
// variants use fixed arrangements):
//
//   wind1 — single three-blade turbine        wind2 — park (two turbines)
//   wind3 — park (small, large, medium — the large one spans the box)
//   pv1   — outline panel with cell grid      pv2   — filled panel, white grid
//   pv3   — park (two overlapping panels)
//   bess1 — IEC battery plates                bess2 — charged-battery outline
//
// One-node: box centred on the position (wire via compass anchors).
// Two-node: body at the midpoint with leads to the endpoints, oriented
// along in→out (same convention as `block`).

#import "/src/deps.typ": cetz
#import "/src/core.typ": symbol
#import "/src/shapes.typ": compass-anchors, inline-leads, solid-paint

// Icon styles per technology: `wind2` is style 2 of `wind`.
#let _icon-styles = (wind: 3, pv: 3, bess: 2)

/// Parse `"wind2-pv"` into `((tech: "wind", style: 2), (tech: "pv", style: 1))`.
#let _parse-kind(kind) = {
  let fail(why) = assert(false, message: "plant(): kind " + repr(kind) + why)
  let parts = kind
    .split("-")
    .map(part => {
      let m = part.match(regex("^(wind|pv|bess)(\\d*)$"))
      if m == none {
        fail(
          ": cannot read "
            + repr(part)
            + " (expected wind, pv or bess, optionally numbered, joined by \"-\")",
        )
      }
      let (tech, n) = m.captures
      let style = if n == "" { 1 } else { int(n) }
      if style not in range(1, _icon-styles.at(tech) + 1) {
        fail(
          ": " + tech + " has icon styles 1 to " + str(_icon-styles.at(tech)),
        )
      }
      (tech: tech, style: style)
    })
  if parts.map(p => p.tech).dedup().len() != parts.len() {
    fail(" repeats a technology")
  }
  parts
}

// ── Pictogram primitives ─────────────────────────────────────────────
// Cell icons are drawn inside a square of side `s` centred at (cx, 0);
// the parametric primitives below also serve the composite variants.

// One three-blade turbine: mast bottom at (x, base), total height h.
#let _turbine(x, base, h, stroke, fill) = {
  let hub = (x, base + 0.65 * h)
  cetz.draw.line((x, base), hub, stroke: stroke)
  for a in (90deg, 210deg, 330deg) {
    cetz.draw.line(
      hub,
      (x + 0.35 * h * calc.cos(a), base + 0.65 * h + 0.35 * h * calc.sin(a)),
      stroke: stroke,
    )
  }
  cetz.draw.circle(hub, radius: 0.05 * h, stroke: none, fill: fill)
}

// Tilted panel (sheared parallelogram) with a 3 x 2 cell grid, centred
// at (cx, cy), side `s`. `body-fill` paints the panel; `grid-stroke`
// draws the cell lines (white on a filled panel).
#let _panel(cx, cy, s, stroke, body-fill, grid-stroke) = {
  let sh = 0.11 * s // half the horizontal shear between top and bottom edge
  let ew = 0.36 * s // half edge width
  let hh = 0.36 * s // half height
  let bl = (cx + sh - ew, cy - hh)
  let br = (cx + sh + ew, cy - hh)
  let tl = (cx - sh - ew, cy + hh)
  let tr = (cx - sh + ew, cy + hh)
  let lerp(a, b, f) = (
    a.at(0) * (1 - f) + b.at(0) * f,
    a.at(1) * (1 - f) + b.at(1) * f,
  )
  cetz.draw.line(bl, br, tr, tl, close: true, stroke: stroke, fill: body-fill)
  for f in (1 / 3, 2 / 3) {
    cetz.draw.line(lerp(bl, br, f), lerp(tl, tr, f), stroke: grid-stroke)
  }
  cetz.draw.line(lerp(bl, tl, 0.5), lerp(br, tr, 0.5), stroke: grid-stroke)
}

// Charged-battery outline centred at (cx, cy): body, terminal nub, two
// filled bars. `w` is the total extent along the battery axis (nub
// included), `h` across it; `vertical: true` stands it upright.
#let _battery(cx, cy, w, h, stroke, fill, vertical: false) = {
  let nub = 0.12 * w
  let bar = 0.22 * w // filled-bar width along the axis
  let gap = 0.08 * w
  let inset = 0.09 * w
  let a0 = cx - 0.5 * w // axis start (left / bottom)
  if not vertical {
    cetz.draw.rect(
      (a0, cy - 0.5 * h),
      (a0 + w - nub, cy + 0.5 * h),
      stroke: stroke,
    )
    cetz.draw.rect(
      (a0 + w - nub, cy - 0.2 * h),
      (a0 + w, cy + 0.2 * h),
      stroke: stroke,
      fill: fill,
    )
    for i in (0, 1) {
      let x = a0 + inset + i * (bar + gap)
      cetz.draw.rect(
        (x, cy - 0.32 * h),
        (x + bar, cy + 0.32 * h),
        stroke: none,
        fill: fill,
      )
    }
  } else {
    let b0 = cy - 0.5 * w
    cetz.draw.rect(
      (cx - 0.5 * h, b0),
      (cx + 0.5 * h, b0 + w - nub),
      stroke: stroke,
    )
    cetz.draw.rect(
      (cx - 0.2 * h, b0 + w - nub),
      (cx + 0.2 * h, b0 + w),
      stroke: stroke,
      fill: fill,
    )
    for i in (0, 1) {
      let y = b0 + inset + i * (bar + gap)
      cetz.draw.rect(
        (cx - 0.32 * h, y),
        (cx + 0.32 * h, y + bar),
        stroke: none,
        fill: fill,
      )
    }
  }
}

// ── Cell icons (variants 1–3) ────────────────────────────────────────

// `full` is the full cell extent — wind3's large turbine spans it.
#let _icon-wind(cx, s, full, style, stroke, fill) = {
  if style == 1 {
    _turbine(cx, -0.5 * s, s, stroke, fill)
  } else if style == 2 {
    // Park: full-size turbine in front, smaller one behind to the right.
    _turbine(cx - 0.16 * s, -0.5 * s, 0.95 * s, stroke, fill)
    _turbine(cx + 0.28 * s, -0.5 * s, 0.62 * s, stroke, fill)
  } else {
    // Larger park: small left, medium right, and a large turbine in the
    // centre spanning the box height (minus a tiny gap at the top).
    // Overlap is intentional.
    let b = -0.48 * full
    _turbine(cx - 0.33 * full, b, 0.42 * full, stroke, fill)
    _turbine(cx + 0.31 * full, b, 0.62 * full, stroke, fill)
    _turbine(cx, b, 0.92 * full, stroke, fill)
  }
}

#let _icon-pv(cx, s, style, st, fill, mask-fill) = {
  let thickness = stroke(st).thickness
  if thickness == auto { thickness = 0.8pt }
  if style == 1 {
    _panel(cx, 0, s, st, none, st)
  } else if style == 2 {
    // Dark cells, white grid lines.
    _panel(cx, 0, s, st, fill, thickness + white)
  } else {
    // Park: smaller panel behind, masked full panel in front.
    _panel(cx + 0.22 * s, 0.14 * s, 0.72 * s, st, none, st)
    _panel(cx - 0.12 * s, -0.1 * s, 0.85 * s, st, mask-fill, st)
  }
}

#let _icon-bess(cx, s, style, stroke, fill) = {
  if style == 1 {
    // IEC cell: long (positive) plate, short (negative) plate, leads.
    cetz.draw.line(
      (cx - 0.09 * s, -0.30 * s),
      (cx - 0.09 * s, 0.30 * s),
      stroke: stroke,
    )
    cetz.draw.line(
      (cx + 0.09 * s, -0.14 * s),
      (cx + 0.09 * s, 0.14 * s),
      stroke: stroke,
    )
    cetz.draw.line((cx - 0.45 * s, 0), (cx - 0.09 * s, 0), stroke: stroke)
    cetz.draw.line((cx + 0.09 * s, 0), (cx + 0.45 * s, 0), stroke: stroke)
  } else {
    _battery(cx, 0, 0.85 * s, 0.48 * s, stroke, fill)
  }
}

// ── Composite variants (4 / 5): everything in one square ────────────
// `c` is the square side. The pictograms overlap deliberately — the
// goal is a well-filled square, not separated icons. Panels are drawn
// last with a masking fill so they sit visually in front.
#let _composite(techs, variant, c, st, fill, mask) = {
  let w = "wind" in techs
  let p = "pv" in techs
  let b = "bess" in techs
  let n = techs.len()

  if n == 1 {
    // Single technology: one large pictogram filling the square.
    if w { _turbine(0, -0.47 * c, 0.94 * c, st, fill) }
    if p { _panel(0, 0, 0.95 * c, st, none, st) }
    if b { _battery(0, 0, 0.8 * c, 0.45 * c, st, fill) }
  } else if variant == 4 {
    // Turbine left (full height), upright battery right (behind),
    // panel at the turbine's foot (in front).
    if w and b {
      _battery(0.3 * c, 0.0 * c, 0.58 * c, 0.26 * c, st, fill, vertical: true)
    }
    if b and not w {
      _battery(0.28 * c, 0.04 * c, 0.62 * c, 0.3 * c, st, fill, vertical: true)
    }
    if w { _turbine(-0.2 * c, -0.47 * c, 0.94 * c, st, fill) }
    if p and w and b { _panel(0.02 * c, -0.27 * c, 0.55 * c, st, mask, st) }
    if p and w and not b { _panel(0.16 * c, -0.26 * c, 0.62 * c, st, mask, st) }
    if p and b and not w { _panel(-0.1 * c, -0.2 * c, 0.68 * c, st, mask, st) }
  } else {
    // Mirrored: turbine right (full height), panel top-left, battery
    // bottom-left (lying flat).
    if w { _turbine(0.2 * c, -0.47 * c, 0.94 * c, st, fill) }
    if b and w { _battery(-0.19 * c, -0.33 * c, 0.5 * c, 0.26 * c, st, fill) }
    if b and not w {
      _battery(0.16 * c, -0.3 * c, 0.55 * c, 0.28 * c, st, fill)
    }
    if p and w { _panel(-0.22 * c, 0.16 * c, 0.5 * c, st, mask, st) }
    if p and not w { _panel(-0.14 * c, 0.14 * c, 0.6 * c, st, mask, st) }
  }
}

/// Generation plant (wind / PV / BESS, in any combination).
///
/// Anchors: `in`, `out`, `center`, compass edges and corners (of the
/// enclosure, or the icon row's bounding box for the bare variant), plus
/// one south-edge anchor per technology cell named after its token
/// (`wind`, `pv`, `bess` — without the icon-style number) — handy for
/// hanging notes or extra leads.
///
/// - name (str): CeTZ group name.
/// - pos-in, pos-out (coordinates): one position (centred) or two
///   (inline with leads, oriented along in→out).
/// - kind (str): technology mix, e.g. `"wind"`, `"pv-bess"`,
///   `"wind-pv-bess"` (or concatenated: `"windpvbess"`). Icon order
///   follows the token order. A token may carry an icon-style number:
///   `wind2` / `wind3` (park, two / three turbines), `pv2` (filled
///   panel), `pv3` (panel park), `bess2` (charged-battery outline).
/// - variant (int): 1 = compartment box, 2 = plain box, 3 = bare icons,
///   4 / 5 = single-square composites (overlapping arrangements).
/// - cell (float): width of one technology cell (and the composite square).
/// - height (float): enclosure height.
/// - icon-scale (float): icon size as a fraction of the cell (variants 1–3).
/// - stroke: enclosure outline. icon-stroke / icon-fill (default `auto`)
///   follow it unless overridden.
/// - fill: enclosure fill.
/// - label: standard label dict (default anchor `"south"`).
/// -> content
#let plant(name, ..args) = symbol(
  "plant",
  name,
  ..args,
  draw: (ctx, positions, style) => {
    let (cell, s, variant) = (style.cell, style.stroke, style.variant)
    let techs = _parse-kind(style.kind)
    let n = techs.len()
    assert(
      variant in range(1, 6),
      message: "plant(): variant must be 1..5, got " + repr(variant),
    )
    // Variants 4 and 5 overlap all technologies in one square.
    let composite = variant >= 4
    let hw = (if composite { 1 } else { n }) * cell / 2
    let hh = style.height / 2

    let icon-stroke = if style.icon-stroke == auto {
      s
    } else {
      style.icon-stroke
    }
    let icon-fill = if style.icon-fill == auto {
      solid-paint(s)
    } else {
      style.icon-fill
    }
    // Overlapping icons hide what is behind them.
    let mask = if style.fill == none { white } else { style.fill }

    inline-leads(ctx, positions, hw)
    if variant != 3 {
      cetz.draw.rect((-hw, -hh), (hw, hh), stroke: s, fill: style.fill)
    }
    if variant == 1 {
      for i in range(1, n) {
        let x = -hw + i * cell
        cetz.draw.line((x, -hh), (x, hh), stroke: s)
      }
    }

    let full = calc.min(cell, style.height)
    if composite {
      let names = techs.map(t => t.tech)
      _composite(names, variant, full, icon-stroke, icon-fill, mask)
    } else {
      let size = full * style.icon-scale
      for (i, t) in techs.enumerate() {
        let x = -hw + (i + 0.5) * cell
        if t.tech == "wind" {
          _icon-wind(x, size, full, t.style, icon-stroke, icon-fill)
        } else if t.tech == "pv" {
          _icon-pv(x, size, t.style, icon-stroke, icon-fill, mask)
        } else {
          _icon-bess(x, size, t.style, icon-stroke, icon-fill)
        }
      }
    }

    compass-anchors(hw, hh, corners: true)
    // One south-edge anchor per technology.
    for (i, t) in techs.enumerate() {
      cetz.draw.anchor(t.tech, (-hw + (i + 0.5) * 2 * hw / n, -hh))
    }
  },
)
