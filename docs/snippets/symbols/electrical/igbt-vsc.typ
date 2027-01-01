#import "/src/lib.typ": *
#set page(margin: 6pt, width: auto, height: auto)
#set text(size: 8pt)

#diagram({
  block("vsc", (0, 0), width: 1.4, height: 1.6, label: (
    content: [VSC],
    side: "north",
  ))
  igbt("q", "vsc.center", size: 1.2)
  block(
    "pwm",
    below("vsc", 0.6),
    width: 1.4,
    body: [PWM],
    radius: 0.1,
    fill: luma(230),
  )
  signal("pwm", "vsc")
  bus("pcc", right-of("vsc", 1), length: 1.2, angle: 90deg)
  link("vsc", "pcc")
})
