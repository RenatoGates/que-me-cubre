"""Prueba, sin red y sin gastar, el corte por tope de tokens con Claude.

Visto en el banco congelado (B12 y B20): el modelo escribe el JSON completo y después sigue
razonando hasta el tope; la API lo informa como stop_reason "max_tokens". Comprueba:
- si el JSON ya está completo, se usa la respuesta (y se cuenta lo cobrado);
- si de verdad quedó cortado, SalidaInvalida, y el error lleva lo cobrado (uso);
- responder() cae en la red de seguridad con ese costo en "uso", para que el tope global de
  gasto cuente también las llamadas que no sirvieron (antes salía USD 0).

    python pruebas/probar_tope_claude.py      # termina con código 1 si algo falla
"""

from __future__ import annotations

import json
import os
from types import SimpleNamespace

from comun import poliza, utf8

os.environ.setdefault("ANTHROPIC_API_KEY", "clave-de-prueba-sin-red")
os.environ["QMC_PROVEEDOR"] = "claude"
os.environ.pop("VOYAGE_API_KEY", None)  # sin red: la búsqueda cae en BM25

from ai.llm import ProveedorClaude, SalidaInvalida  # noqa: E402
from ai.respuesta import responder  # noqa: E402

FALLAS: list[str] = []
COMPLETO = json.dumps({"cubre": "con_limites", "respuesta": "Hasta USD 300.", "citas": []})
CORTADO = '{"citas":[{"n":1,"pasaje":"P1","texto_literal":"Quedan expresamente excluidos'


def caso(nombre: str, ok: bool, detalle: str = "") -> None:
    print(f"{'✓' if ok else '✗'} {nombre}{'' if ok else f' — {detalle}'}")
    if not ok:
        FALLAS.append(nombre)


def proveedor(texto: str, stop: str, salida: int) -> ProveedorClaude:
    p = ProveedorClaude()
    bloques = [SimpleNamespace(type="text", text=texto), SimpleNamespace(type="thinking", thinking="")]
    uso = SimpleNamespace(input_tokens=7760, output_tokens=salida, cache_read_input_tokens=0, cache_creation_input_tokens=0)
    p.cliente = SimpleNamespace(messages=SimpleNamespace(
        create=lambda **_kw: SimpleNamespace(stop_reason=stop, content=bloques, usage=uso)))
    return p


def main() -> int:
    utf8()
    import logging

    logging.getLogger("qmc").setLevel(logging.ERROR)

    p = proveedor(COMPLETO, "max_tokens", 8000)
    datos, uso = p.json("respuesta", "s", "u", {})
    caso("tope con el JSON ya completo: se usa la respuesta", datos["cubre"] == "con_limites")
    caso("y se cuenta lo cobrado (7760 + 8000 tokens)", (uso.tokens_entrada, uso.tokens_salida) == (7760, 8000),
         f"{uso.tokens_entrada}+{uso.tokens_salida}")

    p = proveedor(CORTADO, "max_tokens", 8000)
    try:
        p.json("respuesta", "s", "u", {})
        caso("tope con el JSON cortado: SalidaInvalida", False, "no lanzó")
    except SalidaInvalida as e:
        caso("tope con el JSON cortado: SalidaInvalida", "tope de 8000" in str(e), str(e))
        caso("el error lleva lo cobrado", e.uso is not None and e.uso.costo_usd > 0, repr(e.uso))

    p = proveedor(COMPLETO, "end_turn", 900)
    datos, uso = p.json("respuesta", "s", "u", {})
    caso("respuesta normal: sin cambios", datos["cubre"] == "con_limites" and uso.tokens_salida == 900)

    p = proveedor(CORTADO, "max_tokens", 8000)
    r = responder("Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención?",
                  poliza("pacifico_viajes"), p)
    esperado = round((7760 * p.precios[0] + 8000 * p.precios[1]) / 1e6, 6)
    caso("responder(): red de seguridad, sin veredicto", r["modo"] == "solo_clausulas" and r["cubre"] is None, r["modo"])
    caso("responder(): el costo de la llamada cortada entra en «uso» (para el tope global)",
         r["uso"]["costo_usd"] == esperado and r["uso"]["llamadas"] == 1, f"{r['uso']['costo_usd']} != {esperado}")

    print("\nTodo bien." if not FALLAS else f"\nFallan {len(FALLAS)}: {', '.join(FALLAS)}")
    return 1 if FALLAS else 0


if __name__ == "__main__":
    raise SystemExit(main())
