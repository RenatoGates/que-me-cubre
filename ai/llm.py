"""Capa del LLM detrás de una interfaz (sesión 08: salidas estructuradas).

El resto del código solo usa `obtener_proveedor().json(tarea, sistema, usuario, esquema)`.
El proveedor se elige con la variable QMC_PROVEEDOR (st.secrets o entorno):

- "claude" (por defecto): claude-haiku-5-5 por la API de Anthropic, de pago por token.
  Anthropic borra entradas y salidas de la API dentro de los 30 días; no es retención cero.
- "groq": openai/gpt-oss-120b en el plan gratuito de Groq, con Zero Data Retention activado
  en la cuenta. Era el proveedor del prototipo; su límite por minuto rompía las demos.
- "gemini": gemini-3.8-flash en el plan gratuito de Google AI Studio. Alternativa manual:
  en ese plan Google puede usar lo enviado para mejorar sus productos y personas pueden
  revisarlo, así que la interfaz lo advierte.

No hay respaldo automático: si el proveedor elegido falla, llega a su límite o el modelo no
genera un JSON válido, se informa (LimiteAlcanzado / ProveedorNoDisponible / SalidaInvalida)
y la app decide qué mostrar. Nunca cambia de
modelo ni de proveedor por su cuenta. Las claves vienen de .env o st.secrets.

Registro: cada falla de una llamada deja una línea en stderr (en Streamlit Cloud, los logs
de "Manage app") con la tarea, el código HTTP, el código de error de Groq y su mensaje.
Nunca la pregunta, los pasajes ni lo que generó el modelo: del mensaje se borran los
valores entre comillas (pueden ser texto generado) y el id de la organización.
"""

from __future__ import annotations

import json
import logging
import os
import re
import sys
import time
from abc import ABC, abstractmethod
from contextlib import contextmanager
from dataclasses import dataclass
from typing import Literal

# Las tareas de la Fase 2 (triage, pasos, radiografia, superposicion) usan el modelo de "respuesta"
Tarea = str

ESPERA_MAXIMA_REINTENTO = 8.0  # s: si el proveedor pide esperar más, se avisa en vez de esperar

log = logging.getLogger("qmc.llm")
if not log.handlers:  # Streamlit no configura el registro raíz: sin esto, INFO no se vería
    _manejador = logging.StreamHandler(sys.stderr)
    _manejador.setFormatter(logging.Formatter("%(asctime)s qmc.llm %(levelname)s %(message)s"))
    log.addHandler(_manejador)
    log.setLevel(logging.INFO)
    log.propagate = False

_ENTRE_COMILLAS = re.compile(r"'([^'\n]*)'|\"([^\"\n]*)\"")
_CAMPO = re.compile(r"[a-z_]{1,40}")  # nombres de campo del esquema ("podrian_aplicar"): se dejan
_ORGANIZACION = re.compile(r"org_[A-Za-z0-9]+")


def mensaje_seguro(texto: str | None, limite: int = 400) -> str:
    """El mensaje de error del proveedor, sin nada que pueda venir de la pregunta, de la
    póliza o de lo generado: los valores entre comillas se reemplazan por '...' (salvo nombres
    de campo) y el id de la organización también."""

    def cambiar(m: re.Match) -> str:
        valor = m.group(1) if m.group(1) is not None else m.group(2)
        return m.group(0) if _CAMPO.fullmatch(valor) else "'...'"

    limpio = _ORGANIZACION.sub("org_...", _ENTRE_COMILLAS.sub(cambiar, texto or ""))
    return " ".join(limpio.split())[:limite]


class ErrorLLM(RuntimeError):
    """El proveedor no devolvió una salida utilizable.

    `tokens` (entrada, salida) y `uso`: lo que el proveedor cobró aunque la salida no sirva
    (un corte por tope se paga entero). Quien atrapa el error lo suma al gasto, para que el
    tope global cuente también las llamadas fallidas."""

    tokens: tuple[int, int] | None = None
    uso: "Uso | None" = None


class LimiteAlcanzado(ErrorLLM):
    """El plan gratuito llegó a su límite (HTTP 429)."""

    def __init__(self, mensaje: str, espera_segundos: float | None = None):
        super().__init__(mensaje)
        self.espera_segundos = espera_segundos


class ProveedorNoDisponible(ErrorLLM):
    """Sin conexión, tiempo agotado o error del servidor del proveedor."""


