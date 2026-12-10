"""PreToolUse hook (Claude Code): keep agents out of this repository's src/chapters/.

- Edit/Write: blocked when the target resolves inside this project's
  src/chapters/. Chapters of *other* repositories are not this hook's concern.
- Bash/PowerShell: blocked when the command refers to src/chapters, including
  when the path is split into pieces ('chap' + 'ters', os.path.join('src',
  'chapters'), Path("src") / "chapters"). A literal path that clearly resolves
  outside this project is allowed; anything unresolvable (variables, pieces)
  is blocked. Agents read chapters with the Read tool, which this hook allows.

Exit code 2 blocks the call and shows stderr to the agent.
"""

import json
import os
import re
import sys

# Separators an agent might put between the pieces of a split path:
# quotes, +, commas, slashes, parentheses, spaces.
SPLIT_RE = re.compile(r"src[\W_]{0,8}chap\W{0,6}ters", re.IGNORECASE)
LITERAL_RE = re.compile(r"""(?:^|[\s'"=(])([^\s'"=(]*src[\\/]+chapters)(?=[\\/\s'")]|$)""", re.IGNORECASE)


def project_root(data: dict) -> str:
    root = os.environ.get("CLAUDE_PROJECT_DIR") or data.get("cwd") or os.getcwd()
    return os.path.realpath(root)


def inside(path: str, directory: str) -> bool:
    path, directory = os.path.realpath(path), os.path.realpath(directory)
    return path == directory or path.startswith(directory + os.sep)


def resolve(path: str, cwd: str) -> str:
    path = os.path.expanduser(path)
    return os.path.normpath(path if os.path.isabs(path) else os.path.join(cwd, path))


def block(message: str) -> None:
    print(message, file=sys.stderr)
    sys.exit(2)


def check_command(cmd: str, cwd: str, protected: str) -> None:
    normalized = re.sub(r"""['"]\s*[+,]?\s*['"]""", "", cmd)  # 'chap'+'ters', "a""b"
    if not (SPLIT_RE.search(normalized) or SPLIT_RE.search(cmd)):
        return
    literals = LITERAL_RE.findall(cmd)
    pieces = len(SPLIT_RE.findall(normalized))
    resolvable = all("$" not in p and "%" not in p for p in literals)
    if literals and len(literals) == pieces and resolvable:
        if not any(inside(resolve(p, cwd), protected) for p in literals):
            return  # every reference is a literal path in another project
    block(
        "Blocked: shell commands referring to this project's src/chapters/ are "
        "prohibited, however the path is spelled. Read chapters with the Read "
        "tool. Do not work around this hook; if you need more, ask the user."
    )


def main() -> None:
    raw = sys.stdin.read().strip()
    if not raw:
        return
    data = json.loads(raw)
    tool_input = data.get("tool_input", {})
    cwd = data.get("cwd") or os.getcwd()
    protected = os.path.join(project_root(data), "src", "chapters")

    file_path = tool_input.get("file_path")
    if file_path and inside(resolve(file_path, cwd), protected):
        block("Blocked: src/chapters/ is strictly read-only.")

    cmd = tool_input.get("command", "")
    if cmd:
        check_command(cmd, cwd, protected)


if __name__ == "__main__":
    main()
