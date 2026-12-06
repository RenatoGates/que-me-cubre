"""Genera las páginas legales publicadas en GitHub Pages: la política de privacidad
(docs/privacidad.md) y los términos y condiciones (docs/terminos.md), con el mismo diseño.

GitHub Pages publica la carpeta docs/ de main en https://renatogates.github.io/que-me-cubre/.
- /privacidad/ (docs/privacidad/index.html) y /terminos/ (docs/terminos/index.html): las URL
  para Google Cloud (pantalla de consentimiento de OAuth), la ficha de Google Play y la app.
- /privacidad.html, la dirección vieja de la política, queda como redirección.
- / (docs/index.html): el inicio, con enlaces a las dos.
El texto sale solo de los .md: si cambian, se editan (con su fecha) y se vuelve a correr esto.

    python pruebas/generar_paginas.py           # escribe las páginas
    python pruebas/generar_paginas.py --revisar # código 1 si las páginas no están al día con los .md

Lo que cada .md tiene que traer (si falta algo, no genera nada):
- `# Título`, y debajo `Última actualización: DD/MM/AAAA`.
- Un resumen opcional en líneas que empiezan con `> `.
- Secciones `## 1. Título` numeradas de corrido; dentro, párrafos, listas de un nivel, `### Subtítulos`
  y avisos destacados en una línea que empieza con `! `.
- Al final, después de `---`, el responsable y el contacto.
"""

from __future__ import annotations

import html
import re
import sys
import unicodedata

from comun import RAIZ, utf8

DOCS = RAIZ / "docs"
BASE = "https://renatogates.github.io/que-me-cubre/"
REPO = "https://github.com/RenatoGates/que-me-cubre/blob/main/docs/"
# carpeta → (archivo .md, cuántas secciones, descripción para buscadores, nombre corto)
DOCUMENTOS = {
    "privacidad": ("privacidad.md", 10, "Qué datos guarda ¿Qué Cubre?, para qué, con quién los comparte, cuánto tiempo y cómo borrarlos.",
                   "Política de privacidad"),
    "terminos": ("terminos.md", 12, "Las condiciones de uso de ¿Qué Cubre?: qué es, qué no garantiza, el pago y tu cuenta.",
                 "Términos y condiciones"),
}
URL = BASE + "privacidad/"  # la de la política, la que piden Google Cloud y Play


def slug(texto: str) -> str:
    """Id de ancla estable y legible: sin tildes, en minúsculas, con guiones."""
    t = unicodedata.normalize("NFKD", texto).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9]+", "-", t).strip("-")


def en_linea(t: str) -> str:
    """Negritas, enlaces [texto](url) y <url> del markdown de la política."""
    t = html.escape(t, quote=False)
    t = re.sub(r"&lt;(https?://[^&]+)&gt;", r'<a href="\1">\1</a>', t)
    t = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", r'<a href="\2">\1</a>', t)
    t = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", t)
    return t


def bloques(lineas: list[str]) -> str:
    """Párrafos, listas de un nivel y subtítulos (###)."""
    partes, parrafo, lista = [], [], []

    def cerrar() -> None:
        if parrafo:
            partes.append(f"<p>{en_linea(' '.join(parrafo))}</p>")
            parrafo.clear()
        if lista:
            partes.append("<ul>" + "".join(f"<li>{en_linea(i)}</li>" for i in lista) + "</ul>")
            lista.clear()

    for linea in lineas:
        s = linea.strip()
        if not s:
            cerrar()
        elif s.startswith("### "):
            cerrar()
            partes.append(f"<h3>{en_linea(s[4:])}</h3>")
        elif s.startswith("! "):
            cerrar()
            partes.append(f'<p class="aviso">{en_linea(s[2:])}</p>')
        elif s.startswith("- "):
            if parrafo:
                cerrar()
            lista.append(s[2:])
        elif lista and linea.startswith("  "):
            lista[-1] += " " + s
        else:
            if lista:
                cerrar()
            parrafo.append(s)
    cerrar()
    return "\n".join(partes)


