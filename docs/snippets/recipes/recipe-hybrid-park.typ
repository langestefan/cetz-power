#import "/src/lib.typ": *
#set page(margin: 10pt, width: auto, height: auto)
#set text(size: 7pt)

// A hybrid renewable park at its point of connection. The external grid feeds
// the 10 kV collector bus through an OLTC transformer and a metering CT. The
// bus serves three plant bays, a fused capacitor bank, the auxiliaries and a
// normally open tie. The park controller (PPC) closes a dashed signal loop:
// CT measurement in, battery dispatch out.
#diagram(length: 1cm, {
  area("park", (0.8, 0.7), (6.25, 3.95), label: (
    content: [Hybrid park],
    side: "south-west",
  ))

  bus("mv", (1.0, 4.1), (8.0, 4.1), label: (
    content: [10 kV],
    side: "west",
    distance: 0.1,
  ))

  // ── Grid infeed with metering ───────────────────────────────────
  external-grid("grid", (3.5, 5.8), size: 0.8)
  transformer(
    "tmain",
    "grid",
    (3.5, 4.75),
    radius: 0.26,
    distance: 0.24,
    oltc: true,
    vector: ("delta", "wye"),
  )
  wire("tmain.out", bus-at("mv", "grid"))
  ct("ct1", (3.5, 4.45))
  flow-arrow((2.7, 4.6), (2.7, 5.4), label: (content: [$P , Q$], side: "west"))

  // ── Plant bays: breaker, transformer or converter, plant ────────
  let tx(name) = transformer.with(name, radius: 0.16, distance: 0.15)
  for (x, kind, caption, device) in (
    (1.6, "wind3", [Wind 12 MW], tx("t-wind")),
    (3.5, "pv3", [PV 8 MW], tx("t-pv")),
    (5.4, "bess2", [BESS 4 MWh], converter.with("cnv", size: 0.6)),
  ) {
    plant("p-" + kind, (x, 1.9), kind: kind, label: caption)
    series(
      bus-at("mv", "p-" + kind),
      "p-" + kind + ".north",
      breaker.with("cb-" + kind),
      device,
    )
  }

  // ── Fused capacitor bank ────────────────────────────────────────
  fuse("fu", (6.6, 4.1), (6.6, 3.2))
  capacitor("cbk", "fu.out", angle: 180deg, lead: 0.12)
  ground("gcb", "cbk.out", lead: 0.05)
  note("cbk.west", [2 Mvar], side: "east", size: 6pt)

  // ── Auxiliaries and the normally open tie ───────────────────────
  load("aux", (7.4, 4.1), size: 0.22, lead: 0.2, label: [aux])
  elbow((2.4, 4.1), (0.6, 4.75), corner: "v")
  junction("nop", (1.4, 4.75), open: true)
  note((0.6, 4.75), [NOP], side: "west", size: 6pt, distance: 0.05)

  // ── Park controller ─────────────────────────────────────────────
  block(
    "ppc",
    (8.55, 1.9),
    width: 1.0,
    height: 0.6,
    fill: luma(238),
    body: [PPC],
  )
  flow-arrow("ct1.east", cross("ppc", "ct1"), "ppc.north", dashed: true)
  flow-arrow("ppc.west", "p-bess2.east", dashed: true, label: (
    content: [$P^*$],
    at: 60%,
    size: 6pt,
  ))
})
