#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)
#diagram({
  converter("a", (0, 0), size: 0.9, kind: ([dq0], [abc]))
  converter("b", right-of("a", 1), size: 0.9, kind: ($V$, $f$))
  signal("a", "b")
})
