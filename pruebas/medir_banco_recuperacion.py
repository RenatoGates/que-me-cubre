"""Recuperación sola, antes y después, sobre el banco congelado (y los dos controles).

Para cada pregunta con respuesta en el documento, la página correcta está escrita de
antemano en pruebas/banco_congelado.json (en los controles, la página del artículo
esperado). Se cuenta, con los pasajes que de verdad recibe el modelo (k = 5 más las
continuaciones de artículo):

- top 5: si alguno de los 5 primeros pasajes está en la página correcta;
- veces: cuántos de los pasajes enviados están en la página correcta;
- puesto: el puesto del primero que está en la página correcta;
- artículo: si llega el artículo esperado (sección, artículo y texto, como en preguntas.json).

No llama al modelo: solo a la API de embeddings (unas 60 consultas, centavos de centavo).

    python pruebas/medir_banco_recuperacion.py
"""

from __future__ import annotations

import json

from comun import PRUEBAS, RAIZ, coincide, guardar_json, poliza, preguntas, utf8

from ai.recuperacion import recuperar

ANTES, DESPUES = "emb_pregunta", "hibrido_pregunta"
NOMBRES = {ANTES: "Antes: embeddings con la pregunta", DESPUES: "Después: híbrido BM25 con sinónimos + embeddings"}


def paginas_esperadas(q: dict) -> set[int]:
    if q.get("paginas"):
        return set(q["paginas"])
    pol = poliza(q["poliza"])
    return {p for t in pol.indice.trozos if any(coincide(t, e) for e in q["esperados"]) for p in t.paginas}


def medir(q: dict, metodo: str) -> dict:
    pol = poliza(q["poliza"])
    esperadas = paginas_esperadas(q)
    pasajes = recuperar(pol.indice, q["pregunta"], [], [], k=5, metodo=metodo)
    en_pagina = [bool(esperadas & set(p.trozo.paginas)) for p in pasajes]
    rankeados = [ok for p, ok in zip(pasajes, en_pagina) if p.rango > 0]
    puesto = next((p.rango for p, ok in zip(pasajes, en_pagina) if ok and p.rango > 0), None)
    return {
        "top5": any(rankeados[:5]),
        "veces": sum(en_pagina),
        "enviados": len(pasajes),
        "puesto": puesto,
        "articulo": any(coincide(p.trozo, e) for p in pasajes for e in q["esperados"]),
        "paginas_enviadas": [p.trozo.paginas for p in pasajes],
    }


def main() -> int:
    utf8()
    from dotenv import load_dotenv

    load_dotenv(RAIZ / ".env")
    banco = [q for q in preguntas("banco_congelado.json") if q["esperados"]]
    controles = preguntas("preguntas_control.json")
    todas = banco + controles
    detalle = {q["id"]: {m: medir(q, m) for m in (ANTES, DESPUES)} for q in todas}
    guardar_json(PRUEBAS / "banco_recuperacion.json", detalle)

    def suma(ids: list[str], m: str, campo: str) -> int:
        return sum(int(bool(detalle[i][m][campo])) if campo != "veces" else detalle[i][m][campo] for i in ids)

    ids_b, ids_c = [q["id"] for q in banco], [q["id"] for q in controles]
    lineas = [
        "# Recuperación sobre el banco congelado: antes y después", "",
        "Generado por `pruebas/medir_banco_recuperacion.py`. Página correcta escrita de antemano en "
        "`pruebas/banco_congelado.json`; en los controles, la del artículo esperado. Se miran los pasajes "
        "que recibe el modelo (k = 5 más continuaciones). Las preguntas cuya respuesta correcta es "
        "«no está en tu póliza» no tienen página y no entran aquí.", "",
        "| | Página correcta en el top 5 | Veces que aparece la página correcta | Artículo esperado enviado |",
        "|---|---:|---:|---:|",
    ]
    for nombre, ids in (("Banco congelado", ids_b), ("Controles C01-C02", ids_c)):
        for m in (ANTES, DESPUES):
            lineas.append(f"| {nombre} · {NOMBRES[m]} | {suma(ids, m, 'top5')} de {len(ids)} | "
                          f"{suma(ids, m, 'veces')} | {suma(ids, m, 'articulo')} de {len(ids)} |")
    lineas += ["", "## Por pregunta", "",
               "| Pregunta | Página | Antes: top 5 · veces · puesto | Después: top 5 · veces · puesto |",
               "|---|---|---|---|"]
    for q in todas:
        a, d = detalle[q["id"]][ANTES], detalle[q["id"]][DESPUES]

        def celda(r: dict) -> str:
            return f"{'✓' if r['top5'] else '✗'} · {r['veces']} de {r['enviados']} · {r['puesto'] or '—'}"

        lineas.append(f"| {q['id']} | {', '.join(map(str, sorted(paginas_esperadas(q))))} | {celda(a)} | {celda(d)} |")
    texto = "\n".join(lineas) + "\n"
    (PRUEBAS / "banco_recuperacion.md").write_text(texto, encoding="utf-8", newline="\n")
    print(texto)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
