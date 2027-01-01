#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)

#let meter(name, pos, ..args) = symbol(
  "meter",
  name,
  pos,
  ..args,
  nodes: 1,
  label-dir: -90deg, // the free side is below
  draw: (ctx, positions, style) => {
    let size = style.at("size", default: 0.6)
    let lead = style.at("lead", default: 0.4)
    let bottom = -lead - size
    cetz.draw.line((0, 0), (0, -lead), stroke: style.stroke)
    cetz.draw.rect(
      (-size / 2, -lead),
      (size / 2, bottom),
      stroke: style.stroke,
      fill: style.fill,
    )
    cetz.draw.content((0, -lead - size / 2), text(size: 7pt)[kWh])

    cetz.draw.anchor("east", (size / 2, -lead - size / 2))
    cetz.draw.anchor("west", (-size / 2, -lead - size / 2))
    cetz.draw.anchor("south", (0, bottom))
  },
)

#diagram(length: 1cm, {
  bus("b", (0, 0), length: 4)
  let (a, b) = bus-taps("b", 2)
  meter("m1", a, label: [house 1])
  meter("m2", b, size: 0.8, stroke: blue, label: [house 2])
})
