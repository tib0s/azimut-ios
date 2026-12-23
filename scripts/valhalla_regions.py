#!/usr/bin/env python3
"""Liste les zones Valhalla françaises pour le workflow GitHub.

Sortie JSON compatible avec ``strategy.matrix`` :

    {"include": [{"id": "alsace", "label": "Alsace", "pbf": "...", ...}]}

Sans ``--ids`` (ou avec ``all``), toutes les zones sont renvoyées.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))

from valhalla_catalog import REGIONS, REGIONS_BY_ID  # noqa: E402


def _selected(raw: str) -> list:
    names = [
        name.strip().lower() for name in raw.replace(" ", ",").split(",") if name.strip()
    ]
    if not names or names == ["all"]:
        return list(REGIONS)
    unknown = [name for name in names if name not in REGIONS_BY_ID]
    if unknown:
        raise SystemExit(f"zones inconnues : {', '.join(unknown)}")
    return [REGIONS_BY_ID[name] for name in dict.fromkeys(names)]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--ids",
        default="all",
        help="identifiants séparés par des virgules (défaut : all)",
    )
    args = parser.parse_args()
    include = [
        {
            "id": region.id,
            "label": region.label,
            "group": region.group,
            "bbox": list(region.bbox),
            "pbf": region.pbf_url,
        }
        for region in _selected(args.ids)
    ]
    json.dump({"include": include}, sys.stdout, ensure_ascii=False, separators=(",", ":"))
    sys.stdout.write("\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
