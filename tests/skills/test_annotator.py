"""The annotator, on drawings whose geometry is known."""

import json
import math
import re
import subprocess
import sys

import pytest
from PIL import Image, ImageDraw
from sync import ROOT

SCRIPTS = ROOT / ".claude/skills/oneline-diagram-annotator/scripts"
EXAMPLE = SCRIPTS.parent / "examples/cigre_mv.json"
sys.path.insert(0, str(SCRIPTS))

import topology  # noqa: E402
from annotate import main  # noqa: E402
from detect import detect  # noqa: E402
from export import _n, cetz, netlist, parse_label  # noqa: E402
from geometry import coverage, fit_circle, fit_segment, read_ink, skew  # noqa: E402
from refine import refine, report  # noqa: E402
from topology import Bus, Box, Line, Load, Machine, Switch, Topology, Transformer  # noqa: E402


def near(p, q, tolerance=2):
    return math.dist(p, q) <= tolerance


def ring(d, x, y, r):
    d.ellipse([x - r, y - r, x + r, y + r], outline="black", width=2)


@pytest.fixture
def figure(tmp_path):
    """Two stations: machine, bus A, transformer, bus B, a routed line, bus C, loads."""
    image = Image.new("RGB", (600, 500), "white")
    d = ImageDraw.Draw(image)
    for a, b in (((100, 100), (300, 100)), ((100, 300), (300, 300)), ((500, 250), (500, 400))):
        d.line([a, b], fill="black", width=7)
    ring(d, 200, 40, 20)
    d.line([(200, 60), (200, 100)], fill="black", width=2)
    d.line([(200, 100), (200, 168)], fill="black", width=2)
    ring(d, 200, 184, 16)
    ring(d, 200, 208, 16)
    d.line([(200, 224), (200, 300)], fill="black", width=2)
    d.line([(270, 300), (270, 350), (500, 350)], fill="black", width=2)
    d.line([(130, 300), (130, 330)], fill="black", width=2)
    d.polygon([(122, 330), (138, 330), (130, 346)], fill="black")
    d.line([(500, 380), (530, 380), (530, 400)], fill=(43, 123, 186), width=2)
    d.polygon([(522, 400), (538, 400), (530, 416)], fill=(43, 123, 186))
    path = tmp_path / "figure.png"
    image.save(path)
    return path


def test_detect_finds_everything(figure):
    topo, _ = detect(*read_ink(figure))
    assert len(topo.buses) == 3
    for bus, a, b in zip(topo.buses, ((100, 100), (500, 400), (100, 300)),
                         ((300, 100), (500, 250), (300, 300))):
        assert near(bus.a, a) and near(bus.b, b)
    (t,) = topo.transformers
    assert near(t.a, (200, 184)) and near(t.b, (200, 208)) and abs(t.r - 16) <= 1
    (m,) = topo.machines
    assert near(m.at, (200, 40)) and abs(m.r - 20) <= 1
    down, elbow = sorted(topo.loads, key=lambda load: load.at[0])
    assert near(down.at, (130, 300)) and near(down.tip, (130, 346), 3)
    assert near(elbow.at, (500, 380)) and near(elbow.tip, (530, 416), 3)
    assert topo.check() == []

    net = netlist(topo)
    assert net["problems"] == []
    (line,) = [b for b in net["branches"] if b["type"] == "line"]
    assert set(line["ends"]) == {"2", "3"}
    (branch,) = [b for b in net["branches"] if b["type"] == "transformer"]
    assert branch["ends"] == ["1", "3"]
    assert net["machines"] == [dict(name="G1", bus="1")]
    assert sorted(e["bus"] for e in net["loads"]) == ["2", "3"]


def test_detect_admits_what_it_cannot_see(tmp_path):
    image = Image.new("RGB", (300, 200), "white")
    ImageDraw.Draw(image).line([(50, 100), (250, 100)], fill="black", width=2)
    path = tmp_path / "thin.png"
    image.save(path)
    topo, notes = detect(*read_ink(path))
    assert topo.buses == [] and "no buses found" in notes[0]


@pytest.mark.parametrize("seed_y, drawn_y", [(97, 100), (109, 112)])
def test_fit_picks_one_of_two_close_bars(tmp_path, seed_y, drawn_y):
    image = Image.new("L", (300, 200), 255)
    d = ImageDraw.Draw(image)
    for y in (100, 112):
        d.line([(50, y), (250, y)], fill=0, width=5)
    path = tmp_path / "pair.png"
    image.save(path)
    a, b, _ = fit_segment(read_ink(path)[1], (60, seed_y), (240, seed_y))
    assert abs(a[1] - drawn_y) <= 1 and abs(b[1] - drawn_y) <= 1


