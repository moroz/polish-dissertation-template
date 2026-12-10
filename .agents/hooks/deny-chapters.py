"""PreToolUse hook (Antigravity): keep agents out of this repository's src/chapters/.

Same rules as .claude/hooks/deny-chapters.py:
- file tools: denied when the target resolves inside this project's
  src/chapters/; other repositories' chapters are allowed;
- shell commands: denied when they refer to src/chapters, including split
  spellings ('chap' + 'ters', os.path.join('src', 'chapters')), unless every
  reference is a literal path that resolves outside this project.
Agents read chapters with read_file, which this hook does not block.

Replies with {"decision": "allow" | "deny" | "ask"} on stdout.
"""

import json
import os
import re
import sys

SPLIT_RE = re.compile(r"src[\W_]{0,8}chap\W{0,6}ters", re.IGNORECASE)
LITERAL_RE = re.compile(r"""(?:^|[\s'"=(])([^\s'"=(]*src[\\/]+chapters)(?=[\\/\s'")]|$)""", re.IGNORECASE)


def decide(decision: str, reason: str | None = None) -> None:
    out = {"decision": decision}
    if reason:
        out["reason"] = reason
    print(json.dumps(out))
    sys.exit(0)


def inside(path: str, directory: str) -> bool:
    path, directory = os.path.realpath(path), os.path.realpath(directory)
    return path == directory or path.startswith(directory + os.sep)


def resolve(path: str, cwd: str) -> str:
    path = os.path.expanduser(path)
    return os.path.normpath(path if os.path.isabs(path) else os.path.join(cwd, path))


def command_touches_chapters(cmd: str, cwd: str, protected: str) -> bool:
    normalized = re.sub(r"""['"]\s*[+,]?\s*['"]""", "", cmd)
    if not (SPLIT_RE.search(normalized) or SPLIT_RE.search(cmd)):
        return False
    literals = LITERAL_RE.findall(cmd)
    pieces = len(SPLIT_RE.findall(normalized))
    resolvable = all("$" not in p and "%" not in p for p in literals)
    if literals and len(literals) == pieces and resolvable:
        return any(inside(resolve(p, cwd), protected) for p in literals)
    return True


def main() -> None:
    raw = sys.stdin.read().strip()
    if not raw:
        decide("ask")

    payload = json.loads(raw)
    tool_args = payload.get("toolCall", {}).get("args", {})
    cwd = payload.get("cwd") or os.getcwd()
    protected = os.path.join(os.path.realpath(cwd), "src", "chapters")

    target = tool_args.get("Path") or tool_args.get("TargetFile")
    if target:
        if inside(resolve(target, cwd), protected):
            decide(
                "deny",
                "Blocked: src/chapters/ is strictly read-only. "
                "Leave feedback in agents/ or chat instead.",
            )
        decide("allow")

    cmd = tool_args.get("CommandLine", "")
    if cmd and command_touches_chapters(cmd, cwd, protected):
        decide(
            "deny",
            "Blocked: shell commands referring to this project's src/chapters/ "
            "are prohibited, however the path is spelled. Use read_file to "
            "inspect chapters. Do not work around this hook; ask the user.",
        )

    decide("ask")


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except Exception:
        print('{"decision":"ask"}')
