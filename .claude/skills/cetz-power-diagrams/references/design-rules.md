# Design rules

What separates a publishable single-line diagram from a rough one. Each rule
starts with the function that enforces it; do it by hand only when that function
does not fit. The numbers are stable: code and docs cite them.

## 1. Open with `diagram`

`diagram(length: 1cm, { … })` loads the styles. `length` is centimetres per unit.

## 2. Tap the interior of a bus, never its tip

**`link`, `bus-taps`, `bus-frac(b, 0.15…0.85)`, `bus(fit:)`**

A conductor on the very end of a bar reads as broken. Let the bar extend past
its outermost connection. `"b.start"` and `"b.end"` are for labels, not wires.
If interior and tip look the same, the bar is too short: lengthen it.

## 3. A single connection goes to the centre

**`wire("t.out", "b")`, `link`**

A bus name without an anchor is its centre. Off-centre without a reason looks
accidental. With several taps, rule 6 applies.

## 4. Meet a bar at 90°

**`link`, `bus-at`, `elbow(stub:)`**

Vertical into a horizontal bar, horizontal into a vertical one. Where a line must
move sideways between two bars, use stub, diagonal, stub:

```typc
elbow(bus-frac("b5", 0.8), bus-frac("b4", 0.2), corner: "v", stub: 0.2)
```

An arrow head needs a straight run too, horizontal or vertical: after the last
corner, at least twice the length of the head (0.4 cm). `signal` keeps it where it can;
for a branch off another signal, choose a point far enough from the target.

## 5. One shared line through a bar

**`bus-at`, `cross`**

What enters a bar from above and leaves below at the same place shares one x.
Two lines a hair apart look like a mistake. Derive the second from the first:
`link("b2", "b3", from: …)` with the same fraction, or `bus-at("b2", "t1.out")`.

## 6. Spread taps evenly

**`bus-taps("b", n)`, `multi-wire(inset:)`**

Equal gaps, equal margins. When the positions are fixed by what they connect to,
change the bar instead: `bus("b", fit: (…))` gives it equal margins.

## 7. Make symmetry exact

**`mirror(p, x: axis)`**

If the network is symmetric, draw one half and mirror it. Put the axis on a real
feature, such as the centre tap.

## 8. Loads are small, and leave the bar squarely

**`load(name, tap, on: "b")`**

- `on:` takes the direction from the bar: straight down below a horizontal bar
  (`side: "north"` for up), sideways then down off a vertical bar
  (`side: "west"` for left).
- Keep the default size unless every load in the diagram changes.
- On a bar with a load and a branch, give the branch the upper tap and the load
  the lower one, so their leads don't cross.
- Without a bus, aim with `towards: <coordinate>` or `angle:` (0° down, 90° right,
  180° up, 270° left).

## 9. Use the built-in symbol

Check `symbol-catalog.md` before drawing anything from lines and circles. A
generator circle with a sine is `voltagesource(kind: "sin")`; with a letter,
`machine(name, pos, "G")`.

## 10. Connect every device

A box next to a transformer with a gap between them floats. End the conductor on
the box's anchor: `wire("wind.east", "t1.in")`.

## 11. Leads may cross an `area` border, symbols may not

**`area` drawn first**

Put the border in the gap between two symbols. Check again after compressing.

## 12. Nothing overlaps

Look for it in the zoomed render; nothing checks it for you. In order of
preference: move the label to another `side`, move it along the conductor with
`at: 30%`, make room.

- Don't repeat a label that is already in the figure.
- Draw junctions after wires: an open junction masks the wire beneath.

## 13. Compress the layout, not the symbols

Lines too long means the gaps are too large. Reduce the pixel-map scale or the
named spacing constants. Symbols keep their size, so check rules 11 and 12 again.

Symbols **and** gaps too large for the text means the unit is too large: lower
`diagram(length: …)`. Text, line thickness and arrow heads keep their size.

## 14. Line up the ends of parallel bars

**`bus(fit: (…), over: (ref: h, gap: g))`**

The bar spans its connections plus the same overshoot at both ends. With `ref`
and `gap` it lines up with a bar of length `h` whose connections are `g` apart.
Never extend one end only.

## 15. Label a conductor on the conductor

**`label:` on `wire`, `link`, `elbow`; `note(a, b, body)` between two points**

The caption lands on the longest leg, on the free side, and reads along a
vertical run.

## 16. Equal distances for repeated things

**`spread`, `bus-run(pitch:)`, named constants**

Nodes on a run, feeders in a row, branches before they turn: one constant each.
It guarantees equality, and makes compression a one-line change.

## Final check

Zoom in and answer each with yes:

- [ ] Every join is at 90° and inside the bar (2, 4)
- [ ] Lines through a bar are one line (5)
- [ ] Gaps and margins are equal (6, 14, 16)
- [ ] Every device is connected (10)
- [ ] No text touches a line, symbol or other text (12)
- [ ] No area border cuts a symbol (11)
