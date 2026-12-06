"""¿El veredicto sale de lo que dice cada póliza? Las 10 preguntas y 2 controles, en tres versiones.

- Original: el prompt anterior a exigir un límite (pruebas/salidas_antes_veredicto/).
- Ajuste anterior: «con límites» solo con una cifra; un monto fijado en otro documento contaba como
  «cubre» y, si el modelo no nombraba el límite, el código lo pasaba a «cubre»
  (pruebas/salidas_corrida_1/ y pruebas/salidas_antes_rigor/; controles en salidas_control_antes_1 y _2).
- Ahora: «con límites» cuando una cita limita lo que la persona recibe (también un tope cuya cifra
  está en otro documento) y el código nunca lo pasa a «cubre» si hay una condición citada
  (pruebas/salidas_rigor_1/ y pruebas/salidas/; controles en salidas_control_1 y salidas_control).

Todo con Claude Haiku, al primer intento. El veredicto esperado de cada pregunta está en
pruebas/preguntas.json (y el límite que lo justifica, citado, en «limite_en_el_texto»).

    python pruebas/medir_veredictos.py      # escribe pruebas/veredictos.md; código 1 si queda algún «cubre» falso
"""

from __future__ import annotations

import json
from collections import Counter

from comun import PRUEBAS, preguntas, utf8

NOMBRE = {"si": "Cubre", "con_limites": "Cubre con límites", "no": "No cubre", "no_encontrado": "No está en tu póliza",
          "fuera_de_alcance": "Fuera de alcance"}
VERSIONES = [("Original", ["salidas_antes_veredicto"]), ("Ajuste anterior", ["salidas_corrida_1", "salidas_antes_rigor"]),
             ("Ahora", ["salidas_rigor_1", "salidas"])]
CONTROLES = [("Ajuste anterior", ["salidas_control_antes_1", "salidas_control_antes_2"]),
             ("Ahora", ["salidas_control_1", "salidas_control"])]


def leer(carpeta: str, prefijo: str = "P") -> dict[str, dict]:
    return {p.stem: json.loads(p.read_text(encoding="utf-8")) for p in sorted((PRUEBAS / carpeta).glob(f"{prefijo}*.json"))}


def falso_si(q: dict, r: dict) -> bool:
    return r["cubre"] == "si" and "si" not in q["veredictos_aceptables"]