def test_refine_follows_a_tilted_drawing(tmp_path):
    """Seeds are level; the drawing is not."""
    image = Image.new("L", (500, 300), 255)
    d = ImageDraw.Draw(image)
    d.line([(100, 100), (300, 114)], fill=0, width=7)
    d.line([(150, 103), (145, 250)], fill=0, width=2)
    d.line([(60, 245), (260, 259)], fill=0, width=7)
    path = tmp_path / "tilted.png"
    image.save(path)
    _, ink = read_ink(path)
    topo = Topology(size=(500, 300),
                    buses=[Bus("A", (110, 107), (290, 107)), Bus("B", (70, 252), (250, 252))],
                    lines=[Line([(148, 107), (148, 252)])])
    before = report(ink, topo)[0][0]
    refine(ink, topo)
    assert near(topo.buses[0].a, (100, 100), 3) and near(topo.buses[0].b, (300, 114), 3)
    assert near(topo.lines[0].points[0], (150, 103)) and near(topo.lines[0].points[1], (145, 251))
    after = report(ink, topo)[0][0]
    assert after > 0.97 > before
    assert all(topo.buses[i].distance(topo.lines[0].points[i]) < 0.5 for i in (0, 1))


def test_a_line_in_the_same_direction_does_not_lengthen_a_bus(tmp_path):
    image = Image.new("L", (400, 100), 255)
    d = ImageDraw.Draw(image)
    d.line([(100, 50), (200, 50)], fill=0, width=7)
    d.line([(200, 50), (350, 50)], fill=0, width=2)
    path = tmp_path / "inline.png"
    image.save(path)
    topo = Topology(size=(400, 100), buses=[Bus("A", (120, 52), (180, 52))])
    refine(read_ink(path)[1], topo)
    assert near(topo.buses[0].a, (100, 50), 2) and near(topo.buses[0].b, (200, 50), 2)


def test_fit_circle(figure):
    _, ink = read_ink(figure)
    x, y, r = fit_circle(ink, 204, 37, 17)
    assert near((x, y), (200, 40)) and abs(r - 20) <= 1


@pytest.mark.parametrize("angle", [-2.5, 0, 1.4])
def test_skew(figure, tmp_path, angle):
    turned = tmp_path / "turned.png"
    with Image.open(figure) as image:
        image.rotate(angle, Image.BICUBIC, expand=True, fillcolor="white").save(turned)
    assert abs(skew(read_ink(turned)[1]) - angle) <= 0.2


def test_deskew_then_detect(figure, tmp_path):
    turned, straight, net = (tmp_path / n for n in ("turned.png", "straight.png", "net.json"))
    with Image.open(figure) as image:
        image.rotate(2, Image.BICUBIC, expand=True, fillcolor="white").save(turned)
    main(["deskew", str(turned), "-o", str(straight)])
    main(["detect", str(straight), "-o", str(net)])
    topo = topology.load(net)
    assert [b.horizontal for b in topo.buses].count(True) == 2 and len(topo.buses) == 3
    assert len(topo.transformers) == 1 and len(topo.loads) == 2


def full_topology():
    return Topology(
        size=(400, 300),
        buses=[Bus("A", (50, 50), (350, 50)), Bus("B", (50, 200), (350, 200))],
        lines=[Line([(100, 50), (100, 200)], "2.8 km"),
               Line([(300, 50), (300, 100)]), Line([(300, 150), (300, 200)])],
        transformers=[Transformer("T1", (300, 115), (300, 135), 15)],
        machines=[Machine("G1", (200, 20), 15)],
        loads=[Load("L1", (150, 200), (150, 240)), Load("L2", (250, 200), (280, 170), "up")],
        switches=[Switch("S1", (100, 120), lean="\\"), Switch("Q1", (300, 80), "breaker")],
        boxes=[Box("PV", (60, 210), (80, 240), "pv")],
    )


def test_json_round_trip(tmp_path):
    topo = full_topology()
    topology.save(topo, tmp_path / "net.json")
    assert topology.load(tmp_path / "net.json") == topo


def test_json_rejects_misspelled_keys(tmp_path):
    path = tmp_path / "net.json"
    path.write_text(json.dumps(dict(size=[9, 9], buses=[dict(name="A", a=[0, 0], c=[1, 1])])))
    with pytest.raises(ValueError, match="keys other than"):
        topology.load(path)


def test_check_reports_mistakes():
    topo = full_topology()
    topo.lines.append(Line([(50, 50), (20, 280)]))
    topo.switches.append(Switch("S1", (10, 10)))
    text = "\n".join(topo.check())
    for part in ("'S1' is used more than once", "ends at nothing", "on the tip of bus A",
                 "switch S1 is on no line"):
        assert part in text


def test_netlist():
    net = netlist(full_topology())
    line, transformer = net["branches"]
    assert line == dict(type="line", ends=["A", "B"], label="2.8 km", km=2.8, switches=["S1"])
    assert transformer["ends"] == ["A", "B"]


def test_numbers_keep_their_zeros():
    assert [_n(v, 1) for v in (800, 0.5, -0.01, 12.34)] == ["800", "0.5", "0", "12.3"]
    assert _n(720.0, 0) == "720"


