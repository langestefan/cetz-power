"""The drawing skill must match the package: exports, defaults, examples."""

import re
import subprocess
from concurrent.futures import ThreadPoolExecutor

from sync import CATALOG, EXAMPLE, RECIPE, ROOT, SKILL, catalog_with_defaults

DOCS = [SKILL / "SKILL.md", *sorted((SKILL / "references").glob("*.md"))]


def exports():
    lib = (ROOT / "src/lib.typ").read_text()
    names = set()
    for imported in re.findall(r'^#import "[^"]+": (.+)$', lib, re.M):
        for item in imported.split(","):
            names.add(item.split(" as ")[-1].strip())
    return names


def code_spans(text):
    """Inline code and code blocks: what the text presents as code."""
    return re.findall(r"```.*?\n(.*?)```", text, re.S) + re.findall(r"`([^`\n]+)`", text)


def test_catalog_lists_every_export():
    text = CATALOG.read_text()
    prose = text[: text.index("## Defaults")]
    missing = {n for n in exports() if not re.search(rf"`{re.escape(n)}[`(]", prose)}
    assert not missing


def test_skill_calls_only_existing_functions():
    known = exports()
    # Typst built-ins, CeTZ, closures defined in the examples, label of a table.
    other = {"rgb", "luma", "set-style", "content", "range", "set", "P", "sym", "lv-drop",
             "page", "text", "for", "in", "name"}
    unknown = {}
    for doc in DOCS:
        for code in code_spans(re.sub(r"```bash.*?```", "", doc.read_text(), flags=re.S)):
            code = re.sub(r"//.*", "", code)
            for name in re.findall(r"(?<![\w.-])([a-zA-Z][\w-]*)\(", code):
                if name not in known | other:
                    unknown.setdefault(doc.name, set()).add(name)
    assert not unknown


def test_defaults_table_is_current():
    assert CATALOG.read_text() == catalog_with_defaults(), "run tests/skills/sync.py"


def test_bundled_example_is_the_recipe():
    assert EXAMPLE.read_bytes() == RECIPE.read_bytes(), "run tests/skills/sync.py"


def compile_error(source, name, out):
    """Compile `source` inside the repository root, without writing to it."""
    result = subprocess.run(
        ["typst", "compile", "--root", ROOT, "-", out / f"{name}.svg"],
        cwd=ROOT, input=source, capture_output=True, text=True,
    )
    return f"{name}:\n{result.stderr}" if result.returncode else None


def test_examples_compile(tmp_path):
    """```typst blocks are complete files; ```typc blocks are checked fragments."""
    jobs = []
    for doc in DOCS:
        for i, code in enumerate(re.findall(r"```typst\n(.*?)```", doc.read_text(), re.S)):
            jobs.append((code, f"{doc.stem}-{i}"))
    assert len(jobs) >= 3
    jobs.append((EXAMPLE.read_text(), "example"))
    with ThreadPoolExecutor() as pool:
        errors = list(pool.map(lambda job: compile_error(*job, tmp_path), jobs))
    assert not [e for e in errors if e]


# What the fragments refer to, so they can be compiled as they stand.
SCENE = """
#import "/src/lib.typ": *
#diagram({
  for (i, n) in ("b1", "b2", "b3", "b4", "b5", "b6").enumerate() {
    bus(n, (i * 4, calc.rem(i, 2) * 2), length: 3)
  }
  bus("a-5", (0, 9), angle: 90deg, length: 1)
  bus("t9", (30, 5), angle: 90deg, length: 1)
  bus("a12", (30, 0), angle: 90deg, length: 1)
  machine("wind", (40, 0), [w])
  let (a, b) = ((50, 0), (53, 0))
  %s
})
"""


def test_fragments_compile(tmp_path):
    jobs = []
    for doc in DOCS:
        for i, code in enumerate(re.findall(r"```typc\n(.*?)```", doc.read_text(), re.S)):
            jobs.append((SCENE % code, f"{doc.stem}-fragment-{i}"))
    assert jobs
    with ThreadPoolExecutor() as pool:
        errors = list(pool.map(lambda job: compile_error(*job, tmp_path), jobs))
    assert not [e for e in errors if e]
