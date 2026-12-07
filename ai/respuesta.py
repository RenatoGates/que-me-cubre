"""Flujo completo: pregunta -> normalización -> recuperación -> respuesta JSON verificada.

La validación es código, no confianza en el modelo:
- cada cita debe estar literal en un pasaje recuperado y en su página del PDF (la única
  tolerancia es el signo de puntuación final: ai/verificacion.py);
- condiciones, exclusiones, "podrían aplicar" y menciones sin cita válida se descartan;
- una "mención no incluida" se descarta si su nombre no está en su cita o si sí es una
  sección del documento;
- el texto libre (respuesta y descripciones) no puede nombrar artículos, numerales,
  códigos de cobertura, documentos ni títulos de cláusula que no estén en las citas
  verificadas: la oración que lo hace se recorta;
- el veredicto es el campo estructurado "cubre" y la interfaz lo muestra arriba como
  etiqueta ("etiqueta_veredicto"); el texto del modelo va debajo, como explicación. Si abre
  contradiciendo el veredicto ("Sí, está cubierta…" con "con límites"), no se borra nada:
  queda marcado en "apertura_contradictoria" para la auditoría, y la etiqueta de arriba
  sigue mandando. (Se probó pedirle en el prompt que no abriera con "Sí" ni "No": la
  respuesta pasó a cortarse en el tope de tokens en 3 de 3 consultas y se revirtió.);
- sin ninguna cita válida, el veredicto pasa a "no_encontrado".

Aparte, sin pasar por el modelo: si un pasaje recuperado menciona una cobertura, un anexo o
un documento cuyo texto no está en el PDF (B4, Condiciones Particulares…), la salida trae
el bloque "mencionadas_ausentes" con la mención literal, su página y el aviso de pedírselo
a la aseguradora (ai/referencias.py). Sale siempre, también en la red de seguridad, con dos
niveles: "clausula_ausente" (cobertura o anexo con nombre propio, como B4: arriba y
resaltado) y "remision" (Condiciones Particulares, Certificado…: debajo y plegado).

Límite que el código no cubre: la verificación garantiza que cada cita existe literal en
su página, no que la conclusión se siga de las citas. Eso puede fallar en las dos
direcciones (un "sí" o un "no" apoyados en citas reales que no lo dicen).

Red de seguridad: si el proveedor llega a su límite, no responde o el modelo no genera un
JSON válido, el resultado sale en modo "solo_clausulas": los pasajes encontrados con las
palabras de búsqueda resaltadas, sin texto generado y con un aviso de por qué. No se cambia
de modelo ni se reintenta (un reintento gasta otra consulta del límite por minuto).

Nada se guarda ni se registra: todo vive en memoria durante la llamada.
"""

from __future__ import annotations

import hashlib
import re
from collections.abc import Callable
from dataclasses import dataclass, field

from ai import cache_normalizacion
from ai.indice import Indice, limpiar_titulo, tokens
from ai.llm import ErrorLLM, LimiteAlcanzado, Proveedor, SalidaInvalida, Uso, config, obtener_proveedor
from ai.prompts import (
    ESQUEMA_NORMALIZACION,
    ESQUEMA_RESPUESTA,
    mensaje_normalizacion,
    mensaje_respuesta,
    nueva_marca,
    sistema_normalizacion,
    sistema_respuesta,
)
from ai.recuperacion import Pasaje, metodo_efectivo, pasajes_xml, recuperar, recuperar_normalizada, resaltar
from ai.referencias import MENSAJE
from ai.verificacion import partir_primera_oracion, recortar, ubicar_cita, verificar_en_pdf

MIN_VARIANTES, MAX_VARIANTES = 3, 5
MAX_TURNOS = 3  # turnos anteriores de la conversación que ve cada respuesta
NORMALIZAR = "0"  # con búsqueda por embeddings no se normaliza; QMC_NORMALIZAR=1 la vuelve a activar
SIN_NORMALIZACION = {"variantes": [], "titulos": [], "clausulas": [], "articulos": [], "hechos": [],
                     "ajuste": "sin normalización: búsqueda por embeddings con la pregunta"}