class SalidaInvalida(ErrorLLM):
    """El modelo no produjo un JSON válido: se cortó al llegar al tope de tokens, no cumplió
    el esquema o no se pudo leer. Ojo: con json_schema, Groq informa el corte por tope como
    400 json_validate_failed ("max completion tokens reached…"), no como finish_reason
    "length"; por eso "JSON inválido" casi siempre es "se acabó el tope"."""


def config(nombre: str, defecto: str | None = None) -> str | None:
    """Lee una variable de st.secrets (Streamlit) o del entorno (.env en local)."""
    try:
        import streamlit as st

        if nombre in st.secrets:
            return str(st.secrets[nombre])
    except Exception:  # noqa: BLE001 - fuera de Streamlit, o sin secrets.toml
        pass
    return os.environ.get(nombre, defecto)


@dataclass
class Uso:
    proveedor: str
    modelo: str
    tokens_entrada: int
    tokens_salida: int  # incluye el razonamiento: el plan gratuito lo cuenta igual
    segundos: float
    tokens_razonamiento: int = 0
    precios: tuple[float, float] = (0.0, 0.0)  # USD por millón de tokens (entrada, salida)

    @property
    def costo_usd(self) -> float:
        return (self.tokens_entrada * self.precios[0] + self.tokens_salida * self.precios[1]) / 1e6

    def a_dict(self) -> dict:
        return {
            "proveedor": self.proveedor,
            "modelo": self.modelo,
            "tokens_entrada": self.tokens_entrada,
            "tokens_salida": self.tokens_salida,
            "tokens_razonamiento": self.tokens_razonamiento,
            "segundos": round(self.segundos, 2),
            "costo_usd": round(self.costo_usd, 6),
        }


@contextmanager
def _sin_observar(tarea: str, proveedor: str, modelo: str):
    yield lambda **_datos: None


# El backend lo reemplaza por el de Langfuse (backend/observabilidad.py). Recibe la tarea, el
# modelo, el uso y el tipo de falla: nunca el texto de la póliza ni lo generado.
observar = _sin_observar


class Proveedor(ABC):
    precios: tuple[float, float] = (0.0, 0.0)
    nombre: str
    variable_clave: str
    modelos: dict[str, str]  # tarea -> modelo
    reutiliza_datos: bool
    aviso: str  # lo que la interfaz debe decir sobre lo que se envía

    def __init__(self) -> None:
        self.clave = config(self.variable_clave)
        if not self.clave:
            raise ErrorLLM(f"Falta {self.variable_clave} (en .env en local o en Settings > Secrets en Streamlit Cloud).")

    @abstractmethod
    def _llamar(self, tarea: Tarea, modelo: str, sistema: str, usuario: str, esquema: dict) -> tuple[str, int, int, int]:
        """Devuelve (texto JSON, tokens de entrada, tokens de salida, de ellos de razonamiento)."""

    def json(self, tarea: Tarea, sistema: str, usuario: str, esquema: dict) -> tuple[dict, Uso]:
        modelo = self.modelos.get(tarea, self.modelos["respuesta"])
        t0 = time.perf_counter()
        with observar(tarea, self.nombre, modelo) as anotar:
            try:
                texto, t_in, t_out, t_razon = self._llamar(tarea, modelo, sistema, usuario, esquema)
                try:
                    datos = json.loads(texto)
                except json.JSONDecodeError as e:
                    log.warning("%s %s: JSON ilegible | %d caracteres | %d+%d tokens", self.nombre, tarea, len(texto), t_in, t_out)
                    error = SalidaInvalida("El modelo devolvió un JSON inválido.")
                    error.tokens = (t_in, t_out)
                    raise error from e
            except ErrorLLM as e:
                if e.tokens:
                    e.uso = Uso(self.nombre, modelo, e.tokens[0], e.tokens[1], time.perf_counter() - t0, 0, self.precios)
                    anotar(uso=e.uso)
                anotar(error=type(e).__name__, detalle=str(e))
                raise
            uso = Uso(self.nombre, modelo, t_in, t_out, time.perf_counter() - t0, t_razon, self.precios)
            anotar(uso=uso)
        return datos, uso


# ---------------------------------------------------------------------------
# Claude (por defecto)
# ---------------------------------------------------------------------------


