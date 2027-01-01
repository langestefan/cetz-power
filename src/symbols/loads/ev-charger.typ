// EV charger — electric-vehicle charging pictogram: a charging pedestal
// (column with a lightning bolt, connector holster and base plinth), a
// side-view car, or both with the charging cable looping between them.
// `kind:` picks the composition; the default box gives the same device-
// box look as `factory` / `plant` / `block`.
//
// Single-terminal: the lead drops from the connection point onto the
// box top (or, bare, onto the pedestal top / car roof). Use `elbow:`
// to route the lead as an L-shape.

#import "/src/deps.typ": cetz
#import "/src/drop.typ": drop-symbol
#import "/src/shapes.typ": compass-anchors
#import "/src/utils.typ": solid-paint

/// Side view of a car, nose left: `length` long, standing on `(x, y)` (its
/// front-bottom corner at ground level). Digitised from the reference
/// pictogram: X is a fraction of the length, Y a fraction of the rocker→roof
/// height above the rocker line (one wheel radius above ground).
#let _car(x, y, h, style, plug: false) = {
  let s = (stroke: style.stroke, fill: style.fill)
  let length = 1.6 * h
  let wheel = 0.13 * h
  let rocker = y + wheel
  let X(f) = x + f * length
  let Y(f) = rocker + f * 0.48 * h
  let (w1, w2) = (X(0.185), X(0.77)) // wheel centres
  let arch = wheel + 0.045 * h
  // One continuous closed outline — bumper, hood, windshield,
  // roof/fastback, trunk, and a rocker line whose wheel arches are
  // arcs of the same path, so every segment connects exactly.
  let body() = {
    cetz.draw.line(
      (X(0.03), Y(0.0)), // front-bottom corner
      (X(0.005), Y(0.06)),
      (X(0.0), Y(0.20)),
      (X(0.0), Y(0.38)), // bumper face
    )
    cetz.draw.bezier(
      (X(0.0), Y(0.38)),
      (X(0.27), Y(0.66)), // windshield base
      (X(0.005), Y(0.58)), // nose corner
      (X(0.10), Y(0.64)), // hood
    )
    cetz.draw.bezier(
      (X(0.27), Y(0.66)),
      (X(0.465), Y(1.0)), // roof front
      (X(0.33), Y(0.77)),
      (X(0.40), Y(0.95)),
    )
    cetz.draw.bezier(
      (X(0.465), Y(1.0)),
      (X(0.93), Y(0.75)), // trunk lip
      (X(0.60), Y(1.03)), // roof crown
      (X(0.79), Y(0.94)), // fastback
    )
    cetz.draw.bezier(
      (X(0.93), Y(0.75)),
      (X(1.0), Y(0.30)), // rear panel
      (X(0.99), Y(0.70)),
      (X(1.01), Y(0.50)),
    )
    cetz.draw.line(
      (X(1.0), Y(0.30)),
      (X(0.995), Y(0.05)),
      (X(0.97), Y(0.0)), // rear-bottom corner
      (w2 + arch, Y(0.0)),
    )
    cetz.draw.arc(
      (w2 + arch, Y(0.0)),
      start: 0deg,
      stop: 180deg,
      radius: arch,
    )
    cetz.draw.line((w2 - arch, Y(0.0)), (w1 + arch, Y(0.0)))
    cetz.draw.arc(
      (w1 + arch, Y(0.0)),
      start: 0deg,
      stop: 180deg,
      radius: arch,
    )
    cetz.draw.line((w1 - arch, Y(0.0)), (X(0.03), Y(0.0)))
  }
  cetz.draw.merge-path(body(), close: true, ..s)
  for w in (w1, w2) { cetz.draw.circle((w, rocker), radius: wheel, ..s) }
  // Front and rear side windows.
  cetz.draw.line(
    (X(0.315), Y(0.66)),
    (X(0.475), Y(0.93)),
    (X(0.53), Y(0.93)),
    (X(0.53), Y(0.66)),
    close: true,
    stroke: style.stroke,
  )
  cetz.draw.line(
    (X(0.575), Y(0.66)),
    (X(0.575), Y(0.93)),
    (X(0.75), Y(0.66)),
    close: true,
    stroke: style.stroke,
  )
  if plug {
    // Two prongs and the plug housing on the rear panel.
    let (px, py) = (X(1.0), Y(0.60))
    for dy in (-0.038 * h, 0.038 * h) {
      cetz.draw.line(
        (X(0.975), py + dy),
        (px + 0.07 * h, py + dy),
        stroke: style.stroke,
      )
    }
    cetz.draw.rect(
      (px + 0.07 * h, py - 0.08 * h),
      (px + 0.185 * h, py + 0.08 * h),
      radius: 0.025 * h,
      stroke: none,
      fill: solid-paint(style.stroke),
    )
  }
  cetz.draw.anchor("ev", (x + length / 2, Y(0.45)))
}