NO_ENCONTRADO = "No encontré esto en tu póliza."
# Texto fijo: fuera de alcance no se muestra nada redactado por el modelo.
FUERA_DE_ALCANCE = ("Solo puedo responder sobre lo que dice la póliza que cargaste. No recomiendo aseguradoras, "
                    "productos ni aplicaciones, y no doy consejo legal ni médico.")
# El veredicto que se muestra sale de aquí, del campo estructurado, nunca del texto del modelo.
ETIQUETA_VEREDICTO = {
    "si": "Cubre",
    "con_limites": "Cubre con límites",
    "no": "No cubre",
    "no_encontrado": "No está en tu póliza",
    "fuera_de_alcance": "Fuera de lo que puedo responder",
    None: "Sin veredicto",
}


@dataclass
class Poliza:
    """Lo que el flujo necesita de una póliza: su índice y sus bytes para verificar citas."""

    doc_id: str
    nombre: str
    indice: Indice
    pdf_bytes: bytes
    _sha256: str | None = field(default=None, repr=False)
    # Si se subió en varios PDF: [(nombre del archivo, páginas)] en el orden de las páginas de
    # pdf_bytes (el PDF unido). Para mostrar de qué archivo sale cada cita (ai/subida.py).
    archivos: list[tuple[str, int]] = field(default_factory=list)
    # ¿Parece un condicionado de seguro? (ai/portero.py). Solo en las pólizas subidas.
    revision: dict | None = None
    # Texto de las páginas ya releídas al verificar citas (ai/verificacion.py): solo en memoria.
    paginas_leidas: dict = field(default_factory=dict, repr=False)

    @property
    def secciones(self) -> list[str]:
        return list(dict.fromkeys(t.seccion for t in self.indice.trozos))

    @property
    def sha256(self) -> str:
        if self._sha256 is None:
            self._sha256 = hashlib.sha256(self.pdf_bytes).hexdigest()
        return self._sha256


# ---------------------------------------------------------------------------
# 1. Normalización
# ---------------------------------------------------------------------------


def _del_documento(elegidos: list[str], lista: list[str]) -> tuple[list[str], list[str]]:
    """Los títulos elegidos que existen en el documento, con su texto exacto del PDF, y los
    que no. Se comparan por sus palabras (sin mayúsculas, tildes ni numeración)."""
    por_clave = {" ".join(tokens(t)): t for t in lista}
    validos, fuera = [], []
    for e in elegidos:
        limpio = limpiar_titulo(e) or ""
        t = por_clave.get(" ".join(tokens(limpio)))
        if t and t not in validos:
            validos.append(t)
        elif not t and e.strip():
            fuera.append(e.strip())
    return validos, fuera


def normalizar(pregunta: str, proveedor: Proveedor, indice: Indice) -> tuple[dict, Uso]:
    """Variantes de búsqueda y títulos del documento para la pregunta. Los títulos solo
    pueden ser del índice del documento: el modelo elige de la lista y el código descarta
    lo que no esté en ella."""
    clausulas_doc, articulos_doc = indice.vocabulario()
    marca = nueva_marca()
    usuario = mensaje_normalizacion(pregunta, clausulas_doc, articulos_doc, marca)
    datos, uso = proveedor.json("normalizacion", sistema_normalizacion(marca), usuario, ESQUEMA_NORMALIZACION)
    clausulas, fuera_c = _del_documento(datos["clausulas"], clausulas_doc)
    articulos, fuera_a = _del_documento(datos["articulos"], articulos_doc)
    titulos = clausulas + articulos
    variantes = list(dict.fromkeys(v.strip() for v in datos["variantes"] if v.strip()))[:MAX_VARIANTES]
    ajustes = []
    if fuera_c or fuera_a:
        ajustes.append(f"se descartaron títulos que no están en el documento: {fuera_c + fuera_a}")
    if len(variantes) < MIN_VARIANTES:  # el esquema no puede exigir cantidades: se completa aquí
        ajustes.append(f"el modelo dio {len(variantes)} variantes; se completó con los títulos y la pregunta")
        for extra in (" ".join(titulos), pregunta):
            if len(variantes) < MIN_VARIANTES and extra and extra not in variantes:
                variantes.append(extra)
    return {
        "variantes": variantes,
        "titulos": titulos,
        "clausulas": clausulas,
        "articulos": articulos,
        "hechos": datos["hechos"],
        "ajuste": "; ".join(ajustes) or None,
    }, uso


