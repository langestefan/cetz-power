#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 7pt)

// Figuur 8.31: Model van een variabel toerental windturbine met een
// dubbelgevoede inductiegenerator (DFIG). The three-winding transformer
// splits the feed into a stator path (upper, to the generator) and a
// rotor path (lower, via the converter).
#diagram(length: 1.2cm, {
  cetz.draw.set-style(cetz-power: (
    bus: (length: 1.2, label: (align: center)),
    note: (label: (align: center, distance: 0.1)),
  ))
  let vbus = bus.with(angle: 90deg)
  // Power flowing into a bus on its left and out on its right.
  let flows(name, left, right) = {
    note(name, left, side: "south-west")
    note(name, right, side: "south-east")
  }

  // ── Feed ────────────────────────────────────────────────────────
  machine("V", (0, 0), "V")
  vbus("net", right-of("V", 1.2), label: [Externe net \ 22,000 kV])
  vbus("ms", right-of("net", 2.6), label: [Trafo MS \ 22,044 kV])
  // Secondaries straight up and down, towards the two paths.
  transformer3(
    "t",
    right-of("ms", 1.6),
    lv-angle: 90deg,
    tv-angle: -90deg,
    label: (content: [23 / 0,96 / 0,69 kV], side: "east", distance: 0.3),
  )
  link("V", "net")
  link("net", "ms")
  link("ms", "t.hv")
  flows("net", [2,885 MW \ -0,287 Mvar], [-2,885 MW \ -0,287 Mvar])
  flows("ms", [2,890 MW \ 0,258 Mvar], [-2,890 MW \ -0,258 Mvar])

  // ── Stator path (above) and rotor path (below): a cable box each ─
  for (path, winding, dy, cables, side, foot, nacelle, flow) in (
    (
      "stator",
      "t.lv",
      1,
      3,
      "north",
      [Mastvoet \ 0,947 kV],
      [Gondel \ 0,954 kV],
      [2,463 MW \ 0,458 Mvar],
    ),
    (
      "rotor",
      "t.tv",
      -1,
      2,
      "south",
      [Mastvoet \ 0,717 kV],
      [Gondel \ 0,718 kV],
      [0,500 MW \ 0,000 Mvar],
    ),
  ) {
    let (a, b) = (path + "-foot", path + "-nacelle")
    vbus(a, right-of("t.hv", 2.4, offset: dy), length: 0.6, label: (
      content: foot,
      side: side,
    ))
    vbus(b, right-of(a, 2.5), length: 0.6, label: (
      content: nacelle,
      side: "north",
    ))
    multi-wire(a, b, count: cables)
    elbow(winding, a, corner: "v")
    note(cross(winding, a), a, flow, side: side, at: 45%)
  }

  // ── Converter and generator ─────────────────────────────────────
  let dashed = (dash: "dashed", thickness: 0.6pt)
  block(
    "conv",
    right-of("rotor-nacelle", 1.6),
    width: 1.9,
    height: 1.3,
    stroke: dashed,
  )
  note("conv.north", [Converter], side: "south")
  machine("G", cross("conv", "stator-nacelle"), "G", label: (
    content: [2,500 MW \ 0,467 Mvar],
    side: "north",
    align: center,
  ))
  link("stator-nacelle", "G")
  link("conv", "G", stroke: dashed)
  // The rotor cable splits into the two sides of the converter.
  let split = shift("conv.west", x: -0.5)
  wire("rotor-nacelle", split)
  for at in (25%, 75%) { wire(split, port("conv", "west", at)) }
  note("rotor-nacelle", split, side: "south", at: 60%)[-0,500 MW \ 0,000 Mvar]

  area(
    "turbine",
    fit: ("stator-nacelle", "rotor-nacelle", "conv", "G"),
    pad: (left: 0.6, right: 0.2, top: 0.9, bottom: 0.35),
  )
})
