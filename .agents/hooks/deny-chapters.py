import json
import os
import re
import sys

CHAPTERS_RE = re.compile(r"(^|[\\/])src[\\/]chapters([\\/]|$)", re.IGNORECASE)


def deny(reason: str) -> None:
    print(json.dumps({"decision": "deny", "reason": reason}))
    sys.exit(0)


def main() -> None:
    raw = sys.stdin.read().strip()
    if not raw:
        print('{"decision":"ask"}')
        return

    payload = json.loads(raw)
    tool_args = payload.get("toolCall", {}).get("args", {})
    cwd = payload.get("cwd") or os.getcwd()

    target = tool_args.get("Path") or tool_args.get("TargetFile")
    if target:
        full = os.path.normpath(
            target if os.path.isabs(target) else os.path.join(cwd, target)
        )
        if CHAPTERS_RE.search(full):
            deny(
                "Blocked: src/chapters/ is strictly read-only. "
                "Leave feedback in agents/ or chat instead."
            )
        print('{"decision":"allow"}')
        return

    cmd = tool_args.get("CommandLine", "")
    if cmd and re.search(r"src[\\/]chapters", cmd, re.IGNORECASE):
        deny(
            "Blocked: shell commands referencing src/chapters/ are prohibited. "
            "Use read_file to inspect chapters."
        )

    print('{"decision":"ask"}')


if __name__ == "__main__":
    try:
        main()
    except Exception:
        print('{"decision":"ask"}')