def leer(md: str, archivo: str, n_secciones: int) -> dict:
    """Separa el .md en título, fecha, resumen, secciones y responsable, y comprueba su forma."""
    lineas = md.splitlines()
    titulo = next((l[2:].strip() for l in lineas if l.startswith("# ")), "")
    fecha = next((m.group(1) for l in lineas if (m := re.fullmatch(r"Última actualización: (\d\d/\d\d/\d{4})", l.strip()))), "")
    resumen = " ".join(l[1:].strip() for l in lineas if l.startswith(">"))
    secciones, actual, pie, en_pie = [], None, [], False
    for linea in lineas:
        if linea.strip() == "---":
            en_pie = True
        elif en_pie:
            pie.append(linea)
        elif m := re.fullmatch(r"## (\d+)\. (.+)", linea.strip()):
            actual = {"n": int(m.group(1)), "titulo": m.group(2), "lineas": []}
            secciones.append(actual)
        elif linea.startswith("## "):
            raise SystemExit(f"Sección sin número: {linea!r}")
        elif actual is not None:
            actual["lineas"].append(linea)
    problemas = []
    if not titulo:
        problemas.append("falta el título (# ...)")
    if not fecha:
        problemas.append("falta «Última actualización: DD/MM/AAAA»")
    if [s["n"] for s in secciones] != list(range(1, n_secciones + 1)):
        problemas.append(f"las secciones tienen que ser 1 a {n_secciones}, de corrido: {[s['n'] for s in secciones]}")
    if not any("Responsable" in l for l in pie) or not any("@" in l for l in pie):
        problemas.append("al final, después de ---, faltan el responsable y el correo de contacto")
    if problemas:
        raise SystemExit(f"docs/{archivo}: " + "; ".join(problemas))
    for s in secciones:
        s["id"] = slug(s["titulo"])
    return {"titulo": titulo, "fecha": fecha, "resumen": resumen, "secciones": secciones, "pie": bloques(pie)}


ESTILO = """
:root { --fondo:#FBF7F2; --tarjeta:#FFFFFF; --borde:#E8DFD4; --texto:#2E2620; --secundario:#6E6257;
        --enlace:#2D6BE5; --cita:#F3EDE4; --ancho:44rem; }
* { box-sizing: border-box; }
html { -webkit-text-size-adjust: 100%; scroll-padding-top: 5.5rem; }
@media (prefers-reduced-motion: no-preference) { html { scroll-behavior: smooth; } }
body { margin: 0; background: var(--fondo); color: var(--texto);
       font: 1.0625rem/1.65 system-ui, -apple-system, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif; }
a { color: var(--enlace); text-underline-offset: .18em; overflow-wrap: anywhere; }
a:hover { text-decoration-thickness: 2px; }
:focus-visible { outline: 3px solid var(--enlace); outline-offset: 2px; border-radius: 4px; }
.junto { white-space: nowrap; }
.sr { position: absolute; width: 1px; height: 1px; overflow: hidden; clip-path: inset(50%); white-space: nowrap; }
.saltar { position: absolute; left: -999px; top: .5rem; background: var(--tarjeta); padding: .5rem 1rem; z-index: 10; }
.saltar:focus { left: .5rem; }

.barra { position: sticky; top: 0; z-index: 5; background: rgba(251,247,242,.94); backdrop-filter: blur(8px);
         border-bottom: 1px solid var(--borde); }
.barra .contenido { display: flex; align-items: center; justify-content: space-between; gap: 1rem; padding: .6rem 1.25rem; }
.marca { display: flex; align-items: center; gap: .65rem; color: var(--texto); text-decoration: none; font-weight: 800; font-size: 1.15rem; }
.marca img { width: 2.25rem; height: 2.25rem; border-radius: .6rem; }
.volver { font-weight: 600; white-space: nowrap; text-decoration: none; }
.volver:hover { text-decoration: underline; }

.contenido { max-width: 72rem; margin: 0 auto; }
.portada { padding: 2.75rem 1.25rem 1.5rem; }
.portada .texto { max-width: var(--ancho); }
h1 { font-size: clamp(1.9rem, 4.5vw, 2.6rem); line-height: 1.15; margin: 0 0 .75rem; letter-spacing: -.01em; }
.fecha { display: inline-block; margin: 0 0 1.25rem; padding: .25rem .75rem; border-radius: 999px;
         background: var(--tarjeta); border: 1px solid var(--borde); color: var(--secundario); font-size: .95rem; font-weight: 600; }
.aviso { padding: .85rem 1.1rem; background: #FFF4E0; border-left: 4px solid #A36200; border-radius: 0 .6rem .6rem 0; font-weight: 600; }
.resumen { margin: 0; padding: 1rem 1.25rem; background: var(--cita); border-left: 4px solid var(--enlace);
           border-radius: 0 .75rem .75rem 0; font-size: 1.1rem; }

.cuerpo { display: grid; gap: 2rem; padding: 0 1.25rem 3rem; }
@media (min-width: 64rem) { .cuerpo { grid-template-columns: 16rem minmax(0, var(--ancho)); gap: 3rem; } }
.indice { background: var(--tarjeta); border: 1px solid var(--borde); border-radius: 1rem; padding: 1.1rem 1.25rem; align-self: start; }
@media (min-width: 64rem) { .indice { position: sticky; top: 5.5rem; max-height: calc(100vh - 7rem); overflow: auto; } }
.indice h2 { font-size: .85rem; text-transform: uppercase; letter-spacing: .08em; color: var(--secundario); margin: 0 0 .6rem; }
.indice ol { list-style: none; margin: 0; padding: 0; }
.indice li { margin: 0; }
.indice a { display: flex; gap: .55rem; padding: .4rem .5rem; margin: 0 -.5rem; border-radius: .5rem;
            color: var(--texto); text-decoration: none; line-height: 1.35; font-size: .98rem; }
.indice a:hover { background: var(--cita); text-decoration: underline; }  /* azul sobre beige no llega a 4,5:1 */
.indice .n { color: var(--enlace); font-weight: 700; min-width: 1.4rem; }

article { min-width: 0; }
section { padding: 0 0 1.75rem; margin: 0 0 1.75rem; border-bottom: 1px solid var(--borde); }
section:last-of-type { border-bottom: 0; }
section h2 { display: flex; align-items: baseline; gap: .7rem; font-size: 1.45rem; line-height: 1.25; margin: 0 0 1rem; }
section h2 .n { flex: none; display: inline-grid; place-items: center; width: 2.1rem; height: 2.1rem; border-radius: .6rem;
                background: var(--enlace); color: #FFFFFF; font-size: 1.05rem; transform: translateY(-.1rem); }
h3 { font-size: 1.12rem; margin: 1.5rem 0 .5rem; }
p { margin: 0 0 1rem; }
ul { margin: 0 0 1rem; padding-left: 1.25rem; }
li { margin: 0 0 .55rem; }
li::marker { color: var(--enlace); }
strong { font-weight: 700; }
.arriba { display: inline-block; margin-top: .25rem; font-size: .92rem; font-weight: 600; text-decoration: none; }
.arriba:hover { text-decoration: underline; }

.responsable { background: var(--tarjeta); border: 1px solid var(--borde); border-radius: 1rem; padding: 1.25rem 1.5rem; }
.responsable p { margin: 0 0 .35rem; }
.responsable p:last-child { margin: 0; }
footer { border-top: 1px solid var(--borde); color: var(--secundario); font-size: .95rem; }
footer .contenido { padding: 1.25rem; }

.tarjetas { list-style: none; padding: 0; display: grid; gap: 1rem; max-width: var(--ancho); }
.tarjetas a { display: block; background: var(--tarjeta); border: 1px solid var(--borde); border-radius: 1rem; padding: 1.1rem 1.25rem;
              text-decoration: none; color: var(--texto); }
.tarjetas a:hover { border-color: var(--enlace); }
.tarjetas strong { display: block; color: var(--enlace); font-size: 1.1rem; }

@media (max-width: 40rem) {
  body { font-size: 1rem; }
  .portada { padding-top: 1.75rem; }
  section h2 { font-size: 1.25rem; }
  .volver .largo { display: none; }
}
@media print {
  .barra, .indice, .arriba, .saltar { display: none; }
  body { background: #FFFFFF; }
  .cuerpo { display: block; }
}
"""


