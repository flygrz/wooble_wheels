#!/usr/bin/env python3
"""Verify that every distributed media file is named in the asset credits."""

from pathlib import Path
import re
import sys


ROOT = Path(__file__).resolve().parents[1]
CREDITS = ROOT / "docs" / "ASSET_CREDITS.md"
ASSET_DIRS = (
    ROOT / "menu",
    ROOT / "mods" / "ww_race" / "models",
    ROOT / "mods" / "ww_race" / "sounds",
    ROOT / "mods" / "ww_race" / "textures",
)


def main() -> int:
    credits = CREDITS.read_text(encoding="utf-8")
    missing = [
        path.relative_to(ROOT).as_posix()
        for directory in ASSET_DIRS
        for path in sorted(directory.iterdir())
        if path.is_file() and not re.search(
            rf"(?<![A-Za-z0-9_.-]){re.escape(path.name)}(?![A-Za-z0-9_.-])",
            credits,
        )
    ]
    if missing:
        print("Assets missing from docs/ASSET_CREDITS.md:", file=sys.stderr)
        for filename in missing:
            print(f"  {filename}", file=sys.stderr)
        return 1
    print("Asset credit coverage passed.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
