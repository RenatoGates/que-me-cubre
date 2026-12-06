"""Sinónimos del vocabulario de pólizas para la búsqueda por palabras (BM25).

La persona escribe "avisar a mi familia"; la póliza dice "transmisión de mensajes urgentes".
BM25 solo encuentra palabras que están en el texto, así que a la pregunta se le agregan las
palabras de la póliza que corresponden a lo que contó. Es una tabla fija, sin modelo: no
cuesta nada y siempre da lo mismo. Los embeddings reciben la pregunta tal cual.

Cada entrada es (expresión de la persona, palabras de la póliza que se agregan). Las
expresiones se buscan sin tildes y en minúsculas.
"""

from __future__ import annotations

import re
import unicodedata

SINONIMOS: list[tuple[str, str]] = [
    # comunicación con la familia
    (r"\b(avis|comunic|llam|contact|inform)\w* (a )?(mi |mis )?(famil|espos|papa|mama|padres|hij|herman|parient)",
     "transmisión de mensajes urgentes"),
    # equipaje
    (r"\b(malet|valij|equipaje|mochila)\w*.{0,40}\b(perd|extravi|no lleg|no aparec|robar)"
     r"|\b(perd|extravi|robar)\w*.{0,30}\b(malet|valij|equipaje|mochila)",
     "pérdida extravío de equipaje"),
    (r"\b(malet|valij|equipaje)\w*.{0,40}\b(tarde|despues|demor|retras|dias)", "demora de equipaje"),
    # vuelos
    (r"\bvuelo\w*.{0,30}\b(retras|demor|atras|cancel|tarde)|\b(retras|demor|atras|cancel)\w*.{0,30}\bvuelo",
     "vuelo demorado o cancelado demora"),
    # viaje
    (r"\b(cancel|anul|suspend)\w* (el |mi )?viaje|\bno pude (viajar|ir)\b", "cancelación del viaje"),
    (r"\b(regres|volv|retorn)\w* (antes|adelantad)|\binterrump", "interrupción del viaje regreso anticipado"),
    # salud
    (r"\b(dentist|muela|diente|odontolog)", "odontológica odontológicos urgencia"),
    (r"\b(internad|internar|internaron|hospitaliz)", "hospitalización internación"),
    (r"\b(pastilla|remedio|medicina|receta)", "medicamentos farmacéuticos"),
    (r"\bpresion (alta|arterial)|\bse me subio la presion|\bhipertens", "tensión arterial hipertensión"),
    (r"\b(ya tenia|desde hace|de antes|cronic|diabet|asma)", "preexistente enfermedad crónica preexistencia"),
    (r"\b(embaraz|dar a luz|parto|cesarea|gestacion)", "embarazo parto"),
    (r"\b(trago|borrach|ebri|alcohol|cerveza|licor)", "bebidas alcohólicas ebriedad alcohol"),
    (r"\b(estetic|lipo|cosmetic|rinoplast)", "cirugía estética tratamientos cosméticos"),
    (r"\b(deporte|parapente|buceo|bucear|esqui|surf|escalad|alpinis|andinis|rafting|paracaid)",
     "deportes riesgosos práctica de deportes"),
    (r"\b(murio|fallecio|muerte|fallecimiento)", "fallecimiento muerte"),
    (r"\b(cuerpo|restos)\b.{0,30}\b(traer|trasladar|llevar|repatri)|\brepatri", "repatriación restos mortales"),
    # trámites y documentos
    (r"\b(abogad|denuncia|me acusan|juicio|fianza)", "asistencia legal defensa"),
    (r"\b(pasaporte|dni|documentos|visa)\b", "extravío robo de documentos"),
    (r"\b(grua|se malogro|se averio|desperfecto)", "traslado grúa desperfecto mecánico vehículo"),
]

_COMPILADOS = [(re.compile(p), extra) for p, extra in SINONIMOS]


def _plano(texto: str) -> str:
    sin = unicodedata.normalize("NFKD", texto.lower())
    return "".join(c for c in sin if not unicodedata.combining(c))


def agregados(pregunta: str) -> list[str]:
    """Las palabras de la póliza que corresponden a la pregunta, sin repetir."""
    plano = _plano(pregunta)
    return list(dict.fromkeys(extra for patron, extra in _COMPILADOS if patron.search(plano)))


def expandir(pregunta: str) -> str:
    """La pregunta más las palabras de la póliza que le corresponden (para BM25)."""
    extra = agregados(pregunta)
    return f"{pregunta} {' '.join(extra)}" if extra else pregunta
