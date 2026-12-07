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
| B01 | Mi maleta llegó a Madrid dos días después que yo y tuve que comprarme ropa y cosas de aseo, ¿me devuelven lo que gasté? | con límites | sí | 5 / 5 | +2 remisiones | — | 6 | — | 8471 | 2808 (0) | 11279 | 0.0023 | 12.2 |
| B02 | Mi mamá falleció en Lima cuando yo estaba de viaje en Cancún y tuve que regresar antes, ¿me devuelven las noches de hotel que ya había pagado y no usé? | con límites | sí | 5 / 5 | +2 remisiones | — | 6 | — | 9020 | 3959 (0) | 12979 | 0.0029 | 16.7 |
| B03 | Me fracturé el tobillo haciendo parapente en Bariloche, ¿me cubren los gastos médicos? | no | sí | 1 / 1 | +2 remisiones | — | 6 | — | 8010 | 1425 (0) | 9435 | 0.0015 | 6.2 |
| B04 | Me dio apendicitis tres días antes de viajar y no pude ir, ¿me devuelven el hotel y el pasaje que ya había pagado? | con límites | sí | 1 / 1 | +2 remisiones | — | 6 | — | 8968 | 3252 (0) | 12220 | 0.0025 | 13.8 |
| B05 | Viajé con mi perro a Santiago y se enfermó allá, ¿me cubren el veterinario? | no encontrado | sí | 0 / 0 | +2 remisiones | — | 7 | — | 8436 | 269 (0) | 8705 | 0.0010 | 2.0 |
| B06 | Mi vuelo de regreso se retrasó 8 horas y no había otro vuelo; pagué hotel y comida en el aeropuerto, ¿me lo reembolsan? | con límites | sí | 3 / 3 | — | tope de cobertura convenido | 5 | — | 7763 | 1070 (0) | 8833 | 0.0013 | 4.8 |
| B07 | Estoy internado en un hospital en Madrid y quiero que le avisen a mi familia en Lima, ¿lo pueden hacer? | con límites | **no** | 4 / 4 | +1 remisiones | — | 7 | — | 7906 | 2308 (0) | 10214 | 0.0019 | 10.6 |
| B08 | Choqué el auto en Miami y me acusan de causar el accidente; necesito un abogado, ¿me lo pagan? | con límites | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7971 | 816 (0) | 8787 | 0.0012 | 3.9 |
| B09 | Viajé a Nueva York para dar a luz allá, ¿me cubren el parto? | no | sí | 2 / 2 | — | — | 5 | — | 7432 | 1373 (0) | 8805 | 0.0014 | 6.5 |
| B10 | La aerolínea perdió mi maleta en el vuelo a Miami y ya me pagó una indemnización, ¿el seguro me da algo más? | con límites | sí | 6 / 6 | — | voucher correspondiente al plan INTERSEGURO adquirido | 6 | — | 7777 | 1559 (0) | 9336 | 0.0016 | 6.3 |
| B11 | Mi gato viajó conmigo y se lastimó en el hotel, ¿me cubren la atención del gato? | no encontrado | sí | 2 / 2 | — | — | 5 | — | 7781 | 382 (0) | 8163 | 0.0010 | 2.3 |
| B12 | Mi vuelo de línea se demoró 7 horas y no tenía otra forma de viajar; gasté en comida y hotel, ¿me reembolsan? | con límites | sí | 3 / 3 | — | Solicitud-Certificado | 5 | — | 7999 | 1215 (0) | 9214 | 0.0014 | 5.2 |
| B13 | Viajaba con un pasaje sujeto a espacio disponible, porque mi papá trabaja en la aerolínea, y el vuelo se demoró 8 horas, ¿me reembolsan la comida y el hotel? | no | sí | 3 / 3 | — | Solicitud-Certificado de la póliza | 5 | — | 8069 | 924 (0) | 8993 | 0.0013 | 4.0 |
| B14 | En Cancún me dio un dolor de muela muy fuerte y tuve que ir al dentista de urgencia, ¿me cubre? | con límites | sí | 8 / 8 | — | Solicitud-Certificado | 5 | — | 8101 | 1814 (0) | 9915 | 0.0017 | 6.4 |
| B15 | Me lesioné haciendo buceo en Cozumel, ¿me cubren la atención médica? | con límites | **no** | 5 / 5 | — | — | 5 | — | 8152 | 1404 (0) | 9556 | 0.0015 | 5.9 |
| B16 | Alquilé un auto en Orlando y le rayé la puerta al estacionar, ¿me cubren el daño del auto? | no encontrado | sí | 0 / 0 | +1 remisiones | — | 5 | — | 8076 | 292 (0) | 8368 | 0.0010 | 2.3 |
| B17 | La aerolínea perdió la maleta que despaché en mi vuelo a Madrid, ¿el seguro me paga? | con límites | sí | 8 / 8 | +2 remisiones | — | 6 | — | 7958 | 1606 (0) | 9564 | 0.0016 | 6.4 |
| B18 | Me caí haciendo parapente en Medellín, ¿me cubren los gastos médicos? | no | sí | 3 / 3 | +2 remisiones | — | 6 | — | 8126 | 1003 (0) | 9129 | 0.0013 | 4.2 |
| B19 | Tomé unos tragos de más en una fiesta en Cancún y me caí por las escaleras, ¿me cubren la atención? | no | sí | 3 / 3 | +2 remisiones | — | 7 | — | 8001 | 651 (0) | 8652 | 0.0011 | 3.4 |
| B20 | Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención? | con límites | sí | 4 / 4 | +2 remisiones | — | 7 | — | 7756 | 1132 (0) | 8888 | 0.0013 | 5.0 |
| B21 | Se me subió la presión en Roma y fui a que me la controlen, ¿me cubren esa consulta? | no | sí | 2 / 2 | +1 remisiones | ADD ON de preexistencia | 6 | — | 7959 | 1981 (0) | 9940 | 0.0018 | 9.1 |
| B22 | En el aeropuerto me cobraron 80 dólares por exceso de equipaje, ¿el seguro me los devuelve? | no encontrado | sí | 3 / 3 | +2 remisiones | — | 6 | — | 7863 | 556 (0) | 8419 | 0.0011 | 2.9 |
| B23 | Alquilé un auto en Chile, se malogró en la carretera y pagué la grúa, ¿me lo reembolsan? | con límites | sí | 1 / 1 | — | Plan de Beneficio | 5 | — | 6782 | 728 (0) | 7510 | 0.0010 | 3.5 |
| B24 | Me internaron en Lisboa y no puedo llamar a mi familia, ¿pueden avisarles ustedes? | con límites | **no** | 2 / 3 | — | — | 5 | — | 6351 | 3189 (0) | 9540 | 0.0022 | 14.1 |
| B25 | Quiero aprovechar el viaje para hacerme una cirugía estética en Colombia, ¿me la cubre el seguro? | no | sí | 1 / 1 | — | — | 6 | — | 8032 | 342 (0) | 8374 | 0.0010 | 2.4 |
| B26 | Mi maleta no apareció en cuatro días después de reclamar a la aerolínea y tuve que comprarme ropa, ¿me lo pagan? | con límites | sí | 4 / 4 | — | Plan de Beneficio | 5 | — | 7327 | 1495 (0) | 8822 | 0.0015 | 6.1 |
| B27 | Perdí mi pasaporte en Roma, ¿el seguro me paga el trámite del pasaporte nuevo? | no | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6681 | 499 (0) | 7180 | 0.0009 | 2.7 |
| B28 | Me robaron el celular en la calle en Buenos Aires, ¿me cubre? | no encontrado | sí | 1 / 1 | +2 remisiones | — | 5 | — | 6827 | 447 (0) | 7274 | 0.0009 | 2.7 |

- **Veredictos aceptables al primer intento: 25 de 28.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 25 de 28.
- Sin texto generado al primer intento: 0 de 28.
- Citas propuestas por el modelo: 85; aceptadas tras verificar contra el pasaje y el PDF: 84.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9218, mínimo 7180, máximo 12979.
- Tokens por consulta completa (pregunta nueva): promedio 9218, máximo 12979.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0015, máximo USD 0.0029.
- Tiempo por respuesta (sin la normalización): promedio 6.1 s, máximo 16.7 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 5 de 28.
