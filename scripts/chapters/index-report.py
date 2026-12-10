# /// script
# requires-python = ">=3.11"
# ///
"""Report how the index patterns in src/index.toml match the chapters.

Read-only: it never writes to the chapters. For each pattern it counts the
matches, then lists
  - patterns that match nothing (a typo, or an inflected form the pattern
    misses: `Gautama` does not match `Gautamy`);
  - case-only misses: text the pattern would match if case were ignored, which
    the case-sensitive index skips (`sutra Platformy` vs `Sutra Platformy`).

Usage: mise run index-report   (or: uv run scripts/chapters/index-report.py)
"""

import re
import sys
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CHAPTERS = ROOT / "src" / "chapters"
PATTERNS = ROOT / "src" / "index.toml"


def prepare(pattern: str) -> str:
    """Mirror _prepare in src/layout/index.typ."""
    pattern = re.sub(r"\(([^?])", r"(?:\1", pattern)
    return pattern.replace(" ", r"\s")


def strip_comments(text: str) -> str:
    """Blank out Typst comments, keeping line numbers intact."""
    text = re.sub(r"/\*.*?\*/", lambda m: re.sub(r"[^\n]", " ", m.group(0)), text, flags=re.S)
    text = re.sub(r"(?<!:)//[^\n]*", "", text)
    # Citation keys and labels are not text: @huineng-yampolsky-2012, <DingHui>.
    blank = lambda m: " " * len(m.group(0))
    return re.sub(r"@[\w:.-]+|<[\w:.-]+>", blank, text)


def line_of(text: str, pos: int) -> int:
    return text.count("\n", 0, pos) + 1


def main() -> int:
    terms = tomllib.loads(PATTERNS.read_text(encoding="utf-8"))["term"]
    files = sorted(CHAPTERS.glob("*.typ"))
    if not files:
        print(f"No chapters found in {CHAPTERS}", file=sys.stderr)
        return 1
    texts = {f.relative_to(ROOT).as_posix(): strip_comments(f.read_text(encoding="utf-8")) for f in files}

    unmatched = []
    case_misses = []
    print(f"{'hits':>5}  entry")
    for term in terms:
        pattern = term["pattern"]
        entry = term.get("entry", pattern)
        try:
            exact = re.compile(prepare(pattern))
            loose = re.compile(prepare(pattern), re.IGNORECASE)
        except re.error as e:
            print(f"  !!   {pattern!r}: invalid pattern ({e})")
            continue
        hits = 0
        for name, text in texts.items():
            exact_spans = {m.span() for m in exact.finditer(text)}
            hits += len(exact_spans)
            for m in loose.finditer(text):
                if m.span() not in exact_spans:
                    case_misses.append((name, line_of(text, m.start()), m.group(0), pattern))
        print(f"{hits:>5}  {entry}")
        if hits == 0:
            unmatched.append(pattern)

    if unmatched:
        print("\nPatterns that match nothing:")
        for p in unmatched:
            print(f"  {p}")
    if case_misses:
        print("\nMatches that differ only in case (not indexed):")
        for name, line, found, p in case_misses:
            print(f"  {name}:{line}: {found!r} (pattern {p!r})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
