#!/usr/bin/env bash
# Publie les paquets Valhalla sur une release GitHub dédiée et regénère le
# catalogue `valhalla-regions.json` utilisé par l'app iOS.
#
#   ./scripts/publish_valhalla_regions.sh --dir dist/valhalla
#
# Prérequis : gh authentifié (GH_TOKEN ou `gh auth login`).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIR="$ROOT/dist/valhalla"
TAG="${VALHALLA_RELEASE_TAG:-valhalla-tiles}"
MERGE=0
# Les tuiles publiques vivent dans un dépôt séparé de l'application privée.
export GH_REPO="${VALHALLA_RELEASE_REPO:-${GH_REPO:-tib0s/azimut-tiles}}"

usage() {
  cat <<'EOF'
Publie les paquets Valhalla et le catalogue sur GitHub.

  --dir DOSSIER   dossier contenant les fichiers <zone>.zip et <zone>.json
  --tag TAG       étiquette de release (défaut : valhalla-tiles)
  --merge         conserver les zones déjà publiées dans le catalogue

Le dépôt cible est VALHALLA_RELEASE_REPO (défaut : tib0s/azimut-tiles).
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --dir) DIR="${2:?dossier manquant}"; shift 2 ;;
    --tag) TAG="${2:?étiquette manquante}"; shift 2 ;;
    --merge) MERGE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "option inconnue : $1" >&2; usage >&2; exit 2 ;;
  esac
done

command -v gh >/dev/null || { echo "GitHub CLI (gh) est requis" >&2; exit 1; }
[[ -d "$DIR" ]] || { echo "dossier introuvable : $DIR" >&2; exit 1; }
PACKS=()
while IFS= read -r pack; do
  PACKS+=("$pack")
done < <(find "$DIR" -maxdepth 1 -name '*.zip' -print | sort)
[[ ${#PACKS[@]} -gt 0 ]] || { echo "aucun paquet .zip dans $DIR" >&2; exit 1; }

TMP=""
if (( MERGE )) && gh release view "$TAG" >/dev/null 2>&1; then
  TMP="$(mktemp -d)"
  trap 'rm -rf "$TMP"' EXIT
  gh release download "$TAG" --pattern valhalla-regions.json --dir "$TMP" --clobber \
    >/dev/null 2>&1 || true
fi

python3 - "$DIR" "$TMP" <<'PY'
import json
import sys
from pathlib import Path

directory = Path(sys.argv[1])
entries = []
for pack in sorted(directory.glob("*.zip")):
    meta = directory / f"{pack.stem}.json"
    entry = json.loads(meta.read_text("utf-8")) if meta.is_file() else {"id": pack.stem}
    entry.setdefault("id", pack.stem)
    entries.append(entry)
existing = {}
if len(sys.argv) > 2 and sys.argv[2]:
    source = Path(sys.argv[2]) / "valhalla-regions.json"
    if source.is_file():
        payload = json.loads(source.read_text("utf-8"))
        for entry in payload.get("regions", []):
            if isinstance(entry, dict) and entry.get("id"):
                existing[str(entry["id"])] = entry
for entry in entries:
    existing[str(entry["id"])] = entry
(directory / "valhalla-regions.json").write_text(
    json.dumps({"regions": list(existing.values())}, ensure_ascii=False, indent=2) + "\n",
    "utf-8",
)
PY

if ! gh release view "$TAG" >/dev/null 2>&1; then
  # La release des tuiles ne doit pas devenir « latest » : source.json de
  # l'app iOS est publié sur les releases de version.
  gh release create "$TAG" --title "Tuiles Valhalla" --latest=false \
    --notes "Paquets de routage Valhalla hors ligne pour Azimut iOS."
fi
gh release edit "$TAG" --latest=false >/dev/null 2>&1 || true
gh release upload "$TAG" "$DIR"/*.zip "$DIR/valhalla-regions.json" --clobber
echo "Catalogue : $(gh release view "$TAG" --json assets --jq '.assets[] | select(.name=="valhalla-regions.json") | .url')"
