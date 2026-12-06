"""Farmacias y boticas del Perú, para el mapa de la app. Datos de OpenStreetMap.

No usa el modelo ni la ubicación de la persona: el servidor manda la lista entera, reducida a
nombre y coordenadas, y el teléfono calcula cuáles están cerca. Son las farmacias que la
comunidad de OpenStreetMap registró, no un registro oficial ni la red de ninguna aseguradora.

Fuente: OpenStreetMap, por la API de Overpass (amenity=pharmacy o healthcare=pharmacy dentro
del Perú). Licencia ODbL 1.0: hay que citar "© colaboradores de OpenStreetMap" (la app lo
hace) y esta versión reducida queda bajo la misma licencia.

    python -m ai.farmacias --json farmacias.json
"""

from __future__ import annotations

import argparse
import gzip
import hashlib
import json
import math
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
CARPETA = RAIZ / "data" / "farmacias"
RUTA = CARPETA / "farmacias_osm.json.gz"
FUENTE = CARPETA / "fuente.json"
CONSULTA = ('[out:json][timeout:170];area["ISO3166-1"="PE"][admin_level=2]->.pe;'
            '(nwr["amenity"="pharmacy"](area.pe);nwr["healthcare"="pharmacy"](area.pe););out center tags;')
# Caja del Perú, con margen
LATITUD, LONGITUD = (-18.6, 0.2), (-81.6, -68.4)
MISMO_SITIO_M = 30  # el mismo nombre a menos de esto es el mismo local (un punto y un edificio, por ejemplo)


def _metros(a: tuple[float, float], b: tuple[float, float]) -> float:
    dy = (a[0] - b[0]) * 111_320
    dx = (a[1] - b[1]) * 111_320 * math.cos(math.radians(a[0]))
    return math.hypot(dx, dy)


def preparar(ruta_json: Path) -> dict:
    """Reduce la respuesta de Overpass a [nombre, lat, lon] y la guarda comprimida."""
    datos = ruta_json.read_bytes()
    respuesta = json.loads(datos)
    filas: list[list] = []
    for e in respuesta["elements"]:
        punto = e.get("center") or e
        lat, lon = punto.get("lat"), punto.get("lon")
        if lat is None or lon is None or not (LATITUD[0] <= lat <= LATITUD[1] and LONGITUD[0] <= lon <= LONGITUD[1]):
            continue
        etiquetas = e.get("tags", {})
        nombre = (etiquetas.get("name") or etiquetas.get("brand") or "").strip() or None
        fila = [nombre, round(lat, 5), round(lon, 5)]
        if any(f[0] == nombre and _metros((f[1], f[2]), (fila[1], fila[2])) < MISMO_SITIO_M for f in filas[-200:]):
            continue
        filas.append(fila)
    filas.sort(key=lambda f: (f[1], f[2]))
    CARPETA.mkdir(parents=True, exist_ok=True)
    with gzip.open(RUTA, "wt", encoding="utf-8") as f:
        json.dump(filas, f, ensure_ascii=False, separators=(",", ":"))
    fuente = {
        "dataset": "Farmacias y boticas de OpenStreetMap (amenity=pharmacy, healthcare=pharmacy)",
        "publica": "Colaboradores de OpenStreetMap, por la API de Overpass",
        "pagina": "https://www.openstreetmap.org/copyright",
        "consulta": CONSULTA,
        "sha256_original": hashlib.sha256(datos).hexdigest(),
        "corte": (respuesta.get("osm3s", {}).get("timestamp_osm_base") or "")[:10],
        "licencia": "ODbL 1.0 (Open Database License)",
        "elementos_original": len(respuesta["elements"]),
        "farmacias": len(filas),
        "sin_nombre": sum(1 for f in filas if f[0] is None),
    }
    FUENTE.write_text(json.dumps(fuente, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    return fuente


def cargar() -> list[list]:
    with gzip.open(RUTA, "rt", encoding="utf-8") as f:
        return json.load(f)


def fuente() -> dict:
    f = json.loads(FUENTE.read_text(encoding="utf-8"))
    return {"nombre": "OpenStreetMap", "corte": f["corte"], "licencia": f["licencia"]}


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--json", type=Path, required=True, help="respuesta de Overpass a CONSULTA")
    print(json.dumps(preparar(p.parse_args().json), ensure_ascii=False, indent=2))