def main() -> int:
    utf8()
    qs = {q["id"]: q for q in preguntas()}
    ctl = {q["id"]: q for q in preguntas("preguntas_control.json")}
    corridas = [(v, c, leer(c)) for v, cs in VERSIONES for c in cs]
    cab = " | ".join(f"{v}{f', corrida {i + 1}' if len(cs) > 1 else ''}" for v, cs in VERSIONES for i in range(len(cs)))
    sep = "|".join("---:" for _ in corridas)
    conteos = [Counter(r["cubre"] for r in x.values()) for _, _, x in corridas]
    filas = [f"| {NOMBRE[k]} | " + " | ".join(str(c.get(k, 0)) for c in conteos) + " |"
             for k in NOMBRE if any(c.get(k) for c in conteos)]
    falsos = [sum(falso_si(qs[i], r) for i, r in x.items()) for _, _, x in corridas]
    aceptables = [sum(r["cubre"] in qs[i]["veredictos_aceptables"] for i, r in x.items()) for _, _, x in corridas]
    filas += [f"| **«Cubre» falso** (la cita trae un límite) | " + " | ".join(str(n) for n in falsos) + " |",
              f"| Veredicto esperado | " + " | ".join(f"{n} de {len(qs)}" for n in aceptables) + " |"]

    ultima = corridas[-1][2]
    detalle = []
    for i, r in ultima.items():
        q, lim = qs[i], r.get("limite") or {}
        cita = next((c for c in r["citas"] if c["n"] == lim.get("cita")), None)
        donde = f" (cita {cita['n']}, p. {cita['pagina']})" if cita else ""
        antes = " · ".join(NOMBRE[x[i]["cubre"]] for _, _, x in corridas[:-1])
        detalle.append(f"| {i} | {' o '.join(NOMBRE[v] for v in q['veredictos_aceptables'])} | {antes} | "
                       f"**{NOMBRE[r['cubre']]}** | {(lim.get('descripcion') or '—') + donde} |")
    ajustados = sum(1 for _, c, x in corridas[-2:] for r in x.values() if r.get("veredicto_ajustado"))

    control = []
    for i, q in ctl.items():
        celdas = [NOMBRE[leer(c, "C")[i]["cubre"]] for _, cs in CONTROLES for c in cs]
        control.append(f"| {i} | {q['pregunta']} | {NOMBRE[q['veredictos_aceptables'][0]]} | " + " | ".join(celdas) + " |")
    ultimos_ctl = [leer(c, "C") for c in CONTROLES[-1][1]]
    si_ctl = sum(r["cubre"] == "si" for x in ultimos_ctl for r in x.values())
    ajuste_ctl = [f"{i} ({c})" for c, x in zip(CONTROLES[-1][1], ultimos_ctl) for i, r in x.items() if r.get("veredicto_ajustado")]

    texto = [
        "# Veredictos: ¿salen de lo que dice cada póliza?", "",
        "Generado por `pruebas/medir_veredictos.py`. Claude Haiku, primer intento. «Cubre falso» es un «Cubre»",
        "en una pregunta cuyas citas traen un límite (el veredicto esperado y la cita que lo justifica están en",
        "`pruebas/preguntas.json`, campo `limite_en_el_texto`, verificados contra el texto de las citas).", "",
        "- **Original**: el prompt antes de exigir un límite.",
        "- **Ajuste anterior**: «con límites» solo con una cifra; un tope cuya cifra está en otro documento contaba",
        "  como «Cubre», y el código pasaba a «Cubre» lo que llegaba sin límite.",
        "- **Ahora**: «con límites» cuando una cita limita lo que la persona recibe (un tope aunque la cifra esté en",
        "  otro documento, un requisito de la cobertura que el caso puede no cumplir, un descuento); «Cubre» si",
        "  ninguna cita lo limita. El código ya no pasa a «Cubre» un «con límites» que tenga una condición citada.", "",
        f"| Veredicto | {cab} |", f"|---|{sep}|", *filas, "",
        f"- En las dos corridas de ahora, el modelo nombró el límite con su cita en todas las «con límites» de las 10",
        f"  preguntas; el código tuvo que tomarlo de una condición en {ajustados} de esas 20 respuestas.", "",
        "| # | Esperado | Antes (original · ajuste anterior ×2 · ahora, corrida 1) | Ahora, corrida 2 | Límite que muestra (corrida 2) |",
        "|---|---|---|---|---|", *detalle, "",
        "## Controles: coberturas sin límite", "",
        "Dos preguntas cuya cobertura no tiene monto, tope ni requisito que el caso pueda no cumplir (transmisión de",
        "mensajes urgentes), para ver que «Cubre» no desapareció. Archivo: `pruebas/preguntas_control.json`.", "",
        "| # | Pregunta | Esperado | Ajuste anterior, corrida 1 | Ajuste anterior, corrida 2 | Ahora, corrida 1 | Ahora, corrida 2 |",
        "|---|---|---|---|---|---|---|", *control, "",
        f"- «Cubre» en los controles, ahora: {si_ctl} de {sum(len(x) for x in ultimos_ctl)}.",
        f"- «Con límites» que salió de la regla del código (el modelo no nombró el límite): "
        f"{', '.join(ajuste_ctl) or 'ninguno'}.", "",
    ]
    (PRUEBAS / "veredictos.md").write_text("\n".join(texto), encoding="utf-8")
    print("\n".join(texto[13:15 + len(filas)]))
    return 1 if falsos[-1] or falsos[-2] else 0


if __name__ == "__main__":
    raise SystemExit(main())
