#!/usr/bin/env bash
# Construit un paquet de tuiles Valhalla pour une zone, depuis un extrait OSM.
#
# Le paquet est un ZIP contenant le dossier `tiles/` produit par
# `valhalla_build_tiles`. L'app iOS le télécharge et l'extrait dans
# Application Support/valhalla/tiles.
#
#   ./scripts/build_valhalla_tiles.sh \
#     --pbf /tmp/alsace-latest.osm.pbf --id alsace
#
# Docker est requis. Le binaire valhalla est fourni par l'image officielle ;
# l'OSM peut être téléchargé depuis Geofabrik :
#   https://download.geofabrik.de/europe/france/alsace/alsace-latest.osm.pbf
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PBF=""
ID=""
OUTPUT="$ROOT/dist/valhalla"
IMAGE="${VALHALLA_DOCKER_IMAGE:-ghcr.io/valhalla/valhalla:latest}"
URL_BASE="${VALHALLA_PACK_URL_BASE:-https://github.com/tib0s/azimut-tiles/releases/download/valhalla-tiles}"

usage() {
  cat <<'EOF'
Construit un paquet de tuiles Valhalla (ZIP) pour l'app iOS.

  --pbf FICHIER    extrait OSM .osm.pbf
  --id IDENTIFIANT identifiant de la zone (ex. alsace)
  --output DOSSIER dossier de sortie (défaut : dist/valhalla)
  --image IMAGE    image Docker Valhalla (défaut : ghcr.io/valhalla/valhalla:latest)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --pbf) PBF="${2:?fichier pbf manquant}"; shift 2 ;;
    --id) ID="${2:?identifiant manquant}"; shift 2 ;;
    --output) OUTPUT="${2:?dossier manquant}"; shift 2 ;;
    --image) IMAGE="${2:?image manquante}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "option inconnue : $1" >&2; usage >&2; exit 2 ;;
  esac
done

[[ -n "$PBF" && -f "$PBF" ]] || { echo "--pbf doit pointer vers un fichier OSM PBF" >&2; exit 2; }
[[ -n "$ID" ]] || { echo "--id est requis" >&2; exit 2; }
[[ "$ID" =~ ^[a-z0-9][a-z0-9-]*$ ]] || { echo "--id invalide (minuscules, chiffres, tirets)" >&2; exit 2; }

# Le dossier est utilisé après un cd dans $WORK : le rendre absolu tout de suite.
case "$OUTPUT" in
  /*) ;;
  *) OUTPUT="$PWD/$OUTPUT" ;;
esac

command -v docker >/dev/null || { echo "Docker est requis pour valhalla_build_tiles" >&2; exit 1; }
command -v zip >/dev/null || { echo "zip est requis" >&2; exit 1; }
command -v shasum >/dev/null || command -v sha256sum >/dev/null || {
  echo "sha256sum ou shasum est requis" >&2; exit 1; }

WORK="$(mktemp -d)"
cleanup() { rm -rf "$WORK" 2>/dev/null || true; }
trap cleanup EXIT
mkdir -p "$WORK/tiles" "$OUTPUT"
cp "$PBF" "$WORK/region.osm.pbf"

echo "==> Construction Valhalla pour $ID"
docker run --rm \
  --user "$(id -u):$(id -g)" \
  -v "$WORK":/data \
  -w /data \
  "$IMAGE" \
  bash -lc '
    set -e
    valhalla_build_config \
      --mjolnir-tile-dir /data/tiles \
      --mjolnir-admin /data/admin.sqlite \
      --mjolnir-timezone /data/tz_world.sqlite \
      > /data/config.json
    # Comme l image scripted : les bases admin/timezone doivent exister avant
    # la construction des tuiles, même si l app ne les embarque pas ensuite.
    valhalla_build_admins --config /data/config.json /data/region.osm.pbf
    valhalla_build_timezones > /data/tz_world.sqlite
    valhalla_build_tiles -c /data/config.json /data/region.osm.pbf
    test -n "$(find /data/tiles -name "*.gph" -print -quit)"
  '

echo "==> Empaquetage"
(
  cd "$WORK"
  zip -qry "$OUTPUT/$ID.zip" tiles
)
if command -v sha256sum >/dev/null; then
  SHA="$(sha256sum "$OUTPUT/$ID.zip" | cut -d' ' -f1)"
else
  SHA="$(shasum -a 256 "$OUTPUT/$ID.zip" | cut -d' ' -f1)"
fi
SIZE="$(wc -c < "$OUTPUT/$ID.zip" | tr -d ' ')"
MAX_BYTES="${VALHALLA_MAX_PACK_BYTES:-2147483648}"
if (( SIZE >= MAX_BYTES )); then
  echo "paquet trop gros pour GitHub Releases : $SIZE octets (max $MAX_BYTES)" >&2
  echo "découpez la zone en paquets plus petits" >&2
  exit 1
fi
cat > "$OUTPUT/$ID.json" <<EOF
{
  "id": "$ID",
  "size_bytes": $SIZE,
  "sha256": "$SHA",
  "url": "$URL_BASE/$ID.zip"
}
EOF
echo "$OUTPUT/$ID.zip"
echo "sha256 : $SHA"
echo "taille : $SIZE octets"
echo
echo "Publiez le ZIP et le catalogue avec :"
echo "  ./scripts/publish_valhalla_regions.sh --dir $OUTPUT"
