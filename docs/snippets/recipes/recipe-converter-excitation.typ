#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 8pt)
#set par(leading: 0.45em)

// Grid-connected converter with excitation in the control loop, after
// Figure 1 of https://arxiv.org/abs/2510.12338. A VSC feeds the grid
// through an LCL filter. Its current control gets an excitation signal
// added to the voltage references; the response measured at the PCC
// (blue) gives the grid impedance Z_g (green).
//
// Only the converter has a position. The power path runs to the right
// from it, the control chain below it.
#diagram(length: 0.67cm, {
  let blue = rgb("#1560bd")
  let green = rgb("#6aa52b")
  let red = rgb("#e00000")
  let shade = luma(230)
  let (w, h) = (1.15, 0.75) // of the transformations and the PLL
  let gap = 0.8 // between them

  cetz.draw.set-style(cetz-power: (
    stroke: 0.6pt,
    junction: (radius: 0.04),
    inductor: (bump-radius: 0.14),
    block: (radius: 0.12, fill: shade),
    converter: (width: w, height: h),
    ct: (radius: 0.09),
    wire: (label: (distance: 0.08)),
  ))
  let mark = text.with(6.5pt) // in a transformation
  // The signals of this figure are solid, with small heads.
  let arrow = signal.with(dashed: false, scale: 0.6)
  let terminal = junction.with(radius: 0.06, open: true)
  // An input: a name and an arrow into a port.
  let input(pin, body, x: -0.6, ..style) = {
    let start = shift(pin, x: x)
    arrow(start, pin, ..style)
    note(start, body, side: if x < 0 { "west" } else { "east" }, distance: 0.06)
  }

  // ── Converter and DC side ───────────────────────────────────────
  block(
    "vsc",
    (0, 0),
    width: 1.5,
    height: 1.9,
    radius: 0,
    fill: none,
    label: (content: [VSC], side: "north"),
  )
  igbt("q", "vsc.center", size: 1.3)
  for (at, sign, side) in ((8%, $+$, "south"), (92%, $-$, "north")) {
    let pin = port("vsc", "west", at)
    wire(shift(pin, x: -0.8), pin)
    terminal("dc" + repr(at), shift(pin, x: -0.8))
    note(shift(pin, x: -0.6), sign, side: side, distance: 0.08)
  }
  cetz.draw.content(shift("vsc.west", x: -0.6), $v_"dc"$)

  // ── LCL filter and grid ─────────────────────────────────────────
  ct("i-c", right-of("vsc", 0.3))
  let coil(name, from, label) = {
    inductor(name, from, shift(from, x: 1.6), label: label)
  }
  coil("l1", right-of("i-c", 0), $L_"f,1"$)
  let (v-cap, v-pll) = (shift("l1.out", x: 0.4), shift("l1.out", x: 1.2))
  coil("l2", v-pll, $L_"f,2"$)
  let (v-abc, i-abc) = (shift("l2.out", x: 0.3), shift("l2.out", x: 1.1))
  ct("i-g", i-abc, stroke: blue)
  bus(
    "pcc",
    shift(i-abc, x: 0.5),
    length: 0.35,
    angle: 90deg,
    stroke: 0.6pt,
    label: [PCC],
  )
  resistor("zg", right-of("pcc", 1.1), angle: -90deg)
  link("vsc", "l1")
  link("l1", "l2")
  link("l2", "zg")

  capacitor("cf", v-cap, shift(v-cap, y: -0.9), label: (
    content: $C_"f"$,
    side: "west",
  ))
  ground("g1", "cf.out")
  voltagesource(
    "vg",
    below("zg.out", 0.35, offset: 0.3),
    kind: "sin",
    radius: 0.25,
  )
  elbow("zg.out", port("vg", "north"))
  ground("g2", port("vg", "south"))
  for (i, p) in (v-cap, v-pll).enumerate() { junction("n" + str(i), p) }

  // ── Control: PLL, current control, modulation ───────────────────
  block("pwm", below("vsc", 0.65), width: 1.5, height: 0.65, body: [PWM])
  converter("park1", below("pwm", 0.95), kind: (mark[abc], mark[DQ]))
  block("pll", cross(v-pll, "park1"), width: w, height: h, body: [PLL])
  converter("park2", left-of("pll", gap), kind: (mark[abc], mark[DQ]))
  block(
    "ctl",
    below(("park2.south", 50%, "pll.south"), 0.65),
    width: 2 * w + gap,
    height: 1.15,
    body: align(center)[_DQ_-current \ control],
  )
  arrow("pwm", "vsc")
  arrow("park1", "pwm", label: (content: $u_"c,abc"^"ref"$, side: "west"))
  arrow("i-c", port("park2", "west"), label: (
    content: $i_"c,abc"$,
    side: "east",
    upright: false,
    at: 75%,
  ))
  arrow(v-pll, "pll", label: (content: $v_"c,abc"$, side: "west", at: 80%))
  arrow("pll", "park2", label: $theta_"pll"$)
  for (at, body) in ((15%, $i_"c,D"$), (85%, $i_"c,Q"$)) {
    arrow(port("park2", "south", at), "ctl", label: (
      content: body,
      side: "east",
    ))
  }
  input(port("park1", "west"), $theta_"pll"$)

  // ── References back to the modulator, with the excitation ───────
  for (axis, row, x, side) in (
    ("D", 25%, 80%, "east"),
    ("Q", 75%, 20%, "west"),
  ) {
    let (out, pin) = (port("ctl", "west", row), port("park1", "south", x))
    let sum = "sum" + axis
    terminal(sum, cross(pin, out), radius: 0.09)
    arrow(out, sum)
    arrow(sum, pin, label: (content: $u_#("c," + axis)^"ref"$, side: side))
    arrow(cross(pin, shift("ctl.south", y: -0.3)), sum, stroke: red)
    input(port("ctl", "east", row), $i_#("c," + axis)^"ref"$, x: 0.6)
  }
  note(
    cross("park1", shift("ctl.south", y: -0.3)),
    text(red)[excitation signal],
    side: "south",
  )

  // ── Measurement at the PCC ──────────────────────────────────────
  let ink = text.with(blue)
  converter(
    "park3",
    below((v-abc, 50%, i-abc), 1.8),
    kind: (ink(mark[abc]), ink(mark[dq])),
    stroke: blue,
  )
  junction("n2", v-abc, stroke: blue)
  for (from, x, name) in ((v-abc, -0.4, $v$), ("i-g", 0.4, $i$)) {
    let out = shift("park3.south", x: x)
    arrow(from, "park3", stroke: blue, label: (
      content: ink($name_"abc"$),
      side: "west",
      at: 20%,
    ))
    arrow(out, shift(out, y: -0.6), stroke: blue, label: (
      content: ink($name_"dq"$),
      side: "west",
    ))
  }
  input(port("park3", "west"), ink($theta_"g"$), stroke: blue)
  note(
    shift("park3.south", y: -0.6),
    ink[measured \ data],
    side: "south",
    align: center,
  )

  // ── Grid impedance ──────────────────────────────────────────────
  area(
    "grid",
    fit: ("zg", "vg", "g2"),
    pad: (left: 0.15, rest: 0.3),
    radius: 0.2,
    inside: false,
    stroke: (paint: green),
    label: (
      content: text(green, align(center)[three-phase \ grid]),
      side: "south",
    ),
  )
  let corner = shift("pcc", x: 0.62, y: 0.95)
  cetz.draw.on-layer(-1, {
    let head = shift(corner, x: 1.3)
    let paint = green.lighten(65%)
    cetz.draw.line(
      shift("pcc", x: 0.62, y: -0.8),
      corner,
      head,
      stroke: 5pt + paint,
    )
    cetz.draw.line(
      shift(head, y: 0.38),
      shift(head, x: 0.42),
      shift(head, y: -0.38),
      close: true,
      stroke: none,
      fill: paint,
    )
    note(shift(corner, x: 0.8, y: 0.3), text(green, $Z_"g" (s)$))
  })
})
