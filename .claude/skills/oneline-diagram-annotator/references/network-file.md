# The network file

JSON, one element per line, written by `detect` and `refine` and edited by you. All
positions are `[x, y]` in image pixels, with y pointing **down**.

```json
{
  "size": [860, 720],
  "buses": [
    {"name": "1", "a": [276, 207], "b": [359, 207]},
    {"name": "2", "a": [276, 269], "b": [344, 269]}
  ],
  "lines": [
    {"points": [[310, 207], [310, 269]], "label": "2.8 km"}
  ],
  "transformers": [
    {"name": "T1", "a": [310, 159], "b": [310, 177], "r": 13}
  ],
  "machines": [
    {"name": "G1", "at": [200, 40], "r": 20}
  ],
  "loads": [
    {"name": "L1", "at": [288, 207], "tip": [288, 235]}
  ],
  "switches": [
    {"name": "Q1", "at": [310, 122], "kind": "breaker"}
  ],
  "boxes": [
    {"name": "Grid", "a": [439, 21], "b": [481, 64], "kind": "grid"}
  ]
}
```

| Group | Keys |
|---|---|
| `buses` | `name`; `a`, `b`: the two ends, in any order, also tilted |
| `lines` | `points`: two or more, a corner at every bend; `label`: as in the figure |
| `transformers` | `name`; `a`, `b`: centres of the two circles; `r`: their radius |
| `machines` | `name`; `at`: centre; `r` |
| `loads` | `name`; `at`: where it leaves the bus; `tip`: point of the arrow; `direction`: `down`, `up`, `left`, `right`, only needed with an elbow |
| `switches` | `name`; `at`: a point on a line; `kind`: `switch` or `breaker`; `lean`: `/` or `\\`, read from the image when left out |
| `boxes` | `name`; `a`, `b`: opposite corners; `kind`: `grid`, `pv` or `block` |

`size` is the size of the image and is required. Leave out the groups you don't need.

## Conventions

- **A line runs on through its switches.** Draw it from bus to bus; the exports
  interrupt it at each switch. `detect` sees such a line as loose ends and reports it
  under `look at:`.
- **Leads are lines**: from a bus to a circle, or from a box to a bus. The end lies on
  the circle or the edge of the box.
- **Labels are read for numbers**: `0.002 + j0.025 pu` becomes `r` and `x`, and
  `2.8 km` or `35 m` becomes `km` in the netlist.
- **Names are strings**, unique within their group.

## Example

`examples/cigre_mv.json`: the modified CIGRE MV network with 15 buses, two feeders, tie
switches, breakers and PV. The figure itself is not included.

```bash
uv run scripts/annotate.py netlist examples/cigre_mv.json
uv run scripts/annotate.py cetz examples/cigre_mv.json -o cigre.typ
```
