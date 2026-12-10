import json
import os
import re
import sys

CHAPTERS_RE = re.compile(r"(^|[\\/])src[\\/]chapters([\\/]|$)", re.IGNORECASE)


def main() -> None:
    raw = sys.stdin.read().strip()
    if not raw:
        return

    data = json.loads(raw)
    tool_input = data.get("tool_input", {})
    cwd = data.get("cwd") or os.getcwd()

    file_path = tool_input.get("file_path")
    if file_path:
        full = os.path.normpath(
            file_path if os.path.isabs(file_path) else os.path.join(cwd, file_path)
        )
        if CHAPTERS_RE.search(full):
            print("Blocked: src/chapters/ is strictly read-only.", file=sys.stderr)
            sys.exit(2)

    cmd = tool_input.get("command", "")
    if cmd and re.search(r"src[\\/]chapters", cmd, re.IGNORECASE):
        print(
            "Blocked: shell commands referencing src/chapters/ are prohibited.",
            file=sys.stderr,
        )
        sys.exit(2)


if __name__ == "__main__":
    main()
