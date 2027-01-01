#!/usr/bin/env bash
# Run the tests of the Claude skills. Needs typst and uv (or an environment with
# pytest, numpy, scipy and Pillow).
set -euo pipefail
cd "$(dirname "$0")/../.."
if command -v uv >/dev/null; then
  exec uv run --quiet --no-project --with pytest --with-requirements \
    .claude/skills/oneline-diagram-annotator/requirements.txt \
    python -m pytest -q -p no:cacheprovider tests/skills "$@"
fi
exec python3 -m pytest -q -p no:cacheprovider tests/skills "$@"
