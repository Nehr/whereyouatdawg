"""Run the addon's Lua test suites and report their results."""

from pathlib import Path
from shutil import which
from subprocess import PIPE, STDOUT, run
import sys


SUITES = (
    ("General zone distance", "zone_distance_test.lua"),
    ("Zone and activity lookup", "zone_lookup_test.lua"),
    ("Gnomeregan shortcut", "gnomeregan_test.lua"),
    ("Scarlet Monastery tests", "scarlet_monastery_test.lua"),
    ("Group Finder hooks", "group_finder_hooks_test.lua"),
)


def main():
    lua = which("lua")
    if lua is None:
        print("Lua was not found on PATH. Install Lua and open a fresh terminal.", file=sys.stderr)
        return 1

    repo = Path(__file__).resolve().parents[1]
    failed = False
    for name, filename in SUITES:
        result = run(
            [lua, f"tests/{filename}"],
            cwd=repo,
            stdout=PIPE,
            stderr=STDOUT,
            text=True,
            errors="replace",
        )
        if result.returncode == 0:
            print(f"{name}: passed", flush=True)
        else:
            failed = True
            print(f"{name}: failed", flush=True)
            if result.stdout:
                print(result.stdout.rstrip(), file=sys.stderr)

    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
