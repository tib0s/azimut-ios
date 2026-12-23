from valhalla_catalog import REGIONS, REGIONS_BY_ID


def test_region_ids_are_unique_and_complete():
    ids = [region.id for region in REGIONS]
    assert len(ids) == 27
    assert len(set(ids)) == len(ids)
    assert set(REGIONS_BY_ID) == set(ids)


def test_regions_have_pbf_and_bbox():
    for region in REGIONS:
        assert region.pbf_url.startswith("https://download.geofabrik.de/")
        assert region.pbf_url.endswith(".osm.pbf")
        min_lon, min_lat, max_lon, max_lat = region.bbox
        assert min_lon < max_lon
        assert min_lat < max_lat


def test_regions_cover_metropole_and_outremer():
    groups = {region.group for region in REGIONS}
    assert groups == {"France métropolitaine", "Outre-mer"}


def test_region_matrix_script_selects_ids():
    import json
    import subprocess
    import sys
    from pathlib import Path

    root = Path(__file__).resolve().parent.parent
    result = subprocess.run(
        [sys.executable, str(root / "scripts" / "valhalla_regions.py"), "--ids", "alsace,corse"],
        check=True,
        capture_output=True,
        text=True,
    )
    matrix = json.loads(result.stdout)
    assert [item["id"] for item in matrix["include"]] == ["alsace", "corse"]
    assert matrix["include"][0]["pbf"].endswith("/alsace/alsace-latest.osm.pbf")
