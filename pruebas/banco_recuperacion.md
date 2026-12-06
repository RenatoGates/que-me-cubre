# Recuperación sobre el banco congelado: antes y después

Generado por `pruebas/medir_banco_recuperacion.py`. Página correcta escrita de antemano en `pruebas/banco_congelado.json`; en los controles, la del artículo esperado. Se miran los pasajes que recibe el modelo (k = 5 más continuaciones). Las preguntas cuya respuesta correcta es «no está en tu póliza» no tienen página y no entran aquí.

| | Página correcta en el top 5 | Veces que aparece la página correcta | Artículo esperado enviado |
|---|---:|---:|---:|
| Banco congelado · Antes: embeddings con la pregunta | 22 de 23 | 55 | 21 de 23 |
| Banco congelado · Después: híbrido BM25 con sinónimos + embeddings | 22 de 23 | 50 | 21 de 23 |
| Controles C01-C02 · Antes: embeddings con la pregunta | 2 de 2 | 2 | 2 de 2 |
| Controles C01-C02 · Después: híbrido BM25 con sinónimos + embeddings | 2 de 2 | 2 | 2 de 2 |

## Por pregunta

| Pregunta | Página | Antes: top 5 · veces · puesto | Después: top 5 · veces · puesto |
|---|---|---|---|
| B01 | 49 | ✓ · 3 de 6 · 1 | ✓ · 2 de 5 · 1 |
| B02 | 31 | ✓ · 4 de 6 · 1 | ✓ · 3 de 5 · 1 |
| B03 | 17 | ✓ · 3 de 6 · 1 | ✓ · 2 de 6 · 1 |
| B04 | 41 | ✓ · 1 de 6 · 4 | ✓ · 1 de 6 · 2 |
| B06 | 25, 26 | ✓ · 3 de 5 · 1 | ✓ · 3 de 5 · 1 |
| B07 | 21, 22 | ✓ · 1 de 7 · 3 | ✓ · 1 de 5 · 2 |
| B08 | 22 | ✓ · 1 de 6 · 1 | ✓ · 1 de 6 · 1 |
| B09 | 27, 28, 32 | ✓ · 2 de 5 · 1 | ✓ · 3 de 6 · 1 |
| B10 | 22 | ✓ · 1 de 6 · 4 | ✓ · 1 de 6 · 2 |
| B12 | 29 | ✓ · 2 de 5 · 1 | ✓ · 3 de 5 · 1 |
| B13 | 29, 30 | ✓ · 3 de 5 · 1 | ✓ · 3 de 5 · 1 |
| B14 | 25 | ✓ · 1 de 5 · 1 | ✓ · 1 de 5 · 1 |
| B15 | 8 | ✗ · 0 de 5 · — | ✗ · 0 de 5 · — |
| B17 | 12, 16, 17 | ✓ · 5 de 6 · 1 | ✓ · 4 de 5 · 1 |
| B18 | 14 | ✓ · 2 de 6 · 1 | ✓ · 1 de 5 · 1 |
| B19 | 13 | ✓ · 3 de 7 · 1 | ✓ · 3 de 7 · 1 |
| B20 | 13 | ✓ · 3 de 7 · 1 | ✓ · 3 de 6 · 1 |
| B21 | 14, 15 | ✓ · 1 de 6 · 1 | ✓ · 1 de 6 · 1 |
| B23 | 7 | ✓ · 2 de 5 · 1 | ✓ · 3 de 5 · 1 |
| B24 | 8 | ✓ · 1 de 5 · 1 | ✓ · 2 de 5 · 1 |
| B25 | 4, 5 | ✓ · 6 de 6 · 1 | ✓ · 4 de 6 · 1 |
| B26 | 7, 8 | ✓ · 4 de 5 · 1 | ✓ · 4 de 5 · 1 |
| B27 | 9 | ✓ · 3 de 5 · 1 | ✓ · 1 de 5 · 1 |
| C01 | 21, 22 | ✓ · 1 de 6 · 2 | ✓ · 1 de 6 · 2 |
| C02 | 8 | ✓ · 1 de 5 · 1 | ✓ · 1 de 5 · 1 |