@pytest.mark.parametrize("label, values", [
    ("0.002 + j0.025 pu", dict(r=0.002, x=0.025)),
    ("j 0,4", dict(r=0, x=0.4)),
    ("1-j2", dict(r=1, x=-2)),
    ("35 m", dict(km=0.035)),
    ("2.8km", dict(km=2.8)),
    ("400 MW", {}),
])
def test_labels(label, values):
    assert parse_label(label) == pytest.approx(values)


def test_overlay_is_written(figure, tmp_path):
    net, overlay = tmp_path / "net.json", tmp_path / "overlay.png"
    main(["detect", str(figure), "-o", str(net)])
    main(["render", str(figure), str(net), "-o", str(overlay)])
    with Image.open(overlay) as image:
        assert image.size == (600, 500)
        assert image.getpixel((150, 100)) == (230, 159, 0)  # the colour of a bus


def typst(source, out, *options):
    result = subprocess.run(["typst", "compile", "--root", ROOT, *options, "-", out],
                            cwd=ROOT, input=source, capture_output=True, text=True)
    assert result.returncode == 0, result.stderr


@pytest.mark.parametrize("topo", [full_topology(), topology.load(EXAMPLE)], ids=["all", "cigre"])
def test_cetz_export_compiles(topo, tmp_path):
    source = cetz(topo)
    typst(source, tmp_path / "out.svg")
    for group in ("buses", "transformers", "machines", "loads", "switches", "boxes"):
        for element in getattr(topo, group):
            assert f'{element.name}"' in source


DIAGRAM = """
#import "/src/lib.typ": *
#set page(width: 10cm, height: 8cm, margin: 0pt)
#diagram(length: 1cm, {
  cetz.draw.rect((0, 0), (10, 8), stroke: none)
  for (n, a, b) in %s { bus(n, a, b) }
  link("a", "b")
  transformer("t", bus-frac("a", 0.8), bus-at("c", bus-frac("a", 0.8)), radius: 0.25, distance: 0.2)
  link("b", "d", from: 0.8, to: 0.3)
  load("l1", bus-frac("b", 0.2), on: "b", size: 0.25, lead: 0.3)
  load("l2", bus-frac("d", 0.2), on: "d", size: 0.25, lead: 0.3, elbow: 0.4)
})
"""
BUSES = {"a": ((1, 7), (8, 7)), "b": ((2, 4), (6.5, 4)), "c": ((6, 4.6), (9, 4.6)), "d": ((8, 1), (8, 3))}


def test_from_drawing_to_drawing(tmp_path):
    """Render, detect, refine, export, render again: the buses stay within 2 pixels."""
    ppi, per_cm = 254, 100
    table = "(" + ", ".join(f'("{n}", {a}, {b})' for n, (a, b) in BUSES.items()) + ")"
    first, second, net = tmp_path / "1.png", tmp_path / "2.png", tmp_path / "net.json"
    typst(DIAGRAM % table, first, "--ppi", str(ppi))
    main(["detect", str(first), "-o", str(net)])
    main(["refine", str(first), str(net)])
    topo = topology.load(net)

    def check(topo):
        truth = [tuple((x * per_cm, (8 - y) * per_cm) for x, y in ends) for ends in BUSES.values()]
        assert len(topo.buses) == len(truth)
        for a, b in truth:
            assert any(near(bus.a, a) and near(bus.b, b) for bus in topo.buses), (a, b)
        assert len(topo.transformers) == 1 and len(topo.loads) == 2
        joined = [{topo.bus_at(ln.points[i]) and topo.bus_at(ln.points[i]).name for i in (0, -1)}
                  for ln in topo.lines]
        assert sum(None not in ends and len(ends) == 2 for ends in joined) == 2

    check(topo)
    # The same page and scale, so the second image should match the first.
    source = cetz(topo, scale=1 / per_cm)
    source = source.replace("margin: 10pt, width: auto, height: auto", "margin: 0pt, width: 10cm, height: 8cm")
    source = source.replace("  // Buses", "  cetz.draw.rect((0, 0), (10, 8), stroke: none)\n  // Buses", 1)
    typst(source, second, "--ppi", str(ppi))
    image, ink = read_ink(second)
    check(detect(image, ink)[0])
    for bus in topo.buses:
        assert coverage(ink, [bus.a, bus.b]) > 0.97


def test_documented_file_and_commands_are_valid(tmp_path):
    skill = SCRIPTS.parent
    text = (skill / "references/network-file.md").read_text()
    path = tmp_path / "net.json"
    path.write_text(re.search(r"```json\n(.*?)```", text, re.S)[1])
    topology.load(path)
    text += (skill / "SKILL.md").read_text()
    commands = re.findall(r"uv run scripts/annotate.py (\w+)", text)
    assert set(commands) == {"detect", "refine", "render", "netlist", "cetz"}
    for command in {*commands, "deskew"}:
        with pytest.raises(SystemExit) as stop:
            main([command, "--help"])
        assert stop.value.code == 0
