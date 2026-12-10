# /// script
# requires-python = ">=3.11"
# ///
"""Download the Noto Serif CJK fonts the template needs for Chinese, Japanese
and Korean text into src/layout/fonts/cjk/ (git-ignored: ~66 MB).

The files come from a pinned commit of notofonts/noto-cjk and are checked
against SHA-256 sums, so every machine typesets with the same fonts. Files
already present with the right checksum are skipped, so this is cheap to run
before every build.
"""

import hashlib
import sys
import urllib.request
from pathlib import Path

COMMIT = "f8d157532fbfaeda587e826d4cd5b21a49186f7c"
BASE = f"https://raw.githubusercontent.com/notofonts/noto-cjk/{COMMIT}"

# Order matters for the font fallback chain in src/layout/template.typ:
# TC (traditional) first, SC fills simplified forms, JP the shinjitai, KR hangul.
FONTS = {
    "Serif/SubsetOTF/TC/NotoSerifTC-Regular.otf": "63515eb0622d589a2f4062e8757c598b3da3bffd053f69abd181c210158ef10c",
    "Serif/SubsetOTF/TC/NotoSerifTC-Bold.otf": "3ca2b3294ec84b795d0a45695e78e3612a44dce50f9fc776cd40206340a5768d",
    "Serif/SubsetOTF/SC/NotoSerifSC-Regular.otf": "e8f396decc1f0963a016a989c3d8852e863d1350996f573860a80767c83a1cd3",
    "Serif/SubsetOTF/SC/NotoSerifSC-Bold.otf": "24693d48bdb9152f0a06b02af625638a1097abd6de4010ebba027f6e82710527",
    "Serif/SubsetOTF/JP/NotoSerifJP-Regular.otf": "2c9a12dbd4f2408c4610c7ee84a108b62d7236c3775baed618c64d9cb44b2f04",
    "Serif/SubsetOTF/JP/NotoSerifJP-Bold.otf": "1e03488a0d5e819f07fcd74f54703a7961ba466d3ae900f8a2a730541e6d4543",
    "Serif/SubsetOTF/KR/NotoSerifKR-Regular.otf": "5ea012e15cb7eacc1f680aee1703f3b164791b1443ea3e52b65080cca5d179cf",
    "Serif/SubsetOTF/KR/NotoSerifKR-Bold.otf": "263408609ef416d597718ea91055379867d3e7086fa32f049996995d4e715e55",
}
LICENSE = "Serif/LICENSE"

DEST = Path(__file__).resolve().parents[2] / "src" / "layout" / "fonts" / "cjk"


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def download(remote: str, target: Path) -> None:
    tmp = target.with_suffix(target.suffix + ".part")
    with urllib.request.urlopen(f"{BASE}/{remote}") as resp, tmp.open("wb") as out:
        while chunk := resp.read(1 << 20):
            out.write(chunk)
    tmp.replace(target)


def main() -> int:
    DEST.mkdir(parents=True, exist_ok=True)
    failed = False
    for remote, digest in FONTS.items():
        target = DEST / Path(remote).name
        if target.exists() and sha256(target) == digest:
            continue
        print(f"Downloading {target.name} ...", flush=True)
        download(remote, target)
        if sha256(target) != digest:
            print(f"Checksum mismatch for {target.name}; removed.", file=sys.stderr)
            target.unlink()
            failed = True
    license_file = DEST / "LICENSE-noto-cjk.txt"
    if not license_file.exists():
        download(LICENSE, license_file)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