def pagina(titulo: str, descripcion: str, raiz: str, canonica: str, principal: str, pie: str, volver: bool = True) -> str:
    """El marco común: barra con el nombre de la app y un enlace al inicio, contenido y pie."""
    enlace_volver = f'<a class="volver" href="{raiz}">← <span class="largo">Volver al </span>inicio</a>' if volver else ""
    return f"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(titulo)}</title>
<meta name="description" content="{html.escape(descripcion)}">
<link rel="canonical" href="{canonica}">
<link rel="icon" href="{raiz}icono.png">
<meta name="theme-color" content="#FBF7F2">
<style>{ESTILO}</style>
</head>
<body>
<a class="saltar" href="#principal">Saltar al contenido</a>
<header class="barra"><div class="contenido">
<a class="marca" href="{raiz}"><img src="{raiz}icono.png" alt="" width="36" height="36">¿Qué Cubre?</a>
{enlace_volver}
</div></header>
<main id="principal">
{principal}
</main>
<footer><div class="contenido">{pie}</div></footer>
</body>
</html>
"""


def documento(d: dict, carpeta: str) -> str:
    """Una página legal: portada con fecha y resumen, índice con saltos, secciones numeradas y,
    al final, la fecha y el responsable."""
    archivo, _, descripcion, _ = DOCUMENTOS[carpeta]
    otros = " · ".join(f'<a href="../{c}/">{corto}</a>' for c, (_, _, _, corto) in DOCUMENTOS.items() if c != carpeta)
    indice = "\n".join(
        f'<li><a href="#{s["id"]}"><span class="n">{s["n"]}.</span><span>{html.escape(s["titulo"])}</span></a></li>'
        for s in d["secciones"]
    )
    secciones = "\n".join(
        f'<section id="{s["id"]}" aria-labelledby="t-{s["id"]}">\n'
        f'<h2 id="t-{s["id"]}"><span class="n">{s["n"]}<span class="sr">.</span></span> {html.escape(s["titulo"])}</h2>\n'
        f'{bloques(s["lineas"])}\n'
        f'<a class="arriba" href="#indice">↑ Volver al índice</a>\n</section>'
        for s in d["secciones"]
    )
    fecha = f'<time datetime="{"-".join(reversed(d["fecha"].split("/")))}">{d["fecha"]}</time>'
    resumen = f'<p class="resumen">{en_linea(d["resumen"])}</p>' if d["resumen"] else ""
    principal = f"""<div class="contenido portada"><div class="texto">