# ---------------------------------------------------------------------------
# 2. Validación de la respuesta
# ---------------------------------------------------------------------------

_GENERICOS = set(tokens("cobertura coberturas cláusula cláusulas adicional adicionales condiciones generales seguro póliza"))


def _es_seccion_del_documento(nombre: str, secciones: list[str]) -> bool:
    clave = set(tokens(nombre)) - _GENERICOS
    return bool(clave) and any(clave <= set(tokens(s)) for s in secciones)


def mencionadas_ausentes(pasajes: list[Pasaje], poliza: Poliza) -> list[dict]:
    """Coberturas, anexos y documentos que los pasajes recuperados mencionan y cuyo texto no
    está en el PDF. Lo calcula el código: la mención es literal del pasaje y la página sale
    de su posición, como en las citas. Primero coberturas y anexos, después documentos."""
    por_trozo = poliza.indice.ausentes()
    salida, vistas = [], set()
    for p in pasajes:
        t = p.trozo
        for m in por_trozo.get(t.id, []):
            if m.clave in vistas:
                continue
            vistas.add(m.clave)
            paginas = t.paginas_de(m.inicio, m.fin) or t.paginas
            salida.append({
                "nombre": m.nombre,
                "tipo": m.tipo,
                "mensaje": MENSAJE.format(m.nombre),
                "mencion": t.texto[m.inicio : m.fin],
                "seccion": t.seccion,
                "articulo": t.articulo + (f" (parte {t.parte} de {t.partes})" if t.partes > 1 else ""),
                "pagina": paginas[0],
                "paginas": paginas,
                "pasaje": p.id,
                "trozo_id": t.id,
                "posicion": [m.inicio, m.fin],
                # Jerarquía para mostrarlo: arriba y resaltada la cobertura o el anexo con nombre
                # propio (B4); debajo y plegadas las remisiones genéricas (Condiciones
                # Particulares, Certificado), que salen en casi todas las respuestas.
                "nivel": "remision" if m.tipo == "documento" else "clausula_ausente",
            })
    return sorted(salida, key=lambda x: x["nivel"] == "remision")  # estable: dentro de cada nivel, orden de aparición


_ABRE_SI = re.compile(r"^\W*(?:sí\b|si(?=\s*[,.;:!]))", re.IGNORECASE)  # "Sí, …"; no "Si la radiografía…"
_ABRE_NO = re.compile(r"^\W*no\b(?!\s+(?:obstante|solo|sólo)\b)", re.IGNORECASE)  # no "No obstante, …"


def apertura_contradictoria(respuesta: str, cubre: str) -> str | None:
    """"Sí" o "No" si el texto abre con esa palabra y el veredicto dice otra cosa."""
    if _ABRE_SI.match(respuesta) and cubre != "si":
        return "Sí"
    if _ABRE_NO.match(respuesta) and cubre not in ("no", "no_encontrado"):
        return "No"
    return None


