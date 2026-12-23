# Azimut iOS — tuiles, IPA et source AltStore/SideStore

Dépôt public des **artefacts iOS d'Azimut** : paquets de tuiles Valhalla hors
ligne, IPA non signée et `source.json` pour AltStore/SideStore. Le code de
l'application reste privé dans [tib0s/azimut](https://github.com/tib0s/azimut).

## Application iOS

- IPA : <https://github.com/tib0s/azimut-ios/releases/latest>
- Source AltStore/SideStore :

```text
https://github.com/tib0s/azimut-ios/releases/latest/download/source.json
```

L'IPA est **non signée** : AltStore, SideStore, Sideloadly ou TrollStore la
resignent avec le compte Apple de l'utilisateur. Le `source.json` n'est créé
qu'avec une release d'application (`v*`), pas avec la release des tuiles.

## Installer avec SideStore / AltStore Classic

Méthode recommandée pour recevoir les mises à jour. L'application demande
**iOS 17 minimum**.

> **AltStore PAL** (le marché alternatif européen) ne peut pas installer cette
> IPA : il exige une application **notarized** par Apple avec un
> `marketplaceID`. L'erreur « apps are missing a marketplaceID / not
> notarized » vient de là. Utiliser **AltStore Classic** (avec AltServer),
> **SideStore** ou **Sideloadly**.

1. Installer **SideStore** ou **AltStore Classic** sur l'iPhone.
   - SideStore : suivre sa procédure d'installation initiale depuis un Mac/PC.
   - AltStore Classic : installer **AltServer** sur Mac/PC, puis AltStore
     sur l'iPhone.
2. Ouvrir AltStore Classic/SideStore → **Sources** → **+**.
3. Coller l'URL de la source :

   ```text
   https://github.com/tib0s/azimut-ios/releases/latest/download/source.json
   ```

4. Ouvrir la fiche **Azimut** → **Installer**.
5. Si iOS le demande : **Réglages → Général → VPN et gestion de l'appareil**
   → faire confiance au certificat développeur.

Avec un compte Apple gratuit, l'app expire après **7 jours** : SideStore ou
AltStore permettent de la rafraîchir. Un compte développeur Apple payant
donne **1 an**.

## Téléchargement des tuiles

Catalogue des 27 zones (métropole + outre-mer) :

```text
https://github.com/tib0s/azimut-ios/releases/download/valhalla-tiles/valhalla-regions.json
```

Paquets : `https://github.com/tib0s/azimut-ios/releases/download/valhalla-tiles/<zone>.zip`

La release est aussi visible ici :
<https://github.com/tib0s/azimut-ios/releases/tag/valhalla-tiles>

Dans l'application, ouvrir le menu de l'aimant → **Télécharger les zones de
routage…**, choisir une ou plusieurs zones, puis attendre la fin du
téléchargement. Chaque paquet contient un dossier `tiles/` avec les `.gph`
Valhalla.

## Zones disponibles

| Identifiant | Libellé | Groupe |
| --- | --- | --- |
| `alsace` | Alsace | France métropolitaine |
| `aquitaine` | Aquitaine | France métropolitaine |
| `auvergne` | Auvergne | France métropolitaine |
| `basse-normandie` | Basse-Normandie | France métropolitaine |
| `bourgogne` | Bourgogne | France métropolitaine |
| `bretagne` | Bretagne | France métropolitaine |
| `centre` | Centre-Val de Loire | France métropolitaine |
| `champagne-ardenne` | Champagne-Ardenne | France métropolitaine |
| `corse` | Corse | France métropolitaine |
| `franche-comte` | Franche-Comté | France métropolitaine |
| `haute-normandie` | Haute-Normandie | France métropolitaine |
| `ile-de-france` | Île-de-France | France métropolitaine |
| `languedoc-roussillon` | Languedoc-Roussillon | France métropolitaine |
| `limousin` | Limousin | France métropolitaine |
| `lorraine` | Lorraine | France métropolitaine |
| `midi-pyrenees` | Midi-Pyrénées | France métropolitaine |
| `nord-pas-de-calais` | Nord-Pas-de-Calais | France métropolitaine |
| `pays-de-la-loire` | Pays de la Loire | France métropolitaine |
| `picardie` | Picardie | France métropolitaine |
| `poitou-charentes` | Poitou-Charentes | France métropolitaine |
| `provence-alpes-cote-d-azur` | Provence-Alpes-Côte d'Azur | France métropolitaine |
| `rhone-alpes` | Rhône-Alpes | France métropolitaine |
| `guadeloupe` | Guadeloupe | Outre-mer |
| `guyane` | Guyane | Outre-mer |
| `martinique` | Martinique | Outre-mer |
| `mayotte` | Mayotte | Outre-mer |
| `reunion` | La Réunion | Outre-mer |

## Reconstruire les paquets

Le workflow [`.github/workflows/valhalla-tiles.yml`](.github/workflows/valhalla-tiles.yml)
construit les paquets avec Docker et `valhalla_build_tiles`, puis les attache à
la release `valhalla-tiles`. Il tourne le **1er de chaque mois** et peut être
lancé manuellement :

```bash
gh workflow run valhalla-tiles.yml --repo tib0s/azimut-ios \
  -f regions=all -f publish=true

gh workflow run valhalla-tiles.yml --repo tib0s/azimut-ios \
  -f regions=alsace,corse -f publish=true
```

En local :

```bash
./scripts/build_valhalla_tiles.sh \
  --pbf /tmp/alsace-latest.osm.pbf --id alsace --output dist/valhalla
GH_REPO=tib0s/azimut-ios ./scripts/publish_valhalla_regions.sh \
  --dir dist/valhalla --tag valhalla-tiles --merge
```

Les extraits OSM viennent de [Geofabrik](https://download.geofabrik.de/europe/france.html).
Le catalogue source est `valhalla_catalog.py`.

## Publication

Les releases `v*` contiennent l'IPA et `source.json`. La release
`valhalla-tiles`, séparée, ne contient que les paquets de routage. Le dépôt
public ne contient pas le code de l'application ; il sert uniquement de cible
de publication et d'hébergement des fichiers téléchargeables.

## Données et licences

- Données OpenStreetMap : © les contributeurs OpenStreetMap, distribuées sous
  [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/). Toute
  réutilisation des tuiles doit conserver cette attribution.
- Extraits : [Geofabrik](https://download.geofabrik.de/).
- Moteur : [Valhalla](https://github.com/valhalla/valhalla), licence MIT.
- Les tuiles sont fournies **sans garantie** ; elles peuvent être
  incomplètes ou obsolètes. Ne pas les utiliser comme seule source pour la
  sécurité ou la navigation critique.

Ce dépôt ne contient aucun code de l'application Azimut, seulement les
scripts de construction et les paquets publiés.
