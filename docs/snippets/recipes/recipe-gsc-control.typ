#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 7pt)

// Control scheme of a grid-side converter, after Figure 8 of
// https://ieeexplore.ieee.org/document/10054041. Solid lines are power
// connections, dashed lines are signals.
//
// Only the converter has a position. Everything else is placed beside
// something that is already there, and the connections find their own way.
#diagram(length: 1.1cm, {
  let (grey, shade) = (luma(150), luma(238))
  let title(body) = text(size: 9pt, emph(body))
  let small(body) = text(size: 6pt, par(leading: 0.45em, emph(body)))

  cetz.draw.set-style(cetz-power: (
    wire: (label: (size: 7pt, distance: 0.08)),
    bus: (label: (size: 9pt)),
    inductor: (bumps: 3, bump-radius: 0.08),
    capacitor: (plate-width: 0.28, plate-gap: 0.1),
  ))

  // ── Power path: converter → filter → grid ───────────────────────
  converter("conv", (0, 0), size: 0.9, kind: "dc-ac")
  block("filter", right-of("conv", 0.25), width: 1.1, height: 0.85)
  block("choke", right-of("filter", 0.5), width: 0.85, height: 0.7)
  bus("pcc", right-of("choke", 0.6), length: 3, angle: 90deg, label: emph[PCC])
  link("conv", "filter")
  link("filter", "choke")
  link("choke", "pcc")
  // Inside the boxes: the LC filter with its own neutral bar, and the choke.
  inductor("lf", port("filter", "west"), "filter.center")
  wire("filter.center", port("filter", "east"))
  capacitor("cf", "filter.center", shift("filter.south", y: 0.1))
  bus("neutral", "cf.out", length: 0.9, stroke: 0.8pt)
  inductor("lg", port("choke", "west"), port("choke", "east"))

  // ── DC link and sources ─────────────────────────────────────────
  block("link", above("conv", 0.35), width: 0.6, height: 0.6)
  capacitor("cdc", port("link", "north"), port("link", "south"))
  note("link.east", $V_(D C)$, side: "east", distance: 0.08)
  link("link", "conv")
  bus("dc", above("link", 0.25, offset: -0.875), length: 7)
  for (i, tap) in bus-taps("dc", 4, inset: 0.875).enumerate() {
    let active = i == 2
    let paint = if active { black } else { grey }
    let name = "src" + str(i)
    block(
      name,
      above(tap, 0.2),
      width: 1.5,
      height: 0.7,
      stroke: (if active { 1.1pt } else { 0.8pt }) + paint,
      body: text(fill: paint, emph[Power \ Source]),
    )
    wire(tap, port(name, "south"), stroke: paint)
  }
  link("dc", "link")

  // ── Control chain, from the converter back to the setpoints ─────
  block(
    "pi",
    left-of("conv", 0.35),
    width: 0.65,
    height: 0.55,
    fill: shade,
    body: title[PI],
  )
  mixer("mix", left-of("pi", 0.3), radius: 0.17)
  block(
    "ref",
    left-of("mix", 0.55),
    width: 1.9,
    height: 1,
    fill: shade,
    body: title[Reference \ Generator],
  )
  signal("pi", "conv")
  signal("mix", "pi")
  signal("ref", "mix", label: (content: $i_(d q)^*$, side: "south"))
  for (at, setpoint) in ((25%, $P_i^"ref"$), (75%, $Q_i^"ref"$)) {
    let pin = port("ref", "west", at)
    signal(shift(pin, x: -0.5), pin)
    note(shift(pin, x: -0.5), setpoint, side: "west", distance: 0.05)
  }
  signal("link", "ref")
  note("pi.north", small[Inner Loop \ Controller], distance: 0.08)
  note(
    port("ref", "north"),
    small[Outer Loop \ Controller],
    side: "north-east",
    distance: 0.08,
  )

  // ── Measurement: V_C through the PLL and the dq0 transformation ─
  let vc = ("filter.east", 50%, "choke.west")
  block(
    "pll",
    below(vc, 1.5),
    width: 0.9,
    height: 0.6,
    fill: shade,
    body: title[PLL],
  )
  converter("dq0", left-of("pll", 0.6), size: 0.95, fill: shade, kind: (
    emph[dq0],
    emph[abc],
  ))
  signal(vc, "pll", label: (content: $V_C$, at: 35%))
  signal((vc, 50%, "pll.north"), "dq0")
  signal("pll", "dq0", label: $theta$)
  signal(port("dq0", "west", 25%), "mix", label: (
    content: $i_(d q)$,
    side: "north",
  ))
  signal(port("dq0", "west", 75%), "ref", label: $v_(d q)$)
})