def _misma_referencia(nombre: str, ausente: dict) -> bool:
    """¿El "no incluido" del modelo es una referencia que ya está en el bloque determinista?"""
    codigo, _, titulo = ausente["nombre"].partition(" - ")
    if ausente["tipo"] != "documento" and re.search(rf"\b{re.escape(codigo)}\b", nombre, re.IGNORECASE):
        return True
    clave = set(tokens(titulo or ausente["nombre"]))
    return bool(clave) and clave <= set(tokens(nombre))


def citas_verificadas(crudas: list[dict], pasajes: list[Pasaje], poliza: Poliza) -> tuple[list[dict], dict, list[dict]]:
    """Las citas que propuso el modelo, verificadas: (citas válidas renumeradas, {n del modelo: n
    nuevo}, descartes). La usan la respuesta y las funciones de la Fase 2 (pasos, radiografía)."""
    por_id = {p.id: p for p in pasajes}
    descartes: list[dict] = []
    # Citas: literal en un pasaje -> página calculada -> presente en esa página del PDF
    citas, renumerar = [], {}
    for c in crudas:
        # Primero el pasaje que el modelo indicó; si la cita no está ahí, los de su misma
        # sección (el texto repetido entre cláusulas no debe cambiar de cláusula), y al final el resto.
        indicado = por_id.get(c["pasaje"])
        misma = [p for p in pasajes if indicado and p is not indicado and p.trozo.seccion == indicado.trozo.seccion]
        candidatos = ([indicado] if indicado else []) + misma + [p for p in pasajes if p is not indicado and p not in misma]
        hallado = next(((p, u) for p in candidatos if (u := ubicar_cita(p.trozo.texto, c["texto_literal"]))), None)
        if hallado is None:
            descartes.append({"tipo": "cita", "n": c["n"], "texto": c["texto_literal"], "motivo": "no está literal en ningún pasaje"})
            continue
        p, ((a, b), literal, signo_ignorado) = hallado
        t = p.trozo
        paginas = t.paginas_de(a, b) or t.paginas
        # El tramo citado del pasaje, partido por página (la cita ya coincide con t.texto[a:b])
        tramos_por_pagina: dict[int, str] = {}
        for pag, ini, fin in t.segmentos:
            if ini < b and fin > a:
                tramos_por_pagina[pag] = f"{tramos_por_pagina.get(pag, '')} {t.texto[max(a, ini) : min(b, fin)]}".strip()
        en_pdf = verificar_en_pdf(poliza.pdf_bytes, list(tramos_por_pagina.items()), poliza.paginas_leidas)
        if not any(en_pdf.values()):
            descartes.append({"tipo": "cita", "n": c["n"], "texto": c["texto_literal"], "motivo": f"no está en la página {paginas} del PDF"})
            continue
        nuevo = len(citas) + 1
        renumerar[c["n"]] = nuevo
        citas.append(
            {
                "n": nuevo,
                "documento": poliza.nombre,
                "seccion": t.seccion,
                "articulo": t.articulo + (f" (parte {t.parte} de {t.partes})" if t.partes > 1 else ""),
                "pagina": paginas[0],
                "paginas": paginas,
                "texto_literal": literal,
                "pasaje": p.id,
                "trozo_id": t.id,
                "posicion": [a, b],
                "verificacion": {"en_pasaje": True, "puntuacion_final_ignorada": signo_ignorado, **en_pdf},
            }
        )
    return citas, renumerar, descartes


