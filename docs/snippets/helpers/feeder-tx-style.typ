#import "/src/lib.typ": *
#set page(margin: 4pt, width: auto, height: auto)
#set text(size: 7pt)

// `tx` and `load` take style dictionaries, here to colour-code each drop.
#diagram(length: 1.1cm, {
  feeder(
    "f",
    (0, 0),
    (
      (
        label: [feeder A],
        load: (content: [10 A], stroke: red),
        tx: (stroke: red),
      ),
      (
        label: [feeder B],
        load: (content: [8 A], stroke: blue, fill: blue.lighten(40%)),
        tx: (stroke: blue, fill: blue.lighten(75%)),
      ),
    ),
    spacing: 2.6,
    extend: 0,
  )
})
