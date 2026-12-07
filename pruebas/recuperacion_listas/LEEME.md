# Experimento: listas largas de exclusiones en trozos chicos (no adoptado)

Cambio: `ai/troceado.py` parte las listas largas (8 o más ítems cortos) en pedazos de hasta 350
caracteres, cortando entre ítems. Índices de los 5 condicionados públicos rehechos con ese troceado.

Listas largas en los 6 condicionados (5 públicos + la dental privada): 14, de ellas 4 de exclusiones
(Chubb 1/1, Pacífico 2/0, Rimac 4/2, Mapfre 3/1, Interseguro 0/0, dental 4/0).

Recuperación (embeddings con la pregunta, k = 5 más continuaciones; `medir_recuperacion_emb.py`):

| | Antes | Después |
|---|---:|---:|
| Página correcta en el top 5 (25 preguntas con página) | 24 | 24 |
| Artículo esperado enviado | 23 | 23 |
| Caracteres enviados, promedio | 5527 | 5367 |
| B15: puesto del trozo del buceo | 36 de 67 (1297 car.) | 33 de 80 (306 car.) |

Veredicto, banco congelado, 3 corridas: 24, 24, 24 (promedio 24,0). Línea de base: 23, 25, 24
(promedio 24,0, rango 23–25). No mejora más allá del rango; B15 sigue fallando en las 3.
La pregunta («atención médica en Cozumel») se parece más a los artículos de gastos médicos que a
cualquier lista de exclusiones, por chica que sea el trozo.
