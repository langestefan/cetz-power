#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 7pt)

// A hybrid renewable park at its point of connection. The external grid feeds
// the 10 kV collector bus through an OLTC transformer and a metering CT. The
// bus serves three plant bays, a fused capacitor bank, the auxiliaries and a
// normally open tie. The park controller (PPC) closes a dashed signal loop:
// CT measurement in, battery dispatch out.
#diagram(length: 1cm, {
  let tx(name) = transformer.with(name, radius: 0.16, distance: 0.15)

  // The collector bus has five bays; everything hangs from their taps.
  bus("mv", (0, 0), length: 8, label: (content: [10 kV], side: "west"))
  let (wind, pv, bess, bank, aux) = bus-taps("mv", 5, inset: 0.7)

  // ── Grid infeed with metering, above the PV bay ─────────────────
  let (meter, infeed) = (shift(pv, y: 0.35), shift(pv, y: 0.65))
  external-grid("grid", above(pv, 1.7), size: 0.8)
  transformer(
    "main",
    "grid",
    infeed,
    radius: 0.26,
    distance: 0.24,
    oltc: true,
    vector: ("delta", "wye"),
  )
  wire(infeed, pv)
  ct("ct", meter)
  flow-arrow(
    shift("main", x: -0.8, y: -0.4),
    shift("main", x: -0.8, y: 0.4),
    label: (content: [$P , Q$], side: "west"),
  )

  // ── Plant bays: breaker, transformer or converter, plant ────────
  for (name, tap, kind, caption, device) in (
    ("wind", wind, "wind3", [Wind 12 MW], tx("t-wind")),
    ("pv", pv, "pv3", [PV 8 MW], tx("t-pv")),
    ("bess", bess, "bess2", [BESS 4 MWh], converter.with("cnv", size: 0.6)),
  ) {
    plant(name, below(tap, 1.8), kind: kind, label: caption)
    series(tap, port(name, "north"), breaker.with("cb-" + name), device)
  }
  area(
    "park",
    fit: ("wind", "bess", "cb-wind"),
    label: (
      content: [Hybrid park],
      side: "south-west",
    ),
    pad: (left: 0.5, right: 0.6, top: 0.05, bottom: 0.85),
  )

  // ── Fused capacitor bank, auxiliaries, normally open tie ────────
  fuse("fu", bank, shift(bank, y: -0.9))
  capacitor("cap", "fu.out", angle: 180deg, lead: 0.12)
  ground("gnd", "cap.out", lead: 0.05)
  note(port("cap", "east"), [2 Mvar], side: "east", size: 6pt)
  load("aux", aux, size: 0.22, lead: 0.2, label: [aux])
  let tie = shift(wind, x: -0.8, y: 0.65)
  elbow((wind, 50%, pv), tie, corner: "v")
  junction("nop", shift(tie, x: 0.8), open: true)
  note(tie, [NOP], side: "west", size: 6pt, distance: 0.05)

  // ── Park controller ─────────────────────────────────────────────
  block(
    "ppc",
    right-of("bess", 2.9),
    width: 1,
    height: 0.6,
    fill: luma(238),
    body: [PPC],
  )
  signal(port("ct", "east"), "ppc")
  signal("ppc", "bess", label: (content: $P^*$, at: 60%, size: 6pt))
})
