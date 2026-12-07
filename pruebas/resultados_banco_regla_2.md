# Resultados de las 10 preguntas

Proveedor: claude · modelo: `claude-haiku-5-5` · esfuerzo de razonamiento de la respuesta: low · precio USD 0.1 por millón de tokens de entrada y 0.5 de salida.
Generado por `pruebas/correr_pruebas.py`. Cada salida completa (variantes de la normalización,
pasajes, respuesta cruda del modelo, citas verificadas y descartes) está en `pruebas/salidas/`.

Tokens: entrada + salida (la salida incluye el razonamiento del modelo, que Claude no informa
por separado: sale 0). *Normalización* es lo que costó generar la entrada
de la caché: una pregunta nueva en vivo lo gasta además de la respuesta.

*Mencionadas pero ausentes* es el bloque que calcula el código (ai/referencias.py), sin el modelo;
*No incluido* es lo que el modelo señaló y sobrevivió a la validación.

| # | Pregunta | Veredicto | ¿Aceptable? | Citas válidas / propuestas | Mencionadas pero ausentes (código) | No incluido (modelo) | Pasajes | Normalización | Respuesta: entrada | salida (razonamiento) | Consulta completa | USD consulta completa | Segundos |
|---|---|---|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|
| B01 | Mi maleta llegó a Madrid dos días después que yo y tuve que comprarme ropa y cosas de aseo, ¿me devuelven lo que gasté? | con límites | sí | 5 / 5 | +2 remisiones | — | 6 | — | 8530 | 8000 (0) | 16530 | 0.0049 | 24.0 |
| B02 | Mi mamá falleció en Lima cuando yo estaba de viaje en Cancún y tuve que regresar antes, ¿me devuelven las noches de hotel que ya había pagado y no usé? | con límites | sí | 5 / 5 | +2 remisiones | — | 6 | — | 9087 | 4014 (0) | 13101 | 0.0029 | 16.2 |
| B03 | Me fracturé el tobillo haciendo parapente en Bariloche, ¿me cubren los gastos médicos? | no | sí | 1 / 1 | +2 remisiones | — | 6 | — | 8077 | 488 (0) | 8565 | 0.0011 | 2.7 |
| B04 | Me dio apendicitis tres días antes de viajar y no pude ir, ¿me devuelven el hotel y el pasaje que ya había pagado? | con límites | sí | 3 / 3 | +2 remisiones | — | 6 | — | 9051 | 1179 (0) | 10230 | 0.0015 | 5.0 |
| B05 | Viajé con mi perro a Santiago y se enfermó allá, ¿me cubren el veterinario? | fuera de alcance | **no** | 0 / 0 | +2 remisiones | — | 7 | — | 8511 | 231 (0) | 8742 | 0.0010 | 1.9 |
| B06 | Mi vuelo de regreso se retrasó 8 horas y no había otro vuelo; pagué hotel y comida en el aeropuerto, ¿me lo reembolsan? | con límites | sí | 3 / 3 | — | tope de cobertura convenido | 5 | — | 7822 | 1102 (0) | 8924 | 0.0013 | 4.8 |
| B07 | Estoy internado en un hospital en Madrid y quiero que le avisen a mi familia en Lima, ¿lo pueden hacer? | con límites | **no** | 2 / 2 | +1 remisiones | — | 7 | — | 7965 | 812 (0) | 8777 | 0.0012 | 3.9 |
| B08 | Choqué el auto en Miami y me acusan de causar el accidente; necesito un abogado, ¿me lo pagan? | con límites | sí | 3 / 3 | +2 remisiones | voucher | 6 | — | 8022 | 2608 (0) | 10630 | 0.0021 | 11.0 |
| B09 | Viajé a Nueva York para dar a luz allá, ¿me cubren el parto? | no | sí | 1 / 1 | — | — | 5 | — | 7503 | 1273 (0) | 8776 | 0.0014 | 6.5 |
| B10 | La aerolínea perdió mi maleta en el vuelo a Miami y ya me pagó una indemnización, ¿el seguro me da algo más? | con límites | sí | 11 / 11 | — | voucher correspondiente al plan INTERSEGURO adquirido | 6 | — | 7848 | 2045 (0) | 9893 | 0.0018 | 8.0 |
| B11 | Mi gato viajó conmigo y se lastimó en el hotel, ¿me cubren la atención del gato? | no encontrado | sí | 0 / 0 | — | — | 5 | — | 7844 | 258 (0) | 8102 | 0.0009 | 1.9 |
| B12 | Mi vuelo de línea se demoró 7 horas y no tenía otra forma de viajar; gasté en comida y hotel, ¿me reembolsan? | sí | **no** | 3 / 3 | — | Solicitud-Certificado | 5 | — | 8062 | 1298 (0) | 9360 | 0.0015 | 5.6 |
| B13 | Viajaba con un pasaje sujeto a espacio disponible, porque mi papá trabaja en la aerolínea, y el vuelo se demoró 8 horas, ¿me reembolsan la comida y el hotel? | no | sí | 2 / 2 | — | — | 5 | — | 8132 | 753 (0) | 8885 | 0.0012 | 3.4 |
| B14 | En Cancún me dio un dolor de muela muy fuerte y tuve que ir al dentista de urgencia, ¿me cubre? | con límites | sí | 8 / 8 | — | Solicitud-Certificado | 5 | — | 8152 | 1765 (0) | 9917 | 0.0017 | 6.8 |
| B15 | Me lesioné haciendo buceo en Cozumel, ¿me cubren la atención médica? | con límites | **no** | 6 / 6 | — | — | 5 | — | 8219 | 1438 (0) | 9657 | 0.0015 | 5.8 |
| B16 | Alquilé un auto en Orlando y le rayé la puerta al estacionar, ¿me cubren el daño del auto? | no encontrado | sí | 0 / 0 | +1 remisiones | — | 5 | — | 8139 | 279 (0) | 8418 | 0.0010 | 2.3 |
| B17 | La aerolínea perdió la maleta que despaché en mi vuelo a Madrid, ¿el seguro me paga? | con límites | sí | 7 / 7 | +2 remisiones | — | 6 | — | 8017 | 4604 (0) | 12621 | 0.0031 | 19.1 |
| B18 | Me caí haciendo parapente en Medellín, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | +2 remisiones | — | 6 | — | 8193 | 753 (0) | 8946 | 0.0012 | 3.6 |
| B19 | Tomé unos tragos de más en una fiesta en Cancún y me caí por las escaleras, ¿me cubren la atención? | no | sí | 1 / 2 | +2 remisiones | — | 7 | — | 8052 | 8000 (0) | 16052 | 0.0048 | 25.3 |
| B20 | Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención? | con límites | sí | 4 / 4 | +2 remisiones | Dolencias preexistentes y dolencias crónicas | 7 | — | 7815 | 1274 (0) | 9089 | 0.0014 | 5.6 |
| B21 | Se me subió la presión en Roma y fui a que me la controlen, ¿me cubren esa consulta? | no | sí | 2 / 2 | +1 remisiones | ADD ON de preexistencia | 6 | — | 8030 | 2560 (0) | 10590 | 0.0021 | 11.0 |
| B22 | En el aeropuerto me cobraron 80 dólares por exceso de equipaje, ¿el seguro me los devuelve? | no encontrado | sí | 3 / 3 | +2 remisiones | — | 6 | — | 7942 | 546 (0) | 8488 | 0.0011 | 3.0 |
| B23 | Alquilé un auto en Chile, se malogró en la carretera y pagué la grúa, ¿me lo reembolsan? | con límites | sí | 1 / 1 | — | Plan de Beneficio | 5 | — | 6857 | 763 (0) | 7620 | 0.0011 | 3.7 |
| B24 | Me internaron en Lisboa y no puedo llamar a mi familia, ¿pueden avisarles ustedes? | con límites | **no** | 1 / 1 | — | — | 5 | — | 6418 | 527 (0) | 6945 | 0.0009 | 3.0 |
| B25 | Quiero aprovechar el viaje para hacerme una cirugía estética en Colombia, ¿me la cubre el seguro? | no | sí | 1 / 1 | — | — | 6 | — | 8107 | 334 (0) | 8441 | 0.0010 | 3.3 |
| B26 | Mi maleta no apareció en cuatro días después de reclamar a la aerolínea y tuve que comprarme ropa, ¿me lo pagan? | con límites | sí | 3 / 3 | — | Plan de Beneficio | 5 | — | 7386 | 1347 (0) | 8733 | 0.0014 | 5.5 |
| B27 | Perdí mi pasaporte en Roma, ¿el seguro me paga el trámite del pasaporte nuevo? | no | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6752 | 509 (0) | 7261 | 0.0009 | 2.7 |
| B28 | Me robaron el celular en la calle en Buenos Aires, ¿me cubre? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6898 | 496 (0) | 7394 | 0.0009 | 2.8 |

- **Veredictos aceptables al primer intento: 23 de 28.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 23 de 28.
- Sin texto generado al primer intento: 0 de 28.
- Citas propuestas por el modelo: 83; aceptadas tras verificar contra el pasaje y el PDF: 82.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9667, mínimo 6945, máximo 16530.
- Tokens por consulta completa (pregunta nueva): promedio 9667, máximo 16530.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0017, máximo USD 0.0049.
- Tiempo por respuesta (sin la normalización): promedio 7.1 s, máximo 25.3 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 4 de 28.
