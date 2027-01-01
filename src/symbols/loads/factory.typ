// Factory — industrial-consumer pictogram: a building with a sawtooth
// roof, a steam pipe standing on the roof base, and a row of window
// dashes, enclosed in a rectangular box (the same device-box look as
// `plant` / `block`). Pass `box: false` for the bare building.
//
// Single-terminal: the lead drops from the connection point onto the
// box top (or, bare, onto the pipe top — the symbol's highest point,
// so the lead never crosses the roofline). Use `elbow:` to route the
// lead as an L-shape.

#import "/src/deps.typ": cetz
#import "/src/drop.typ": drop-symbol
#import "/src/shapes.typ": compass-anchors, solid-paint

/// Factory / industrial load.
///
/// - name (str): CeTZ group name
/// - width (float): building width (the box adds padding around it)
/// - height (float): building height, pipe top to ground
/// - lead (float): stub from connection point to the box (or pipe) top
/// - elbow (float): if non-zero, route the lead as an L-shape — step
///   horizontally by `elbow` units, then drop down to the symbol
/// - box (bool): enclose the building in a rectangular device box
/// - teeth (int): number of sawtooth roof teeth
/// - windows (int): number of window dashes along the bottom
/// - smoke (bool): draw two smoke wisps drifting off the pipe
/// -> content
#let factory(name, ..args) = drop-symbol(
  "factory",
  name,
  args,
  draw: (ctx, lead-end, style) => {
    let (w, h, s) = (style.width, style.height, style.stroke)
    let (x0, y0) = lead-end

    // The steam pipe stands on a short flat ledge at the far left. The
    // roof-side margin is wider than the wall-side one, so the pipe keeps
    // clear daylight to the first sawtooth.
    let pipe-w = w * style.pipe-width
    let margin = 0.05 * w
    let ledge = margin + pipe-w + 0.11 * w

    // Boxed: the box hangs centred under the lead with the building inside
    // (extra room on top for smoke). Bare: the lead lands on the pipe.
    let pad = 0.10 * h
    let pad-top = if style.smoke { 0.34 * h } else { pad }
    let (left, top) = if style.box {
      (x0 - w / 2, y0 - pad-top)
    } else {
      (x0 - margin - pipe-w / 2, y0)
    }
    let (right, ground) = (left + w, top - h)
    let peak = ground + h * 0.72
    let valley = ground + h * 0.50 // roof base
    let pipe-x = left + margin + pipe-w / 2
    let (pipe-l, pipe-r) = (pipe-x - pipe-w / 2, pipe-x + pipe-w / 2)

    let (box-hw, box-h) = (w / 2 + 0.12 * w, pad-top + h + pad)
    if style.box {
      cetz.draw.rect(
        (x0 - box-hw, y0 - box-h),
        (x0 + box-hw, y0),
        stroke: s,
        fill: style.box-fill,
      )
    }

    // Building outline: ledge, then the sawtooth roof.
    if style.fill != none {
      cetz.draw.rect(
        (pipe-l, valley),
        (pipe-r, top),
        stroke: none,
        fill: style.fill,
      )
    }
    let tooth = (w - ledge) / style.teeth
    let roof = range(style.teeth).map(i => (
      (left + ledge + i * tooth, peak),
      (left + ledge + (i + 1) * tooth, valley),
    ))
    cetz.draw.line(
      (left, ground),
      (left, valley),
      (left + ledge, valley),
      ..roof.join(),
      (right, ground),
      close: true,
      stroke: s,
      fill: style.fill,
    )
    // The pipe is open at the bottom: the ledge closes it.
    cetz.draw.line(
      (pipe-l, valley),
      (pipe-l, top),
      (pipe-r, top),
      (pipe-r, valley),
      stroke: s,
    )

    let (win-w, win-h, win-y) = (w * 0.15, h * 0.10, ground + h * 0.22)
    for i in range(style.windows) {
      let x = left + w * (i + 1) / (style.windows + 1)
      cetz.draw.rect(
        (x - win-w / 2, win-y - win-h / 2),
        (x + win-w / 2, win-y + win-h / 2),
        radius: win-h * 0.4,
        stroke: none,
        fill: if style.window-fill == auto {
          solid-paint(s)
        } else {
          style.window-fill
        },
      )
    }

    if style.smoke {
      let at(x, y) = (pipe-x + x * w, top + y * h)
      cetz.draw.bezier(
        at(0.10, 0.05),
        at(0.50, 0.09),
        at(0.22, 0.14),
        at(0.36, 0.00),
        stroke: s,
      )
      cetz.draw.bezier(
        at(0.14, 0.17),
        at(0.56, 0.21),
        at(0.26, 0.26),
        at(0.42, 0.12),
        stroke: s,
      )
    }

    if style.box {
      compass-anchors(box-hw, box-h / 2, at: (x0, y0 - box-h / 2))
    } else {
      let (cx, cy) = ((left + right) / 2, (ground + valley) / 2)
      compass-anchors(w / 2, cy - ground, at: (cx, cy))
    }
    cetz.draw.anchor("pipe", (pipe-x, top))
  },
)