def uso_fallido(e: ErrorLLM) -> dict:
    """El bloque "uso" de una salida sin modelo: lo que se cobró por la llamada que no sirvió
    (0 si el proveedor no cobró nada), para que el tope global de gasto lo cuente."""
    if e.uso is None:
        return {"llamadas": 0, "costo_usd": 0.0, "segundos": 0.0, "detalle": []}
    return {"llamadas": 1, "costo_usd": round(e.uso.costo_usd, 6), "segundos": round(e.uso.segundos, 2),
            "detalle": [e.uso.a_dict()]}


def _json_completo(texto: str) -> bool:
    """¿El texto es un objeto JSON entero? (con json_schema, si cierra, cumple el esquema)."""
    try:
        return isinstance(json.loads(texto), dict)
    except (json.JSONDecodeError, TypeError):
        return False


class ProveedorClaude(Proveedor):
    nombre = "claude"
    variable_clave = "ANTHROPIC_API_KEY"
    reutiliza_datos = False
    aviso = (
        "Tu pregunta y los fragmentos de la póliza que encontré se envían a Anthropic para redactar la "
        "respuesta (modelo Claude Haiku). Anthropic no usa lo enviado por su API para entrenar sus modelos "
        "y lo borra dentro de los 30 días."
    )
    # El tope de salida incluye el razonamiento (adaptativo, siempre activo en Haiku 5.5).
    # Respuesta con esfuerzo bajo: medido en las 10 preguntas, mismos veredictos aceptables que
    # con medio y la mitad de espera (pruebas/resultados.md y resultados_medium.md).
    _MAX_TOKENS = {"normalizacion": 2000, "respuesta": 8000, "triage": 1000, "pasos": 6000, "radiografia": 12000,
                   "superposicion": 4000}

    def __init__(self) -> None:
        super().__init__()
        self._ESFUERZO = {"normalizacion": "low", "respuesta": config("QMC_ESFUERZO_RESPUESTA", "low") or "low"}
        modelo = config("QMC_MODELO", "claude-haiku-5-5")
        self.modelos = {"normalizacion": config("QMC_MODELO_NORMALIZACION", modelo), "respuesta": modelo}
        self.precios = (float(config("QMC_PRECIO_ENTRADA_USD_MTOK", "0.10")),
                        float(config("QMC_PRECIO_SALIDA_USD_MTOK", "0.50")))
        import anthropic

        self.cliente = anthropic.Anthropic(api_key=self.clave, max_retries=1, timeout=60.0)

    def _llamar(self, tarea, modelo, sistema, usuario, esquema):
        import anthropic

        tope, esfuerzo = self._MAX_TOKENS.get(tarea, 4000), self._ESFUERZO.get(tarea, "low")

        def registrar(e: Exception) -> str:
            mensaje = mensaje_seguro(getattr(e, "message", "") or "")
            log.warning("claude %s: %s %s | tope %d | esfuerzo %s | %s", tarea, type(e).__name__,
                        getattr(e, "status_code", "-"), tope, esfuerzo, mensaje or "(sin mensaje)")
            return mensaje

        try:
            r = self.cliente.messages.create(
                model=modelo,
                max_tokens=tope,
                system=sistema,
                messages=[{"role": "user", "content": usuario}],
                output_config={"effort": esfuerzo, "format": {"type": "json_schema", "schema": esquema}},
            )
        except anthropic.RateLimitError as e:
            registrar(e)
            raise LimiteAlcanzado("Claude: se alcanzó el límite de la cuenta.",
                                  _segundos(e.response.headers.get("retry-after"))) from e
        except (anthropic.AuthenticationError, anthropic.PermissionDeniedError) as e:
            registrar(e)
            raise ErrorLLM("La clave de Anthropic no es válida.") from e
        except anthropic.APIStatusError as e:
            mensaje = registrar(e)
            if e.status_code >= 500:
                raise ProveedorNoDisponible("Claude no responde en este momento.") from e
            if "credit balance" in mensaje.lower():
                raise LimiteAlcanzado("Claude: la cuenta se quedó sin saldo.") from e
            raise ErrorLLM(f"Claude rechazó la solicitud ({e.status_code}).") from e
        except anthropic.APIConnectionError as e:  # incluye el tiempo agotado
            registrar(e)
            raise ProveedorNoDisponible("Claude no responde en este momento.") from e

        u = r.usage
        entrada = (u.input_tokens + (getattr(u, "cache_read_input_tokens", 0) or 0)
                   + (getattr(u, "cache_creation_input_tokens", 0) or 0))
        texto = next((b.text for b in r.content if b.type == "text"), "")
        if r.stop_reason == "max_tokens" and _json_completo(texto):
            # Visto en el banco congelado: el JSON sale entero y después el modelo sigue
            # razonando hasta el tope. La respuesta está completa: se usa (y se paga igual).
            log.warning("claude %s: stop_reason max_tokens con el JSON ya completo | %d+%d tokens | tope %d",
                        tarea, entrada, u.output_tokens, tope)
            return texto, entrada, u.output_tokens, 0
        if r.stop_reason in ("max_tokens", "refusal"):
            log.warning("claude %s: stop_reason %s | %d+%d tokens | tope %d", tarea, r.stop_reason, entrada, u.output_tokens, tope)
            error = SalidaInvalida(f"Claude: la respuesta se cortó al llegar al tope de {tope} tokens."
                                   if r.stop_reason == "max_tokens" else "Claude declinó responder esta consulta.")
            error.tokens = (entrada, u.output_tokens)
            raise error
        return texto, entrada, u.output_tokens, 0


