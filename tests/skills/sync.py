"""Regenerate the parts of the drawing skill that are copied from the package.

    python3 tests/skills/sync.py

Writes the defaults table into symbol-catalog.md and copies the example recipe.
test_drawing_skill.py fails when either is out of date.
"""

import json
import re
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SKILL = ROOT / ".claude/skills/cetz-power-diagrams"
CATALOG = SKILL / "references/symbol-catalog.md"
RECIPE = ROOT / "docs/snippets/recipes/recipe-ieee9-dvpp.typ"
EXAMPLE = SKILL / "assets/recipe-ieee9-dvpp.typ"
BLOCK = re.compile(r"(<!-- defaults:start.*?-->\n).*?(<!-- defaults:end -->)", re.S)


def defaults_table():
    out = subprocess.run(
        ["typst", "query", "--root", ROOT, "tests/skills/defaults.typ", "<table>",
         "--field", "value", "--one"],
        cwd=ROOT, capture_output=True, text=True, check=True,
    )
    return json.loads(out.stdout)


def catalog_with_defaults():
    return BLOCK.sub(lambda m: m[1] + defaults_table() + "\n" + m[2], CATALOG.read_text())


if __name__ == "__main__":
    CATALOG.write_text(catalog_with_defaults())
    shutil.copyfile(RECIPE, EXAMPLE)
