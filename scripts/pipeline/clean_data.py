"""Stop until raw provider files are present and cleaning rules are implemented."""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT))

from src.settings import require_raw_inputs, stop_until_implemented  # noqa: E402


def main() -> None:
    require_raw_inputs()
    stop_until_implemented(stage="scripts/pipeline/clean_data.py")


if __name__ == "__main__":
    main()