<h1>{html.escape(d["titulo"]).replace("¿Qué Cubre?", '<span class="junto">¿Qué Cubre?</span>')}</h1>
<p class="fecha">Última actualización: {fecha}</p>
{resumen}
</div></div>
<div class="contenido cuerpo">
<nav class="indice" id="indice" aria-labelledby="t-indice">
<h2 id="t-indice">Contenido</h2>
<ol>
{indice}
</ol>
</nav>
<article>
{secciones}
<div class="responsable">
<p><strong>Última actualización:</strong> {fecha}</p>
{d["pie"]}
</div>
</article>
</div>"""
    return pagina(d["titulo"], descripcion, "../", BASE + carpeta + "/", principal,
                  f'¿Qué Cubre? · {otros} · Esta página se genera desde <a href="{REPO}{archivo}">docs/{archivo}</a>.')


def inicio() -> str:
    principal = """<div class="contenido portada"><div class="texto">
<h1>¿Qué Cubre?</h1>
<p class="resumen">Una app para entender tu póliza de seguro: preguntas en tus palabras y te responde con la cláusula
exacta de tu documento y su página.</p>
<ul class="tarjetas">
<li><a href="privacidad/"><strong>Política de privacidad</strong>Qué datos guarda la app, con quién los comparte y cómo borrarlos.</a></li>
<li><a href="terminos/"><strong>Términos y condiciones</strong>Qué es la app, qué no garantiza, el pago y tu cuenta.</a></li>
<li><a href="https://github.com/RenatoGates/que-me-cubre"><strong>Código y documentación</strong>El repositorio del proyecto.</a></li>
</ul>
</div></div>"""
    return pagina("¿Qué Cubre?", "¿Qué Cubre?: entiende tu póliza de seguro con la cláusula exacta.", "./", BASE, principal,
                  '¿Qué Cubre? · <a href="privacidad/">Política de privacidad</a> · <a href="terminos/">Términos y condiciones</a>',
                  volver=False)


def redireccion() -> str:
    """La dirección vieja (/privacidad.html) manda a la nueva, conservando el ancla si la hay."""
    return f"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<title>Política de privacidad de ¿Qué Cubre?</title>
<link rel="canonical" href="{URL}">
<meta name="robots" content="noindex">
<meta http-equiv="refresh" content="0; url=privacidad/">
<script>location.replace("privacidad/" + location.hash);</script>
</head>
<body>
<p>La política de privacidad está en <a href="privacidad/">{URL}</a>.</p>
</body>
</html>
"""


def generar() -> dict[str, str]:
    paginas = {}
    for carpeta, (archivo, n, _, _) in DOCUMENTOS.items():
        d = leer((DOCS / archivo).read_text(encoding="utf-8"), archivo, n)
        paginas[f"{carpeta}/index.html"] = documento(d, carpeta)
    return {
        **paginas,
        "privacidad.html": redireccion(),
        "index.html": inicio(),
        ".nojekyll": "",  # que Pages sirva los archivos tal cual, sin convertir los .md
    }


def main() -> int:
    utf8()
    paginas = generar()
    if "--revisar" in sys.argv:
        viejas = [n for n, t in paginas.items() if not (DOCS / n).exists() or (DOCS / n).read_text(encoding="utf-8") != t]
        print("al día" if not viejas else f"desactualizadas: {viejas}")
        return 1 if viejas else 0
    for nombre, texto in paginas.items():
        (DOCS / nombre).parent.mkdir(exist_ok=True)
        (DOCS / nombre).write_text(texto, encoding="utf-8", newline="\n")
    print(f"escrito {', '.join('docs/' + n for n in paginas)}")
    for carpeta in DOCUMENTOS:
        print(f"  {BASE}{carpeta}/")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