# El tope existe pero su cifra está en otro documento: (lo que dice la póliza, cómo se lo nombra a la persona, «súbelo»).
_OTRO_DOCUMENTO = [
    (re.compile(r"condiciones\s+particulares", re.I), "tus Condiciones Particulares", "súbelas"),
    (re.compile(r"solicitud\s*-?\s*certificado", re.I), "tu Solicitud-Certificado", "súbela"),
    (re.compile(r"certificado\s+de\s+seguro", re.I), "tu Certificado de Seguro", "súbelo"),
    (re.compile(r"plan\s+de\s+beneficios?|tabla\s+de\s+beneficios?|indicados?\s+en\s+el\s+plan|"
                r"tope\s+de\s+cobertura\s+convenido|especificado\s+en\s+la\s+tabla", re.I),
     "la tabla de beneficios de tu plan (el voucher o certificado que te dieron al comprarlo)", "súbela"),
]
# Una cifra de dinero o un número de unidades: "USD 300", "S/ 1,500", "US$ 50", "10 sesiones", "300 dólares".
_CIFRA = re.compile(r"(US\$|USD|U\$S|S/\.?|\$|€)\s*\d|\d[\d.,]*\s*(d[oó]lares|soles|euros|sesiones|noches|d[ií]as)", re.I)


def cifra_en_otro_documento(limite: dict | None, citas: list[dict], archivos: int) -> dict | None:
    """Si el límite remite a otro documento y no trae la cifra, qué decirle a la persona: dónde
    buscarla y que, si sube ese documento, se puede decir el monto. Determinista: no cambia el
    veredicto, solo hace accionable el «con límites»."""
    if not limite:
        return None
    cita = next((c for c in citas if c["n"] == limite.get("cita")), None)
    texto = f"{limite.get('descripcion', '')} {cita['texto_literal'] if cita else ''}"
    if _CIFRA.search(texto):
        return None
    donde, subelo = next(((nombre, verbo) for patron, nombre, verbo in _OTRO_DOCUMENTO if patron.search(texto)), (None, None))
    if donde is None:
        return None
    if archivos > 1:  # ya subió más de un documento y la cifra no está en ninguno de los pasajes
        return {"documento": donde, "aviso": f"El tope existe, pero no encontré la cifra en lo que subiste: búscala en {donde}."}
    return {"documento": donde,
            "aviso": f"El tope existe, pero la cifra está en {donde}. Búscala ahí, o {subelo} junto con esta póliza y te digo el monto."}


