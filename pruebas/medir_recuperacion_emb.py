import json, sys
from comun import RAIZ, coincide, poliza, preguntas, utf8
from ai.recuperacion import recuperar
utf8()
from dotenv import load_dotenv; load_dotenv(RAIZ / ".env")
def esperadas(q):
    if q.get("paginas"): return set(q["paginas"])
    pol = poliza(q["poliza"])
    return {p for t in pol.indice.trozos if any(coincide(t, e) for e in q["esperados"]) for p in t.paginas}
out = {}
for q in [q for q in preguntas("banco_congelado.json") if q["esperados"]] + preguntas("preguntas_control.json"):
    pol = poliza(q["poliza"]); esp = esperadas(q)
    ps = recuperar(pol.indice, q["pregunta"], [], [], k=5, metodo="emb_pregunta")
    ok = [bool(esp & set(p.trozo.paginas)) for p in ps]
    out[q["id"]] = {"top5": any(o for p, o in zip(ps, ok) if p.rango > 0 and p.rango <= 5),
                    "puesto": next((p.rango for p, o in zip(ps, ok) if o and p.rango > 0), None),
                    "veces": sum(ok), "enviados": len(ps), "caracteres": sum(len(p.trozo.texto) for p in ps),
                    "articulo": any(coincide(p.trozo, e) for p in ps for e in q["esperados"])}
json.dump(out, open(sys.argv[1], "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(sum(v["top5"] for v in out.values()), "top5 de", len(out), "| artículo", sum(v["articulo"] for v in out.values()),
      "| caracteres medios", sum(v["caracteres"] for v in out.values()) // len(out))
