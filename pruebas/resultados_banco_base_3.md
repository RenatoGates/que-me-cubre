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
| B01 | Mi maleta llegó a Madrid dos días después que yo y tuve que comprarme ropa y cosas de aseo, ¿me devuelven lo que gasté? | con límites | sí | 6 / 6 | +2 remisiones | — | 6 | — | 8471 | 1459 (0) | 9930 | 0.0016 | 6.1 |
| B02 | Mi mamá falleció en Lima cuando yo estaba de viaje en Cancún y tuve que regresar antes, ¿me devuelven las noches de hotel que ya había pagado y no usé? | con límites | sí | 6 / 6 | +2 remisiones | — | 6 | — | 9020 | 4687 (0) | 13707 | 0.0032 | 19.6 |
| B03 | Me fracturé el tobillo haciendo parapente en Bariloche, ¿me cubren los gastos médicos? | no | sí | 1 / 1 | +2 remisiones | — | 6 | — | 8006 | 486 (0) | 8492 | 0.0010 | 2.8 |
| B04 | Me dio apendicitis tres días antes de viajar y no pude ir, ¿me devuelven el hotel y el pasaje que ya había pagado? | con límites | sí | 1 / 1 | +2 remisiones | — | 6 | — | 8968 | 2993 (0) | 11961 | 0.0024 | 12.9 |
| B05 | Viajé con mi perro a Santiago y se enfermó allá, ¿me cubren el veterinario? | no encontrado | sí | 0 / 0 | +2 remisiones | — | 7 | — | 8440 | 266 (0) | 8706 | 0.0010 | 2.1 |
| B06 | Mi vuelo de regreso se retrasó 8 horas y no había otro vuelo; pagué hotel y comida en el aeropuerto, ¿me lo reembolsan? | con límites | sí | 3 / 3 | — | tope de cobertura convenido | 5 | — | 7755 | 1047 (0) | 8802 | 0.0013 | 4.5 |
| B07 | Estoy internado en un hospital en Madrid y quiero que le avisen a mi familia en Lima, ¿lo pueden hacer? | con límites | **no** | 2 / 2 | +1 remisiones | — | 7 | — | 7898 | 2078 (0) | 9976 | 0.0018 | 9.3 |
| B08 | Choqué el auto en Miami y me acusan de causar el accidente; necesito un abogado, ¿me lo pagan? | con límites | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7967 | 872 (0) | 8839 | 0.0012 | 4.1 |
| B09 | Viajé a Nueva York para dar a luz allá, ¿me cubren el parto? | no | sí | 2 / 2 | — | — | 5 | — | 7428 | 452 (0) | 7880 | 0.0010 | 4.9 |
| B10 | La aerolínea perdió mi maleta en el vuelo a Miami y ya me pagó una indemnización, ¿el seguro me da algo más? | con límites | sí | 6 / 6 | — | voucher correspondiente al plan INTERSEGURO adquirido | 6 | — | 7781 | 1502 (0) | 9283 | 0.0015 | 5.9 |
| B11 | Mi gato viajó conmigo y se lastimó en el hotel, ¿me cubren la atención del gato? | no encontrado | sí | 2 / 2 | — | — | 5 | — | 7773 | 411 (0) | 8184 | 0.0010 | 2.5 |
| B12 | Mi vuelo de línea se demoró 7 horas y no tenía otra forma de viajar; gasté en comida y hotel, ¿me reembolsan? | sí | **no** | 3 / 3 | — | Solicitud-Certificado | 5 | — | 8015 | 1276 (0) | 9291 | 0.0014 | 5.6 |
| B13 | Viajaba con un pasaje sujeto a espacio disponible, porque mi papá trabaja en la aerolínea, y el vuelo se demoró 8 horas, ¿me reembolsan la comida y el hotel? | no | sí | 3 / 3 | — | Solicitud-Certificado de la póliza | 5 | — | 8069 | 954 (0) | 9023 | 0.0013 | 4.1 |
| B14 | En Cancún me dio un dolor de muela muy fuerte y tuve que ir al dentista de urgencia, ¿me cubre? | con límites | sí | 8 / 8 | — | — | 5 | — | 8085 | 1496 (0) | 9581 | 0.0016 | 5.9 |
| B15 | Me lesioné haciendo buceo en Cozumel, ¿me cubren la atención médica? | con límites | **no** | 6 / 6 | — | — | 5 | — | 8156 | 1487 (0) | 9643 | 0.0016 | 6.1 |
| B16 | Alquilé un auto en Orlando y le rayé la puerta al estacionar, ¿me cubren el daño del auto? | no encontrado | sí | 0 / 0 | +1 remisiones | — | 5 | — | 8076 | 306 (0) | 8382 | 0.0010 | 2.1 |
| B17 | La aerolínea perdió la maleta que despaché en mi vuelo a Madrid, ¿el seguro me paga? | con límites | sí | 10 / 10 | +2 remisiones | — | 6 | — | 7946 | 1921 (0) | 9867 | 0.0018 | 7.5 |
| B18 | Me caí haciendo parapente en Medellín, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | +2 remisiones | — | 6 | — | 8114 | 675 (0) | 8789 | 0.0011 | 3.3 |
| B19 | Tomé unos tragos de más en una fiesta en Cancún y me caí por las escaleras, ¿me cubren la atención? | no | sí | 1 / 2 | +2 remisiones | — | 7 | — | 7989 | 547 (0) | 8536 | 0.0011 | 2.4 |
| B20 | Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención? | con límites | sí | 6 / 6 | +2 remisiones | — | 7 | — | 7740 | 1443 (0) | 9183 | 0.0015 | 5.9 |
| B21 | Se me subió la presión en Roma y fui a que me la controlen, ¿me cubren esa consulta? | no | sí | 3 / 3 | +1 remisiones | — | 6 | — | 7971 | 699 (0) | 8670 | 0.0011 | 3.5 |
| B22 | En el aeropuerto me cobraron 80 dólares por exceso de equipaje, ¿el seguro me los devuelve? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7867 | 592 (0) | 8459 | 0.0011 | 2.9 |
| B23 | Alquilé un auto en Chile, se malogró en la carretera y pagué la grúa, ¿me lo reembolsan? | con límites | sí | 1 / 1 | — | Plan de Beneficio | 5 | — | 6794 | 787 (0) | 7581 | 0.0011 | 3.9 |
| B24 | Me internaron en Lisboa y no puedo llamar a mi familia, ¿pueden avisarles ustedes? | con límites | **no** | 1 / 1 | — | — | 5 | — | 6347 | 1953 (0) | 8300 | 0.0016 | 9.6 |
| B25 | Quiero aprovechar el viaje para hacerme una cirugía estética en Colombia, ¿me la cubre el seguro? | no | sí | 1 / 1 | — | — | 6 | — | 8024 | 330 (0) | 8354 | 0.0010 | 2.1 |
| B26 | Mi maleta no apareció en cuatro días después de reclamar a la aerolínea y tuve que comprarme ropa, ¿me lo pagan? | con límites | sí | 4 / 4 | — | Plan de Beneficio | 5 | — | 7327 | 1400 (0) | 8727 | 0.0014 | 5.6 |
| B27 | Perdí mi pasaporte en Roma, ¿el seguro me paga el trámite del pasaporte nuevo? | no | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6685 | 531 (0) | 7216 | 0.0009 | 2.8 |
| B28 | Me robaron el celular en la calle en Buenos Aires, ¿me cubre? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6823 | 491 (0) | 7314 | 0.0009 | 2.6 |

- **Veredictos aceptables al primer intento: 24 de 28.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 24 de 28.
- Sin texto generado al primer intento: 0 de 28.
- Citas propuestas por el modelo: 87; aceptadas tras verificar contra el pasaje y el PDF: 86.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9024, mínimo 7216, máximo 13707.
- Tokens por consulta completa (pregunta nueva): promedio 9024, máximo 13707.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0014, máximo USD 0.0032.
- Tiempo por respuesta (sin la normalización): promedio 5.4 s, máximo 19.6 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 2 de 28.