def _validar(crudo: dict, pasajes: list[Pasaje], poliza: Poliza, ausentes: list[dict] | None = None) -> tuple[dict, list[dict]]:
    citas, renumerar, descartes = citas_verificadas(crudo["citas"], pasajes, poliza)

    # Texto libre: no puede nombrar artículos, cláusulas ni documentos ausentes de las citas
    clausulas_doc = poliza.indice.vocabulario()[0]

    def sin_referencias_ajenas(texto: str, campo: str) -> str:
        recortado, quitadas = recortar(texto, citas, clausulas_doc)
        for q in quitadas:
            descartes.append({"tipo": "texto", "campo": campo, "texto": q["oracion"],
                              "motivo": f"nombra {', '.join(q['nombra'])}, que no está en las citas verificadas"})
        return recortado

    def con_citas(items: list[dict], campo: str) -> list[dict]:
        salida = []
        for it in items:
            refs = [renumerar[n] for n in it["citas"] if n in renumerar]
            if not refs:
                descartes.append({"tipo": campo, "texto": it["descripcion"], "motivo": "sin cita válida"})
                continue
            descripcion = sin_referencias_ajenas(it["descripcion"], campo)
            if descripcion:
                salida.append({"descripcion": descripcion, "citas": refs})
        return salida

    condiciones = con_citas(crudo["condiciones"], "condicion")
    exclusiones = con_citas(crudo["exclusiones_aplicables"], "exclusion")
    podrian_aplicar = con_citas(crudo.get("podrian_aplicar", []), "podria_aplicar")

    no_incluido = []
    for m in crudo["no_incluido_en_documento"]:
        cita = next((c for c in citas if c["n"] == renumerar.get(m["cita"])), None)
        tn, tc = tokens(m["nombre"]), tokens(cita["texto_literal"]) if cita else []
        if cita is None:
            descartes.append({"tipo": "no_incluido", "texto": m["nombre"], "motivo": "sin cita válida"})
        elif not tn or not any(tc[i : i + len(tn)] == tn for i in range(len(tc) - len(tn) + 1)):
            descartes.append({"tipo": "no_incluido", "texto": m["nombre"], "motivo": "el nombre no está en su cita"})
        elif _es_seccion_del_documento(m["nombre"], poliza.secciones):
            descartes.append({"tipo": "no_incluido", "texto": m["nombre"], "motivo": "sí es una sección del documento"})
        elif any(_misma_referencia(m["nombre"], a) for a in ausentes or []):
            descartes.append({"tipo": "no_incluido", "texto": m["nombre"], "motivo": "ya está en el bloque de mencionadas pero ausentes"})
        else:
            no_incluido.append({"nombre": m["nombre"], "por_que_importa": sin_referencias_ajenas(m["por_que_importa"], "no_incluido"),
                                "cita": cita["n"]})

    cubre, respuesta = crudo["cubre"], crudo["respuesta"].strip()
    degradado, apertura, ajuste = False, None, None
    # "Cubre con límites" va con un límite escrito en una cita verificada. Si el modelo no lo
    # nombra bien, el límite sale de la primera condición o exclusión citada: un "cubre" de más
    # es peor que un "con límites" de más, así que solo se pasa a "cubre" si no hay ninguna.
    pedido = crudo.get("limite") or {}
    cita_limite = renumerar.get(pedido.get("cita") or 0)
    descripcion_limite = sin_referencias_ajenas((pedido.get("descripcion") or "").strip(), "limite")
    limite = ({"descripcion": descripcion_limite, "cita": cita_limite}
              if cubre == "con_limites" and cita_limite and descripcion_limite else None)
    if cubre == "con_limites" and limite is None:
        respaldo = next(iter(condiciones + exclusiones), None)
        if respaldo:
            limite = {"descripcion": respaldo["descripcion"], "cita": respaldo["citas"][0]}
            ajuste = "límite tomado de la primera condición citada"
        else:
            cubre, ajuste = "si", "con_limites sin ningún límite ni condición citada"
            descartes.append({"tipo": "veredicto", "texto": "con_limites", "motivo": ajuste})
    if limite is not None:
        fuera = cifra_en_otro_documento(limite, citas, len(poliza.archivos or []))
        if fuera:
            limite = limite | {"cifra_en_otro_documento": fuera}
    razonamiento = sin_referencias_ajenas((crudo.get("razonamiento") or "").strip(), "razonamiento")
    if cubre == "fuera_de_alcance":
        respuesta, citas, razonamiento, limite = FUERA_DE_ALCANCE, [], "", None
        condiciones, exclusiones, podrian_aplicar, no_incluido = [], [], [], []
    elif cubre != "no_encontrado" and not citas:
        cubre, degradado, razonamiento, limite = "no_encontrado", True, "", None
        respuesta = f"{NO_ENCONTRADO} No pude respaldar ninguna afirmación con una cita literal del documento."
        condiciones, exclusiones, podrian_aplicar, no_incluido = [], [], [], []
    else:
        respuesta = sin_referencias_ajenas(respuesta, "respuesta")
        palabra = apertura_contradictoria(respuesta, cubre)
        if palabra:  # se marca, no se borra: mutilar la oración es peor que el problema
            apertura = {"palabra": palabra, "veredicto": cubre, "oracion": partir_primera_oracion(respuesta)[0]}
        if cubre == "no_encontrado" and not respuesta.startswith("No encontré"):
            respuesta = f"{NO_ENCONTRADO} {respuesta}".strip()
        elif not respuesta:
            respuesta = "Revisa abajo las condiciones y las citas del documento."

    return (
        {
            "cubre": cubre,
            "etiqueta_veredicto": ETIQUETA_VEREDICTO[cubre],
            "razonamiento": razonamiento,
            "limite": limite,
            "veredicto_ajustado": ajuste,
            "respuesta": respuesta,
            "apertura_contradictoria": apertura,
            "condiciones": condiciones,
            "exclusiones_aplicables": exclusiones,
            "podrian_aplicar": podrian_aplicar,
            "no_incluido_en_documento": no_incluido,
            "citas": citas,
            "veredicto_degradado": degradado,
        },
        descartes,
    )


