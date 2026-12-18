#!/usr/bin/env python3
"""Run the in-game deterministic tests using a temporary Luanti user and world."""

from pathlib import Path
import os
import shutil
import subprocess
import sys
import tempfile


ROOT = Path(__file__).resolve().parents[1]
SUCCESS_MARKER = "Simulation, track and audio tests passed"


def main() -> int:
    executable = shutil.which("luanti") or shutil.which("minetest")
    if executable is None:
        print("Luanti is required; install Luanti 5.17 or newer and retry.", file=sys.stderr)
        return 1

    with tempfile.TemporaryDirectory(prefix="wooble-wheels-tests-") as temporary:
        user_dir = Path(temporary) / "user"
        game_dir = user_dir / ".minetest" / "games" / "wooble_wheels"
        world_dir = user_dir / ".minetest" / "worlds" / "test"
        game_dir.parent.mkdir(parents=True)
        world_dir.mkdir(parents=True)
        game_dir.symlink_to(ROOT, target_is_directory=True)
        (world_dir / "world.mt").write_text("gameid = wooble_wheels\n", encoding="utf-8")
        config = Path(temporary) / "test.conf"
        config.write_text("ww_run_tests = true\n", encoding="utf-8")

        command = [
            executable,
            "--server",
            "--gameid",
            "wooble_wheels",
            "--world",
            str(world_dir),
            "--config",
            str(config),
            "--logfile",
            "",
        ]
        environment = os.environ.copy()
        environment["HOME"] = str(user_dir)
        try:
            result = subprocess.run(
                command,
                cwd=ROOT,
                env=environment,
                text=True,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                timeout=180,
                check=False,
            )
        except subprocess.TimeoutExpired:
            print("Luanti tests timed out after 180 seconds.", file=sys.stderr)
            return 1

        print(result.stdout, end="" if result.stdout.endswith("\n") else "\n")
        if result.returncode != 0:
            print(f"Luanti exited with status {result.returncode}.", file=sys.stderr)
            return result.returncode
        if SUCCESS_MARKER not in result.stdout:
            print("Luanti exited without reporting that the tests passed.", file=sys.stderr)
            return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
