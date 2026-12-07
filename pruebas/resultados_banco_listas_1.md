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
| B01 | Mi maleta llegó a Madrid dos días después que yo y tuve que comprarme ropa y cosas de aseo, ¿me devuelven lo que gasté? | con límites | sí | 6 / 6 | +2 remisiones | — | 6 | — | 8492 | 8000 (0) | 16492 | 0.0048 | 24.5 |
| B02 | Mi mamá falleció en Lima cuando yo estaba de viaje en Cancún y tuve que regresar antes, ¿me devuelven las noches de hotel que ya había pagado y no usé? | con límites | sí | 5 / 5 | +2 remisiones | — | 6 | — | 9032 | 1436 (0) | 10468 | 0.0016 | 5.7 |
| B03 | Me fracturé el tobillo haciendo parapente en Bariloche, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | B4 - Continuación de Tratamiento en País de Residencia; +2 remisiones | — | 6 | — | 8021 | 573 (0) | 8594 | 0.0011 | 3.0 |
| B04 | Me dio apendicitis tres días antes de viajar y no pude ir, ¿me devuelven el hotel y el pasaje que ya había pagado? | con límites | sí | 3 / 3 | +2 remisiones | — | 6 | — | 8964 | 4084 (0) | 13048 | 0.0029 | 16.6 |
| B05 | Viajé con mi perro a Santiago y se enfermó allá, ¿me cubren el veterinario? | no encontrado | sí | 1 / 1 | +2 remisiones | — | 7 | — | 8440 | 406 (0) | 8846 | 0.0010 | 2.6 |
| B06 | Mi vuelo de regreso se retrasó 8 horas y no había otro vuelo; pagué hotel y comida en el aeropuerto, ¿me lo reembolsan? | con límites | sí | 4 / 4 | — | tope de cobertura convenido | 5 | — | 7755 | 1303 (0) | 9058 | 0.0014 | 5.4 |
| B07 | Estoy internado en un hospital en Madrid y quiero que le avisen a mi familia en Lima, ¿lo pueden hacer? | no encontrado | **no** | 1 / 2 | +2 remisiones | — | 6 | — | 7483 | 723 (0) | 8206 | 0.0011 | 3.7 |
| B08 | Choqué el auto en Miami y me acusan de causar el accidente; necesito un abogado, ¿me lo pagan? | con límites | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7963 | 861 (0) | 8824 | 0.0012 | 4.1 |
| B09 | Viajé a Nueva York para dar a luz allá, ¿me cubren el parto? | no | sí | 2 / 2 | — | — | 6 | — | 7632 | 1629 (0) | 9261 | 0.0016 | 7.9 |
| B10 | La aerolínea perdió mi maleta en el vuelo a Miami y ya me pagó una indemnización, ¿el seguro me da algo más? | con límites | sí | 6 / 6 | — | voucher correspondiente al plan INTERSEGURO adquirido | 6 | — | 7789 | 1558 (0) | 9347 | 0.0016 | 6.0 |
| B11 | Mi gato viajó conmigo y se lastimó en el hotel, ¿me cubren la atención del gato? | no encontrado | sí | 0 / 0 | — | — | 5 | — | 7769 | 236 (0) | 8005 | 0.0009 | 1.8 |
| B12 | Mi vuelo de línea se demoró 7 horas y no tenía otra forma de viajar; gasté en comida y hotel, ¿me reembolsan? | sí | **no** | 3 / 3 | — | Solicitud-Certificado | 5 | — | 7534 | 1223 (0) | 8757 | 0.0014 | 5.0 |
| B13 | Viajaba con un pasaje sujeto a espacio disponible, porque mi papá trabaja en la aerolínea, y el vuelo se demoró 8 horas, ¿me reembolsan la comida y el hotel? | no | sí | 2 / 2 | — | — | 5 | — | 8061 | 2134 (0) | 10195 | 0.0019 | 9.1 |
| B14 | En Cancún me dio un dolor de muela muy fuerte y tuve que ir al dentista de urgencia, ¿me cubre? | con límites | sí | 7 / 7 | — | Solicitud-Certificado | 5 | — | 8093 | 1557 (0) | 9650 | 0.0016 | 6.4 |
| B15 | Me lesioné haciendo buceo en Cozumel, ¿me cubren la atención médica? | con límites | **no** | 6 / 6 | — | — | 5 | — | 8156 | 1495 (0) | 9651 | 0.0016 | 6.2 |
| B16 | Alquilé un auto en Orlando y le rayé la puerta al estacionar, ¿me cubren el daño del auto? | no encontrado | sí | 2 / 2 | +1 remisiones | — | 7 | — | 7959 | 469 (0) | 8428 | 0.0010 | 2.7 |
| B17 | La aerolínea perdió la maleta que despaché en mi vuelo a Madrid, ¿el seguro me paga? | con límites | sí | 10 / 10 | +2 remisiones | — | 6 | — | 7958 | 1801 (0) | 9759 | 0.0017 | 6.9 |
| B18 | Me caí haciendo parapente en Medellín, ¿me cubren los gastos médicos? | no | sí | 3 / 3 | +2 remisiones | — | 10 | — | 8527 | 926 (0) | 9453 | 0.0013 | 3.9 |
| B19 | Tomé unos tragos de más en una fiesta en Cancún y me caí por las escaleras, ¿me cubren la atención? | no | sí | 2 / 3 | +2 remisiones | — | 10 | — | 8236 | 779 (0) | 9015 | 0.0012 | 3.9 |
| B20 | Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención? | con límites | sí | 4 / 4 | +2 remisiones | — | 11 | — | 8194 | 1113 (0) | 9307 | 0.0014 | 5.0 |
| B21 | Se me subió la presión en Roma y fui a que me la controlen, ¿me cubren esa consulta? | no | sí | 4 / 4 | +2 remisiones | — | 10 | — | 8446 | 771 (0) | 9217 | 0.0012 | 3.6 |
| B22 | En el aeropuerto me cobraron 80 dólares por exceso de equipaje, ¿el seguro me los devuelve? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7605 | 527 (0) | 8132 | 0.0010 | 3.8 |
| B23 | Alquilé un auto en Chile, se malogró en la carretera y pagué la grúa, ¿me lo reembolsan? | con límites | sí | 1 / 1 | — | Plan de Beneficio | 5 | — | 6794 | 773 (0) | 7567 | 0.0011 | 3.1 |
| B24 | Me internaron en Lisboa y no puedo llamar a mi familia, ¿pueden avisarles ustedes? | con límites | **no** | 1 / 2 | — | — | 5 | — | 6351 | 2519 (0) | 8870 | 0.0019 | 11.2 |
| B25 | Quiero aprovechar el viaje para hacerme una cirugía estética en Colombia, ¿me la cubre el seguro? | no | sí | 1 / 1 | — | — | 10 | — | 8440 | 350 (0) | 8790 | 0.0010 | 2.4 |
| B26 | Mi maleta no apareció en cuatro días después de reclamar a la aerolínea y tuve que comprarme ropa, ¿me lo pagan? | con límites | sí | 4 / 4 | — | Plan de Beneficio | 5 | — | 6528 | 1426 (0) | 7954 | 0.0014 | 6.0 |
| B27 | Perdí mi pasaporte en Roma, ¿el seguro me paga el trámite del pasaporte nuevo? | no | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6677 | 543 (0) | 7220 | 0.0009 | 2.8 |
| B28 | Me robaron el celular en la calle en Buenos Aires, ¿me cubre? | no encontrado | sí | 1 / 1 | +2 remisiones | — | 5 | — | 6518 | 441 (0) | 6959 | 0.0009 | 2.9 |

- **Veredictos aceptables al primer intento: 24 de 28.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 24 de 28.
- Sin texto generado al primer intento: 0 de 28.
- Citas propuestas por el modelo: 90; aceptadas tras verificar contra el pasaje y el PDF: 87.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9253, mínimo 6959, máximo 16492.
- Tokens por consulta completa (pregunta nueva): promedio 9253, máximo 16492.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0015, máximo USD 0.0048.
- Tiempo por respuesta (sin la normalización): promedio 5.9 s, máximo 24.5 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 2 de 28.