# ---------------------------------------------------------------------------
# Groq (proveedor del prototipo)
# ---------------------------------------------------------------------------


class ProveedorGroq(Proveedor):
    nombre = "groq"
    variable_clave = "GROQ_API_KEY"
    reutiliza_datos = False
    aviso = (
        "Tu pregunta y los fragmentos de la póliza que encontré se envían a Groq para redactar la "
        "respuesta (modelo openai/gpt-oss-120b). La cuenta tiene activada la retención cero de datos: "
        "Groq no los guarda ni los reutiliza."
    )
    # Tope de salida (incluye el razonamiento). La respuesta pasó de 3000 a 3800: la más larga
    # medida usó 2550 y 2 de 27 llamadas se quedaron sin texto al primer intento; un corte por
    # tope llega como 400 json_validate_failed. Para 120b, Groq admite la llamada por la
    # entrada estimada, sin sumar el tope (pruebas/opciones.md): subirlo no cambia la admisión
    # por minuto, solo deja que una respuesta larga termine. Lo consumido es lo generado; P02,
    # la entrada más grande (3734), llegaría a 7534 de 8000 si usara el tope entero.
    _ESFUERZO = {"normalizacion": "low", "respuesta": "medium"}
    _MAX_TOKENS = {"normalizacion": 1200, "respuesta": 3800}

    def __init__(self) -> None:
        super().__init__()
        modelo = config("QMC_MODELO", "openai/gpt-oss-120b")
        self.modelos = {"normalizacion": config("QMC_MODELO_NORMALIZACION", modelo), "respuesta": modelo}
        from groq import Groq

        # max_retries=0: el SDK reintentaría los 429 esperando hasta un minuto; aquí se decide abajo.
        self.cliente = Groq(api_key=self.clave, max_retries=0, timeout=60.0)

    def _llamar(self, tarea, modelo, sistema, usuario, esquema):
        import groq

        def pedir():
            return self.cliente.chat.completions.create(
                model=modelo,
                messages=[{"role": "system", "content": sistema}, {"role": "user", "content": usuario}],
                response_format={
                    "type": "json_schema",
                    "json_schema": {"name": tarea, "strict": True, "schema": esquema},
                },
                reasoning_effort=self._ESFUERZO.get(tarea, "low"),
                include_reasoning=False,
                max_completion_tokens=self._MAX_TOKENS.get(tarea, 4000),
            )

        tope, esfuerzo = self._MAX_TOKENS.get(tarea, 4000), self._ESFUERZO.get(tarea, "low")
        for intento in (1, 2):
            try:
                r = pedir()
                break
            except groq.RateLimitError as e:  # un 429 no gasta tokens: esperar ≤ 8 s no gasta cuota
                espera = _segundos(e.response.headers.get("retry-after"))
                _registrar(tarea, tope, esfuerzo, e, f"retry-after {espera}")
                if intento == 1 and espera is not None and espera <= ESPERA_MAXIMA_REINTENTO:
                    time.sleep(espera)
                    continue
                raise LimiteAlcanzado("Groq: se alcanzó el límite del plan gratuito.", espera) from e
            except groq.AuthenticationError as e:
                _registrar(tarea, tope, esfuerzo, e)
                raise ErrorLLM("La clave de Groq no es válida.") from e
            except (groq.APIConnectionError, groq.APITimeoutError, groq.InternalServerError) as e:
                _registrar(tarea, tope, esfuerzo, e)
                raise ProveedorNoDisponible("Groq no responde en este momento.") from e
            except groq.APIStatusError as e:
                codigo, mensaje = _registrar(tarea, tope, esfuerzo, e)
                if e.status_code == 413:  # la petición sola supera los tokens por minuto del plan
                    raise LimiteAlcanzado("Groq: la consulta supera el límite por minuto del plan gratuito.") from e
                if e.status_code == 400 and (codigo == "json_validate_failed" or "json_validate_failed" in (e.response.text or "")):
                    if "max completion tokens" in mensaje:
                        raise SalidaInvalida(f"Groq: la respuesta se cortó al llegar al tope de {tope} tokens.") from e
                    raise SalidaInvalida("Groq: el modelo no generó un JSON que cumpla el esquema.") from e
                raise ErrorLLM(f"Groq rechazó la solicitud ({e.status_code}).") from e

        eleccion = r.choices[0]
        if eleccion.finish_reason == "length":
            log.warning("groq %s: finish_reason length | %d+%d tokens | tope %d | razonamiento %s",
                        tarea, r.usage.prompt_tokens, r.usage.completion_tokens, tope, esfuerzo)
            raise SalidaInvalida("La respuesta del modelo se cortó por longitud.")
        detalle = getattr(r.usage, "completion_tokens_details", None)
        razon = getattr(detalle, "reasoning_tokens", 0) or 0
        return eleccion.message.content or "", r.usage.prompt_tokens, r.usage.completion_tokens, razon


