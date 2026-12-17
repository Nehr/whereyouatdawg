"""Run all Lua suites and Python unit tests, reporting failures together."""

from pathlib import Path
from shutil import which
from subprocess import PIPE, STDOUT, run
import sys
import unittest


def main():
    repo = Path(__file__).resolve().parents[1]
    tests = repo / "tests"
    python_tests = unittest.defaultTestLoader.discover(str(tests))
    failed = False
    if python_tests.countTestCases():
        failed = not unittest.TextTestRunner().run(python_tests).wasSuccessful()

    lua = which("lua")
    if lua is None:
        print("Lua was not found on PATH. Install Lua and open a fresh terminal.", file=sys.stderr)
        return 1

    suites = sorted(tests.glob("*_test.lua"))
    if not suites:
        print("No Lua test suites found.", file=sys.stderr)
        return 1

    for suite in suites:
        result = run(
            [lua, str(suite.relative_to(repo))],
            cwd=repo,
            stdout=PIPE,
            stderr=STDOUT,
            text=True,
            errors="replace",
        )
        if result.returncode == 0:
            print(f"{suite.name}: passed", flush=True)
        else:
            failed = True
            print(f"{suite.name}: failed", flush=True)
            if result.stdout:
                print(result.stdout.rstrip(), file=sys.stderr)

    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
