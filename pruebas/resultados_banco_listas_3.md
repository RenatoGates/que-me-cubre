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
| B01 | Mi maleta llegó a Madrid dos días después que yo y tuve que comprarme ropa y cosas de aseo, ¿me devuelven lo que gasté? | con límites | sí | 5 / 5 | +2 remisiones | — | 6 | — | 8411 | 3315 (0) | 11726 | 0.0025 | 14.6 |
| B02 | Mi mamá falleció en Lima cuando yo estaba de viaje en Cancún y tuve que regresar antes, ¿me devuelven las noches de hotel que ya había pagado y no usé? | con límites | sí | 4 / 4 | +2 remisiones | — | 6 | — | 9028 | 3940 (0) | 12968 | 0.0029 | 16.0 |
| B03 | Me fracturé el tobillo haciendo parapente en Bariloche, ¿me cubren los gastos médicos? | no | sí | 3 / 3 | B4 - Continuación de Tratamiento en País de Residencia; +2 remisiones | — | 6 | — | 8009 | 1016 (0) | 9025 | 0.0013 | 4.6 |
| B04 | Me dio apendicitis tres días antes de viajar y no pude ir, ¿me devuelven el hotel y el pasaje que ya había pagado? | con límites | sí | 3 / 3 | +2 remisiones | — | 6 | — | 8960 | 2878 (0) | 11838 | 0.0023 | 11.9 |
| B05 | Viajé con mi perro a Santiago y se enfermó allá, ¿me cubren el veterinario? | no encontrado | sí | 0 / 0 | +2 remisiones | — | 7 | — | 8444 | 280 (0) | 8724 | 0.0010 | 2.2 |
| B06 | Mi vuelo de regreso se retrasó 8 horas y no había otro vuelo; pagué hotel y comida en el aeropuerto, ¿me lo reembolsan? | con límites | sí | 3 / 3 | — | tope de cobertura convenido | 5 | — | 7759 | 1043 (0) | 8802 | 0.0013 | 4.5 |
| B07 | Estoy internado en un hospital en Madrid y quiero que le avisen a mi familia en Lima, ¿lo pueden hacer? | con límites | **no** | 2 / 2 | +2 remisiones | — | 6 | — | 7491 | 794 (0) | 8285 | 0.0011 | 3.9 |
| B08 | Choqué el auto en Miami y me acusan de causar el accidente; necesito un abogado, ¿me lo pagan? | con límites | sí | 3 / 3 | +2 remisiones | plan | 6 | — | 7955 | 3503 (0) | 11458 | 0.0025 | 15.2 |
| B09 | Viajé a Nueva York para dar a luz allá, ¿me cubren el parto? | no | sí | 3 / 3 | — | — | 6 | — | 7616 | 664 (0) | 8280 | 0.0011 | 3.2 |
| B10 | La aerolínea perdió mi maleta en el vuelo a Miami y ya me pagó una indemnización, ¿el seguro me da algo más? | con límites | sí | 6 / 6 | — | — | 6 | — | 7769 | 1410 (0) | 9179 | 0.0015 | 6.0 |
| B11 | Mi gato viajó conmigo y se lastimó en el hotel, ¿me cubren la atención del gato? | no encontrado | sí | 0 / 0 | — | — | 5 | — | 7781 | 273 (0) | 8054 | 0.0009 | 2.1 |
| B12 | Mi vuelo de línea se demoró 7 horas y no tenía otra forma de viajar; gasté en comida y hotel, ¿me reembolsan? | sí | **no** | 3 / 3 | — | Solicitud-Certificado | 5 | — | 7526 | 1297 (0) | 8823 | 0.0014 | 5.1 |
| B13 | Viajaba con un pasaje sujeto a espacio disponible, porque mi papá trabaja en la aerolínea, y el vuelo se demoró 8 horas, ¿me reembolsan la comida y el hotel? | no | sí | 3 / 3 | — | Solicitud-Certificado de la póliza | 5 | — | 8069 | 1064 (0) | 9133 | 0.0013 | 4.5 |
| B14 | En Cancún me dio un dolor de muela muy fuerte y tuve que ir al dentista de urgencia, ¿me cubre? | con límites | sí | 8 / 8 | — | Solicitud-Certificado | 5 | — | 8077 | 1796 (0) | 9873 | 0.0017 | 6.8 |
| B15 | Me lesioné haciendo buceo en Cozumel, ¿me cubren la atención médica? | con límites | **no** | 5 / 5 | — | — | 5 | — | 8152 | 1192 (0) | 9344 | 0.0014 | 4.9 |
| B16 | Alquilé un auto en Orlando y le rayé la puerta al estacionar, ¿me cubren el daño del auto? | no encontrado | sí | 2 / 2 | +1 remisiones | — | 7 | — | 7959 | 429 (0) | 8388 | 0.0010 | 2.8 |
| B17 | La aerolínea perdió la maleta que despaché en mi vuelo a Madrid, ¿el seguro me paga? | con límites | sí | 10 / 10 | +2 remisiones | — | 6 | — | 7954 | 5611 (0) | 13565 | 0.0036 | 22.1 |
| B18 | Me caí haciendo parapente en Medellín, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | +2 remisiones | — | 10 | — | 8519 | 753 (0) | 9272 | 0.0012 | 3.7 |
| B19 | Tomé unos tragos de más en una fiesta en Cancún y me caí por las escaleras, ¿me cubren la atención? | no | sí | 3 / 3 | +2 remisiones | — | 10 | — | 8240 | 704 (0) | 8944 | 0.0012 | 3.2 |
| B20 | Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención? | con límites | sí | 4 / 4 | +2 remisiones | — | 11 | — | 8186 | 1108 (0) | 9294 | 0.0014 | 5.1 |
| B21 | Se me subió la presión en Roma y fui a que me la controlen, ¿me cubren esa consulta? | no | sí | 3 / 3 | +2 remisiones | — | 10 | — | 8446 | 1821 (0) | 10267 | 0.0018 | 8.4 |
| B22 | En el aeropuerto me cobraron 80 dólares por exceso de equipaje, ¿el seguro me los devuelve? | no encontrado | sí | 3 / 3 | +2 remisiones | — | 6 | — | 7593 | 582 (0) | 8175 | 0.0010 | 4.1 |
| B23 | Alquilé un auto en Chile, se malogró en la carretera y pagué la grúa, ¿me lo reembolsan? | con límites | sí | 1 / 1 | — | Plan de Beneficio | 5 | — | 6798 | 776 (0) | 7574 | 0.0011 | 3.8 |
| B24 | Me internaron en Lisboa y no puedo llamar a mi familia, ¿pueden avisarles ustedes? | con límites | **no** | 2 / 2 | — | — | 5 | — | 6351 | 2336 (0) | 8687 | 0.0018 | 10.2 |
| B25 | Quiero aprovechar el viaje para hacerme una cirugía estética en Colombia, ¿me la cubre el seguro? | no | sí | 1 / 1 | — | — | 10 | — | 8436 | 349 (0) | 8785 | 0.0010 | 2.1 |
| B26 | Mi maleta no apareció en cuatro días después de reclamar a la aerolínea y tuve que comprarme ropa, ¿me lo pagan? | con límites | sí | 3 / 3 | — | Plan de Beneficio | 5 | — | 6528 | 1335 (0) | 7863 | 0.0013 | 5.8 |
| B27 | Perdí mi pasaporte en Roma, ¿el seguro me paga el trámite del pasaporte nuevo? | no | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6689 | 529 (0) | 7218 | 0.0009 | 2.8 |
| B28 | Me robaron el celular en la calle en Buenos Aires, ¿me cubre? | no encontrado | sí | 1 / 1 | +2 remisiones | — | 5 | — | 6530 | 429 (0) | 6959 | 0.0009 | 2.1 |

- **Veredictos aceptables al primer intento: 24 de 28.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 24 de 28.
- Sin texto generado al primer intento: 0 de 28.
- Citas propuestas por el modelo: 88; aceptadas tras verificar contra el pasaje y el PDF: 88.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9304, mínimo 6959, máximo 13565.
- Tokens por consulta completa (pregunta nueva): promedio 9304, máximo 13565.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0015, máximo USD 0.0036.
- Tiempo por respuesta (sin la normalización): promedio 6.5 s, máximo 22.1 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 5 de 28.