# ---------------------------------------------------------------------------
# Gemini (alternativa manual)
# ---------------------------------------------------------------------------


class ProveedorGemini(Proveedor):
    nombre = "gemini"
    variable_clave = "GEMINI_API_KEY"
    reutiliza_datos = True
    aviso = (
        "Atención: estás usando el plan gratuito de Google Gemini. Tu pregunta y los fragmentos de la "
        "póliza se envían a Google, que puede usarlos para mejorar sus productos, y personas pueden "
        "revisarlos. No subas pólizas con datos personales mientras uses este proveedor."
    )

    def __init__(self) -> None:
        super().__init__()
        self.modelos = {
            "normalizacion": config("QMC_MODELO_NORMALIZACION", "gemini-3.5-flash-lite"),
            "respuesta": config("QMC_MODELO", "gemini-3.8-flash"),
        }
        from google import genai
        from google.genai import types

        # attempts=1: sin reintentos automáticos
        self.cliente = genai.Client(
            api_key=self.clave,
            http_options=types.HttpOptions(timeout=60_000, retry_options=types.HttpRetryOptions(attempts=1)),
        )

    def _llamar(self, tarea, modelo, sistema, usuario, esquema):
        from google.genai import errors, types

        ajustes = {
            "system_instruction": sistema,
            "response_mime_type": "application/json",
            "response_json_schema": esquema,
        }
        if tarea == "respuesta":
            ajustes["thinking_config"] = types.ThinkingConfig(thinking_level="medium")
        try:
            r = self.cliente.models.generate_content(
                model=modelo, contents=usuario, config=types.GenerateContentConfig(**ajustes)
            )
        except errors.ClientError as e:
            if e.code == 429:
                raise LimiteAlcanzado("Gemini: se alcanzó el límite del plan gratuito.") from e
            if e.code in (401, 403):
                raise ErrorLLM("La clave de Gemini no es válida.") from e
            raise ErrorLLM(f"Gemini rechazó la solicitud ({e.code}).") from e
        except errors.ServerError as e:
            raise ProveedorNoDisponible("Gemini no responde en este momento.") from e
        u = r.usage_metadata
        razon = (u.thoughts_token_count or 0) if u else 0
        salida = (u.candidates_token_count or 0) + razon if u else 0
        return r.text or "", (u.prompt_token_count or 0) if u else 0, salida, razon


# ---------------------------------------------------------------------------

# ---------------------------------------------------------------------------
# Grabado: para maquetar y sacar capturas sin gastar cuota (nunca en la app desplegada)
# ---------------------------------------------------------------------------