/// Charging pedestal: plinth, column with a lightning bolt, connector
/// holster. Centred on `x`, standing at `y`.
#let _pedestal(x, y, h, style) = {
  let s = (stroke: style.stroke, fill: style.fill)
  let (plinth-hw, col-hw, plinth-h) = (0.26 * h, 0.18 * h, 0.06 * h)
  cetz.draw.rect((x - plinth-hw, y), (x + plinth-hw, y + plinth-h), ..s)
  cetz.draw.rect(
    (x - col-hw, y + plinth-h),
    (x + col-hw, y + h),
    radius: (north: 0.09 * h, south: 0.02 * h),
    ..s,
  )
  cetz.draw.rect(
    (x - col-hw - 0.06 * h, y + 0.64 * h),
    (x - col-hw + 0.02 * h, y + 0.78 * h),
    radius: 0.02 * h,
    stroke: none,
    fill: solid-paint(style.stroke),
  )
  let bolt = (
    (0.62, 1.0),
    (0.0, 0.42),
    (0.38, 0.42),
    (0.28, 0.0),
    (1.0, 0.58),
    (0.55, 0.58),
  )
  cetz.draw.line(
    ..bolt.map(((fx, fy)) => (
      x + (fx - 0.5) * 0.17 * h,
      y + 0.38 * h + fy * 0.30 * h,
    )),
    close: true,
    stroke: style.stroke,
  )
  cetz.draw.anchor("charger", (x, y + h))
}

/// EV charging station / electric vehicle.
///
/// - name (str): CeTZ group name
/// - kind (str): composition — `"ev-charger"` (car + pedestal + cable,
///   the default), `"charger"` (pedestal only), `"ev"` (car only)
/// - height (float): pedestal height; every other part scales with it
/// - lead (float): stub from connection point to the symbol top
/// - elbow (float): if non-zero, route the lead as an L-shape — step
///   horizontally by `elbow` units, then drop down to the symbol
/// - box (bool): enclose the pictogram in a rectangular device box
/// -> content
#let ev-charger(name, ..args) = drop-symbol(
  "ev-charger",
  name,
  args,
  draw: (ctx, lead-end, style) => {
    let h = style.height
    let (x0, y0) = lead-end
    let kinds = (
      "ev-charger": (true, true),
      "charger": (false, true),
      "ev": (true, false),
    )
    assert(
      style.kind in kinds,
      message: "ev-charger(): unknown kind "
        + repr(style.kind)
        + " (expected \"ev-charger\", \"charger\" or \"ev\")",
    )
    let (car, pedestal) = kinds.at(style.kind)

    // Content size: car, gap (plug and cable live here), pedestal.
    let (car-w, gap, pedestal-w) = (1.6 * h, 0.30 * h, 0.52 * h)
    let cw = if car and pedestal {
      car-w + gap + pedestal-w
    } else if car {
      car-w
    } else {
      pedestal-w
    }
    let ch = if pedestal { h } else { 0.61 * h }

    // Boxed: a square box hangs centred under the lead, content centred in
    // it. Bare: the lead lands on the pedestal top, or the car's roof.
    let side = calc.max(cw, ch) + 0.20 * h
    let (left, ground) = if style.box {
      (x0 - cw / 2, y0 - side / 2 - ch / 2)
    } else {
      (x0 - (if pedestal { cw - pedestal-w / 2 } else { cw / 2 }), y0 - ch)
    }
    if style.box {
      cetz.draw.rect(
        (x0 - side / 2, y0 - side),
        (x0 + side / 2, y0),
        stroke: style.stroke,
        fill: style.box-fill,
      )
    }

    if car { _car(left, ground, h, style, plug: pedestal) }
    if pedestal {
      let x = left + cw - pedestal-w / 2
      _pedestal(x, ground, h, style)
      if car {
        // The cable: holster → sagging loop → plug on the car.
        let from = (x - 0.24 * h, ground + 0.68 * h)
        let plug = (left + car-w + 0.185 * h, ground + 0.418 * h)
        cetz.draw.bezier(
          from,
          plug,
          (from.at(0) - 0.04 * h, ground + 0.22 * h),
          (plug.at(0) + 0.24 * h, plug.at(1) - 0.24 * h),
          stroke: style.stroke,
        )
      }
    }

    if style.box {
      compass-anchors(side / 2, side / 2, at: (x0, y0 - side / 2))
    } else {
      compass-anchors(cw / 2, ch / 2, at: (left + cw / 2, ground + ch / 2))
    }
  },
)