# ---------------------------------------------------------------------------
# 3. Flujo
# ---------------------------------------------------------------------------


def _pasajes_dict(pasajes: list[Pasaje], consultas: list[str] | None = None) -> list[dict]:
    return [
        {
            "id": p.id,
            "rango": p.rango,
            "trozo_id": p.trozo.id,
            "seccion": p.trozo.seccion,
            "articulo": p.trozo.articulo,
            "parte": [p.trozo.parte, p.trozo.partes],
            "paginas": p.trozo.paginas,
            "texto": p.trozo.texto,
            **({"resaltado": resaltar(p.trozo.texto, consultas)} if consultas else {}),
        }
        for p in pasajes
    ]


def _solo_clausulas(pregunta: str, poliza: Poliza, proveedor: Proveedor | None, norm: dict | None,
                    error: Exception, k: int, usos: list[Uso], desde_cache: bool = False) -> dict:
    """Red de seguridad: sin texto generado, solo las cláusulas encontradas, resaltadas."""
    if norm:
        consultas = [*norm["variantes"], *norm.get("clausulas", []), *norm.get("terminos", []), pregunta]
        pasajes = recuperar_normalizada(poliza.indice, pregunta, norm, k=k)
    else:  # sin normalización: búsqueda por palabras con la pregunta tal cual
        consultas = [pregunta]
        con_vectores = not metodo_efectivo(poliza.indice).startswith("bm25")
        pasajes = recuperar(poliza.indice, pregunta, [], [], k=k, metodo="emb_pregunta" if con_vectores else "bm25_pregunta")
    if isinstance(error, LimiteAlcanzado):
        espera = f" Vuelve a intentar en unos {round(error.espera_segundos)} segundos." if error.espera_segundos else ""
        motivo = f"{getattr(error, 'motivo_publico', None) or 'Ahora mismo no puedo redactar respuestas.'}{espera}"
    elif isinstance(error, SalidaInvalida):
        motivo = "Esta vez no pude redactar la respuesta; puedes volver a preguntar."
    else:
        motivo = "No pude redactar la respuesta ahora."
    aviso = (
        f"{motivo} No generé una respuesta: estas son las cláusulas de tu póliza que encontré para tu "
        "pregunta, con las palabras de búsqueda resaltadas. Léelas tú; aquí no hay un veredicto."
    )
    return {
        "modo": "solo_clausulas",
        "pregunta": pregunta,
        "documento": poliza.nombre,
        "aviso": aviso,
        "cubre": None,
        "etiqueta_veredicto": ETIQUETA_VEREDICTO[None],
        "respuesta": None,
        "apertura_contradictoria": None,
        "condiciones": [],
        "exclusiones_aplicables": [],
        "podrian_aplicar": [],
        "no_incluido_en_documento": [],
        "citas": [],
        "mencionadas_ausentes": mencionadas_ausentes(pasajes, poliza),
        "secciones_revisadas": list(dict.fromkeys(f"{p.trozo.seccion} › {p.trozo.articulo}" for p in pasajes)),
        "pasajes": _pasajes_dict(pasajes, consultas),
        "normalizacion": norm,
        "proveedor": _info_proveedor(proveedor),
        "error": type(error).__name__,
        "error_detalle": str(error),  # mensaje propio ("se cortó al llegar al tope…"), sin contenido
        "uso": _uso(usos, desde_cache),
    }


def _info_proveedor(proveedor: Proveedor | None) -> dict | None:
    if proveedor is None:
        return None
    return {
        "nombre": proveedor.nombre,
        "modelo": proveedor.modelos["respuesta"],
        "reutiliza_datos": proveedor.reutiliza_datos,
        "aviso": proveedor.aviso,
    }


