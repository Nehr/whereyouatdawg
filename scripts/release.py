"""Build a local release only after all tests pass."""

import build_dist
import run_tests


if __name__ == "__main__":
    if run_tests.main() != 0:
        raise SystemExit("Release skipped because tests failed.")
    build_dist.main()
