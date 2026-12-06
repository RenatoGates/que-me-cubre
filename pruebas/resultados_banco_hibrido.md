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
| B01 | Mi maleta llegó a Madrid dos días después que yo y tuve que comprarme ropa y cosas de aseo, ¿me devuelven lo que gasté? | con límites | sí | 5 / 5 | +2 remisiones | — | 5 | — | 7815 | 1399 (0) | 9214 | 0.0015 | 5.9 |
| B02 | Mi mamá falleció en Lima cuando yo estaba de viaje en Cancún y tuve que regresar antes, ¿me devuelven las noches de hotel que ya había pagado y no usé? | con límites | sí | 4 / 4 | +2 remisiones | — | 5 | — | 8452 | 3722 (0) | 12174 | 0.0027 | 15.5 |
| B03 | Me fracturé el tobillo haciendo parapente en Bariloche, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | +2 remisiones | — | 6 | — | 8308 | 605 (0) | 8913 | 0.0011 | 3.1 |
| B04 | Me dio apendicitis tres días antes de viajar y no pude ir, ¿me devuelven el hotel y el pasaje que ya había pagado? | con límites | sí | 2 / 3 | +2 remisiones | — | 6 | — | 8802 | 3012 (0) | 11814 | 0.0024 | 12.9 |
| B05 | Viajé con mi perro a Santiago y se enfermó allá, ¿me cubren el veterinario? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7432 | 392 (0) | 7824 | 0.0009 | 2.4 |
| B06 | Mi vuelo de regreso se retrasó 8 horas y no había otro vuelo; pagué hotel y comida en el aeropuerto, ¿me lo reembolsan? | con límites | sí | 3 / 3 | — | tope de cobertura convenido | 5 | — | 7751 | 1023 (0) | 8774 | 0.0013 | 4.5 |
| B07 | Estoy internado en un hospital en Madrid y quiero que le avisen a mi familia en Lima, ¿lo pueden hacer? | con límites | **no** | 3 / 3 | +2 remisiones | — | 5 | — | 7530 | 2616 (0) | 10146 | 0.0021 | 11.5 |
| B08 | Choqué el auto en Miami y me acusan de causar el accidente; necesito un abogado, ¿me lo pagan? | con límites | sí | 3 / 3 | +2 remisiones | voucher contratado | 6 | — | 7965 | 3040 (0) | 11005 | 0.0023 | 13.1 |
| B09 | Viajé a Nueva York para dar a luz allá, ¿me cubren el parto? | no | sí | 3 / 3 | — | — | 6 | — | 7724 | 557 (0) | 8281 | 0.0011 | 2.9 |
| B10 | La aerolínea perdió mi maleta en el vuelo a Miami y ya me pagó una indemnización, ¿el seguro me da algo más? | con límites | sí | 6 / 6 | — | voucher correspondiente al plan INTERSEGURO adquirido | 6 | — | 7777 | 1631 (0) | 9408 | 0.0016 | 6.5 |
| B11 | Mi gato viajó conmigo y se lastimó en el hotel, ¿me cubren la atención del gato? | no encontrado | sí | 4 / 4 | — | — | 6 | — | 7968 | 687 (0) | 8655 | 0.0011 | 3.2 |
| B12 | Mi vuelo de línea se demoró 7 horas y no tenía otra forma de viajar; gasté en comida y hotel, ¿me reembolsan? | con límites | sí | 5 / 5 | — | Solicitud-Certificado | 5 | — | 8030 | 1649 (0) | 9679 | 0.0016 | 6.5 |
| B13 | Viajaba con un pasaje sujeto a espacio disponible, porque mi papá trabaja en la aerolínea, y el vuelo se demoró 8 horas, ¿me reembolsan la comida y el hotel? | no | sí | 3 / 3 | — | — | 5 | — | 8063 | 1033 (0) | 9096 | 0.0013 | 4.5 |
| B14 | En Cancún me dio un dolor de muela muy fuerte y tuve que ir al dentista de urgencia, ¿me cubre? | con límites | sí | 6 / 6 | — | Solicitud-Certificado | 5 | — | 7655 | 1386 (0) | 9041 | 0.0015 | 5.8 |
| B15 | Me lesioné haciendo buceo en Cozumel, ¿me cubren la atención médica? | con límites | **no** | 5 / 6 | — | — | 5 | — | 7609 | 1621 (0) | 9230 | 0.0016 | 7.1 |
| B16 | Alquilé un auto en Orlando y le rayé la puerta al estacionar, ¿me cubren el daño del auto? | no encontrado | sí | 0 / 0 | +1 remisiones | — | 5 | — | 7662 | 284 (0) | 7946 | 0.0009 | 2.1 |
| B17 | La aerolínea perdió la maleta que despaché en mi vuelo a Madrid, ¿el seguro me paga? | con límites | sí | 7 / 7 | +2 remisiones | — | 5 | — | 7581 | 3252 (0) | 10833 | 0.0024 | 12.6 |
| B18 | Me caí haciendo parapente en Medellín, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | +2 remisiones | — | 5 | — | 7895 | 978 (0) | 8873 | 0.0013 | 4.2 |
| B19 | Tomé unos tragos de más en una fiesta en Cancún y me caí por las escaleras, ¿me cubren la atención? | no | sí | 2 / 2 | +2 remisiones | — | 7 | — | 7957 | 1640 (0) | 9597 | 0.0016 | 7.5 |
| B20 | Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención? | no encontrado | **no** | 5 / 5 | +2 remisiones | Dolencias preexistentes y dolencias crónicas | 6 | — | 7688 | 1240 (0) | 8928 | 0.0014 | 5.4 |
| B21 | Se me subió la presión en Roma y fui a que me la controlen, ¿me cubren esa consulta? | no | sí | 3 / 3 | +2 remisiones | — | 6 | — | 7689 | 816 (0) | 8505 | 0.0012 | 5.5 |
| B22 | En el aeropuerto me cobraron 80 dólares por exceso de equipaje, ¿el seguro me los devuelve? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7515 | 406 (0) | 7921 | 0.0010 | 2.6 |
| B23 | Alquilé un auto en Chile, se malogró en la carretera y pagué la grúa, ¿me lo reembolsan? | con límites | sí | 1 / 1 | — | Plan de Beneficio | 5 | — | 6749 | 736 (0) | 7485 | 0.0010 | 3.7 |
| B24 | Me internaron en Lisboa y no puedo llamar a mi familia, ¿pueden avisarles ustedes? | sí | sí | 2 / 2 | — | — | 5 | — | 6557 | 673 (0) | 7230 | 0.0010 | 3.2 |
| B25 | Quiero aprovechar el viaje para hacerme una cirugía estética en Colombia, ¿me la cubre el seguro? | no | sí | 1 / 1 | — | — | 6 | — | 7953 | 366 (0) | 8319 | 0.0010 | 2.4 |
| B26 | Mi maleta no apareció en cuatro días después de reclamar a la aerolínea y tuve que comprarme ropa, ¿me lo pagan? | con límites | sí | 2 / 2 | — | Plan de Beneficio | 5 | — | 7319 | 3472 (0) | 10791 | 0.0025 | 13.7 |
| B27 | Perdí mi pasaporte en Roma, ¿el seguro me paga el trámite del pasaporte nuevo? | no | sí | 2 / 2 | — | — | 5 | — | 7194 | 555 (0) | 7749 | 0.0010 | 2.8 |
| B28 | Me robaron el celular en la calle en Buenos Aires, ¿me cubre? | no encontrado | sí | 2 / 2 | +1 remisiones | — | 5 | — | 7314 | 506 (0) | 7820 | 0.0010 | 2.7 |

- **Veredictos aceptables al primer intento: 25 de 28.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 25 de 28.
- Sin texto generado al primer intento: 0 de 28.
- Citas propuestas por el modelo: 89; aceptadas tras verificar contra el pasaje y el PDF: 87.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9116, mínimo 7230, máximo 12174.
- Tokens por consulta completa (pregunta nueva): promedio 9116, máximo 12174.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0015, máximo USD 0.0027.
- Tiempo por respuesta (sin la normalización): promedio 6.2 s, máximo 15.5 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 6 de 28.
