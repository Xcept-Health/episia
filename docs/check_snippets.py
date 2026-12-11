"""
Run the Python examples of every documentation page, in page order, the way
a reader would copy them. Exits with an error if any example fails.

Examples marked "Needs access to a DHIS2 server" are skipped.

    python docs/check_snippets.py
"""

import contextlib
import io
import os
import re
import sys
import tempfile
import traceback
import warnings
from pathlib import Path

warnings.filterwarnings("ignore")

import matplotlib  # noqa: E402

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
import plotly.graph_objects as go  # noqa: E402
import plotly.io as pio  # noqa: E402

pio.renderers.default = "json"
go.Figure.show = lambda self, *a, **k: None  # no browser in CI
plt.show = lambda *a, **k: None

SKIP_MARK = "Needs access to a DHIS2 server"
BLOCK = re.compile(r"(?:^|\n)([^\n]*?)(::|\.\. code-block:: python)\s*\n((?:\n|[ \t]+[^\n]*\n)+)", re.M)


def code_blocks(text):
    for match in BLOCK.finditer(text):
        lead, kind, body = match.groups()
        if kind == "::" and lead.strip().startswith(".."):
            continue  # another directive (autoclass:: ...)
        lines = body.split("\n")
        indent = min((len(line) - len(line.lstrip()) for line in lines if line.strip()), default=0)
        code = "\n".join(line[indent:] for line in lines).strip("\n")
        if not code or code.lstrip().startswith(("$", "pip ", "git ", "python -m", "conda ")):
            continue
        if re.search(r"^\s*(:|\.\.)", code):
            continue
        try:
            compile(code, "<doc>", "exec")
        except SyntaxError:
            continue  # sample output or pseudo-code, not a runnable example
        yield code


def main(root):
    failures, total = [], 0
    for page in sorted(Path(root).rglob("*.rst")):
        namespace = {"__name__": "__main__"}
        cwd = os.getcwd()
        os.chdir(tempfile.mkdtemp())
        try:
            # a trailing newline so the last example of a page is read whole
            for i, code in enumerate(code_blocks(page.read_text(encoding="utf-8") + "\n")):
                if SKIP_MARK in code:
                    continue
                total += 1
                out = io.StringIO()
                try:
                    with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
                        exec(code, namespace)
                except Exception:
                    failures.append(f"{page.relative_to(root)} example {i + 1}:\n"
                                    + traceback.format_exc(limit=-1))
        finally:
            os.chdir(cwd)
    print(f"{total - len(failures)} / {total} documentation examples run")
    for failure in failures:
        print("\n" + failure)
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main(Path(__file__).parent / "source"))