class ProveedorGrabado(Proveedor):
    """Devuelve la salida cruda que el modelo ya dio para esa misma pregunta, guardada en
    pruebas/salidas/ (y, si no está ahí, en pruebas/estabilidad/). Todo lo demás corre de
    verdad con el código actual: la búsqueda, la verificación de citas contra el PDF y el
    bloque de lo mencionado pero ausente. Una pregunta sin grabación se comporta como un
    proveedor caído (red de seguridad). Se elige a mano con QMC_PROVEEDOR=grabado; con
    QMC_GRABACIONES="estabilidad/P02_3" se fuerza una grabación concreta."""

    nombre = "grabado"
    variable_clave = ""
    reutiliza_datos = False
    aviso = "Respuesta grabada en pruebas/: no se llamó al modelo ahora (sirve para maquetar sin gastar cuota)."
    modelos = {"normalizacion": "grabado", "respuesta": "grabado"}

    def __init__(self) -> None:  # noqa: D107 - no necesita clave
        from pathlib import Path

        from ai.cache_normalizacion import texto_clave

        pruebas = Path(__file__).resolve().parent.parent / "pruebas"
        forzadas = [pruebas / f"{x.strip()}.json" for x in (config("QMC_GRABACIONES", "") or "").split(",") if x.strip()]
        rutas = forzadas + sorted((pruebas / "salidas").glob("P*.json")) + sorted((pruebas / "estabilidad").glob("P*.json"))
        self._texto_clave = texto_clave
        self._grabadas: dict[str, dict] = {}
        for ruta in rutas:
            r = json.loads(ruta.read_text(encoding="utf-8"))
            if r.get("modelo_crudo"):
                self._grabadas.setdefault(texto_clave(r["pregunta"]), r["modelo_crudo"])

    def _llamar(self, tarea, modelo, sistema, usuario, esquema):  # pragma: no cover - no se usa
        raise NotImplementedError

    def json(self, tarea: Tarea, sistema: str, usuario: str, esquema: dict) -> tuple[dict, Uso]:
        if tarea == "respuesta" and "<pregunta>" in usuario:
            pregunta = usuario.rsplit("<pregunta>", 1)[1].split("</pregunta>")[0].strip()
            crudo = self._grabadas.get(self._texto_clave(pregunta))
            if crudo is not None:
                return json.loads(json.dumps(crudo)), Uso(self.nombre, "grabado", 0, 0, 0.0)
        raise ProveedorNoDisponible("No hay una respuesta grabada para esta pregunta (proveedor de maqueta).")


PROVEEDORES: dict[str, type[Proveedor]] = {"claude": ProveedorClaude, "groq": ProveedorGroq, "gemini": ProveedorGemini, "grabado": ProveedorGrabado}


def nombre_proveedor() -> str:
    return (config("QMC_PROVEEDOR", "claude") or "claude").strip().lower()


def obtener_proveedor() -> Proveedor:
    nombre = nombre_proveedor()
    if nombre not in PROVEEDORES:
        raise ErrorLLM(f"QMC_PROVEEDOR='{nombre}' no existe; usa: {', '.join(PROVEEDORES)}.")
    return PROVEEDORES[nombre]()


def _registrar(tarea: str, tope: int, esfuerzo: str, e: Exception, extra: str = "") -> tuple[str | None, str]:
    """Una línea en stderr por cada falla de Groq: tarea, HTTP, código y mensaje de Groq
    (limpio con mensaje_seguro). No incluye la pregunta, los pasajes ni failed_generation.
    Devuelve (código de error, mensaje limpio) para clasificar la falla."""
    status = getattr(e, "status_code", None)
    codigo, mensaje = None, ""
    respuesta = getattr(e, "response", None)
    if respuesta is not None:
        try:
            error = json.loads(respuesta.text or "{}").get("error") or {}
            codigo, mensaje = error.get("code"), mensaje_seguro(error.get("message"))
        except (ValueError, AttributeError):
            mensaje = ""
    log.warning("groq %s: %s %s %s | tope %d | razonamiento %s%s | %s", tarea, type(e).__name__, status or "-",
                codigo or "-", tope, esfuerzo, f" | {extra}" if extra else "", mensaje or "(sin mensaje)")
    return codigo, mensaje


def _segundos(valor: str | None) -> float | None:
    try:
        return float(valor) if valor is not None else None
    except ValueError:
        return None
