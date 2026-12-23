"""Découpage régional des tuiles Valhalla pour l'application iOS.

Les paquets sont construits depuis les extraits OSM Geofabrik des anciennes
régions administratives françaises. Elles restent petites (moins de 2 Gio par
paquet), ce qui permet de les publier comme assets GitHub et de ne télécharger
que la zone utile sur le téléphone.
"""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class ValhallaRegion:
    id: str
    label: str
    group: str
    bbox: tuple[float, float, float, float]
    pbf_url: str
    description: str = ""


def _geofabrik(region_id: str) -> str:
    return (
        "https://download.geofabrik.de/europe/france/"
        f"{region_id}/{region_id}-latest.osm.pbf"
    )


def _france(
    region_id: str,
    label: str,
    bbox: tuple[float, float, float, float],
    description: str = "",
) -> ValhallaRegion:
    return ValhallaRegion(
        region_id,
        label,
        "France métropolitaine",
        bbox,
        _geofabrik(region_id),
        description,
    )


def _outremer(
    region_id: str,
    label: str,
    bbox: tuple[float, float, float, float],
    description: str = "",
) -> ValhallaRegion:
    return ValhallaRegion(
        region_id,
        label,
        "Outre-mer",
        bbox,
        _geofabrik(region_id),
        description,
    )


REGIONS: tuple[ValhallaRegion, ...] = (
    _france("alsace", "Alsace", (6.8389, 47.418, 8.2355, 49.079)),
    _france("aquitaine", "Aquitaine", (-1.8428, 42.7733, 1.4506, 45.7172)),
    _france("auvergne", "Auvergne", (2.0605, 44.6146, 4.4929, 46.8067)),
    _france("basse-normandie", "Basse-Normandie", (-2.0875, 48.178, 0.9791, 49.8852)),
    _france("bourgogne", "Bourgogne", (2.8433, 46.1548, 5.52, 48.4014)),
    _france("bretagne", "Bretagne", (-5.8489, 47.0772, -1.0145, 49.4002)),
    _france("centre", "Centre-Val de Loire", (0.0515, 46.3459, 3.1299, 48.9423)),
    _france("champagne-ardenne", "Champagne-Ardenne", (3.3824, 47.5755, 5.8922, 50.1701)),
    _france("corse", "Corse", (8.3179, 41.311, 9.7512, 43.1659)),
    _france("franche-comte", "Franche-Comté", (5.2508, 46.2597, 7.1444, 48.0254)),
    _france("haute-normandie", "Haute-Normandie", (0.0095, 48.6657, 1.804, 50.0877)),
    _france("ile-de-france", "Île-de-France", (1.4451, 48.1192, 3.5604, 49.2427)),
    _france(
        "languedoc-roussillon",
        "Languedoc-Roussillon",
        (1.6863, 42.3276, 4.848, 44.9782),
    ),
    _france("limousin", "Limousin", (0.6271, 44.9184, 2.6138, 46.4578)),
    _france("lorraine", "Lorraine", (4.886, 47.8119, 7.6401, 49.6195)),
    _france("midi-pyrenees", "Midi-Pyrénées", (-0.3275, 42.5679, 3.4533, 45.0478)),
    _france(
        "nord-pas-de-calais",
        "Nord-Pas-de-Calais",
        (1.2783, 49.9676, 4.2366, 51.2812),
    ),
    _france(
        "pays-de-la-loire",
        "Pays de la Loire",
        (-2.6747, 46.2188, 0.919, 48.57),
    ),
    _france("picardie", "Picardie", (1.3601, 48.836, 4.2567, 50.3713)),
    _france("poitou-charentes", "Poitou-Charentes", (-1.8986, 45.0868, 1.215, 47.1784)),
    _france(
        "provence-alpes-cote-d-azur",
        "Provence-Alpes-Côte d'Azur",
        (4.1447, 42.3154, 7.7485, 45.1289),
    ),
    _france("rhone-alpes", "Rhône-Alpes", (3.6861, 44.1127, 7.1921, 46.5225)),
    _outremer("guadeloupe", "Guadeloupe", (-62.1524, 15.4907, -60.6047, 16.8243)),
    _outremer("guyane", "Guyane", (-54.623, 2.0931, -50.8667, 6.3703)),
    _outremer("martinique", "Martinique", (-61.6306, 14.1339, -60.4275, 15.1517)),
    _outremer("mayotte", "Mayotte", (44.6265, -13.4724, 45.6784, -12.1441)),
    _outremer("reunion", "La Réunion", (54.9469, -21.7292, 56.12, -20.5859)),
)

REGIONS_BY_ID: dict[str, ValhallaRegion] = {region.id: region for region in REGIONS}