def _uso(usos: list[Uso], desde_cache: bool) -> dict:
    return {
        "llamadas": len(usos),
        "normalizacion_desde_cache": desde_cache,
        "detalle": [u.a_dict() for u in usos],
        "tokens": sum(u.tokens_entrada + u.tokens_salida for u in usos),
        "costo_usd": round(sum(u.costo_usd for u in usos), 6),
        "segundos": round(sum(u.segundos for u in usos), 2),
    }


def responder(pregunta: str, poliza: Poliza, proveedor: Proveedor | None = None, k: int = 5,
              avance: Callable[[str], None] | None = None, turnos: list[dict] | None = None) -> dict:
    """`avance`, si se da, recibe un texto por cada paso (la app lo muestra mientras espera).
    `turnos`: los anteriores de la misma conversación (pregunta, veredicto y razonamiento); la
    búsqueda usa también lo que la persona contó antes y el modelo responde encadenando."""
    turnos = (turnos or [])[-MAX_TURNOS:]
    proveedor = proveedor or obtener_proveedor()
    usos: list[Uso] = []
    avisar = avance or (lambda _texto: None)

    # Con embeddings la búsqueda usa la pregunta tal cual: la normalización (una llamada más al
    # modelo) solo hace falta para buscar con BM25. Medido en pruebas/resultados*.md.
    sin_normalizar = metodo_efectivo(poliza.indice) == "emb_pregunta" and (config("QMC_NORMALIZAR", NORMALIZAR) or NORMALIZAR) == "0"
    norm = SIN_NORMALIZACION | {"hechos": []} if sin_normalizar else cache_normalizacion.buscar(pregunta, poliza.sha256)
    desde_cache = norm is not None and not sin_normalizar
    if norm is None:
        avisar("Entendiendo tu pregunta…")
        try:
            norm, uso_n = normalizar(pregunta, proveedor, poliza.indice)
            usos.append(uso_n)
        except ErrorLLM as e:
            return _solo_clausulas(pregunta, poliza, proveedor, None, e, k, usos + ([e.uso] if e.uso else []))

    avisar("Buscando en tu póliza las cláusulas que aplican…")
    con_lo_anterior = "\n".join([*(t.get("pregunta", "") for t in turnos), pregunta]).strip()
    pasajes = recuperar_normalizada(poliza.indice, con_lo_anterior, norm, k=k)
    marca = nueva_marca()
    usuario = mensaje_respuesta(pregunta, norm["hechos"], poliza.secciones, pasajes_xml(pasajes), marca, turnos)
    avisar("Redactando la respuesta: suele tardar entre 5 y 10 segundos…")
    try:
        crudo, uso_r = proveedor.json("respuesta", sistema_respuesta(marca), usuario, ESQUEMA_RESPUESTA)
        usos.append(uso_r)
    except ErrorLLM as e:
        return _solo_clausulas(pregunta, poliza, proveedor, norm, e, k, usos + ([e.uso] if e.uso else []), desde_cache)

    avisar("Verificando cada cita contra el texto de tu póliza…")
    ausentes = mencionadas_ausentes(pasajes, poliza)
    final, descartes = _validar(crudo, pasajes, poliza, ausentes)
    return {
        "modo": "completo",
        "pregunta": pregunta,
        "documento": poliza.nombre,
        "aviso": None,
        **final,
        "mencionadas_ausentes": ausentes,
        "secciones_revisadas": list(dict.fromkeys(f"{p.trozo.seccion} › {p.trozo.articulo}" for p in pasajes)),
        "pasajes": _pasajes_dict(pasajes),
        "normalizacion": norm,
        "busqueda": metodo_efectivo(poliza.indice),
        "modelo_crudo": crudo,
        "descartes": descartes,
        "proveedor": _info_proveedor(proveedor),
        "uso": _uso(usos, desde_cache),
    }
