#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram({
  igbt("q1", (0, 0), label: [IGBT with diode])
  igbt("q2", (3.4, 0), diode: false, label: [IGBT])
})
