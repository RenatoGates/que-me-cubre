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
| B01 | Mi maleta llegó a Madrid dos días después que yo y tuve que comprarme ropa y cosas de aseo, ¿me devuelven lo que gasté? | con límites | sí | 5 / 5 | +2 remisiones | — | 6 | — | 8467 | 1219 (0) | 9686 | 0.0015 | 5.6 |
| B02 | Mi mamá falleció en Lima cuando yo estaba de viaje en Cancún y tuve que regresar antes, ¿me devuelven las noches de hotel que ya había pagado y no usé? | con límites | sí | 4 / 4 | +2 remisiones | — | 6 | — | 9016 | 3576 (0) | 12592 | 0.0027 | 14.7 |
| B03 | Me fracturé el tobillo haciendo parapente en Bariloche, ¿me cubren los gastos médicos? | no | sí | 1 / 1 | +2 remisiones | — | 6 | — | 8006 | 481 (0) | 8487 | 0.0010 | 2.7 |
| B04 | Me dio apendicitis tres días antes de viajar y no pude ir, ¿me devuelven el hotel y el pasaje que ya había pagado? | con límites | sí | 3 / 3 | +2 remisiones | — | 6 | — | 8968 | 3489 (0) | 12457 | 0.0026 | 14.2 |
| B05 | Viajé con mi perro a Santiago y se enfermó allá, ¿me cubren el veterinario? | no encontrado | sí | 0 / 0 | +2 remisiones | — | 7 | — | 8448 | 265 (0) | 8713 | 0.0010 | 2.0 |
| B06 | Mi vuelo de regreso se retrasó 8 horas y no había otro vuelo; pagué hotel y comida en el aeropuerto, ¿me lo reembolsan? | con límites | sí | 3 / 3 | — | tope de cobertura convenido | 5 | — | 7759 | 8000 (0) | 15759 | 0.0048 | 25.9 |
| B07 | Estoy internado en un hospital en Madrid y quiero que le avisen a mi familia en Lima, ¿lo pueden hacer? | con límites | **no** | 2 / 2 | +1 remisiones | — | 7 | — | 7898 | 2330 (0) | 10228 | 0.0020 | 11.1 |
| B08 | Choqué el auto en Miami y me acusan de causar el accidente; necesito un abogado, ¿me lo pagan? | con límites | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7955 | 881 (0) | 8836 | 0.0012 | 4.1 |
| B09 | Viajé a Nueva York para dar a luz allá, ¿me cubren el parto? | no | sí | 3 / 3 | — | — | 5 | — | 7440 | 684 (0) | 8124 | 0.0011 | 3.7 |
| B10 | La aerolínea perdió mi maleta en el vuelo a Miami y ya me pagó una indemnización, ¿el seguro me da algo más? | con límites | sí | 8 / 8 | — | voucher correspondiente al plan INTERSEGURO adquirido | 6 | — | 7785 | 1653 (0) | 9438 | 0.0016 | 13.1 |
| B11 | Mi gato viajó conmigo y se lastimó en el hotel, ¿me cubren la atención del gato? | fuera de alcance | **no** | 0 / 0 | — | — | 5 | — | 7777 | 232 (0) | 8009 | 0.0009 | 2.0 |
| B12 | Mi vuelo de línea se demoró 7 horas y no tenía otra forma de viajar; gasté en comida y hotel, ¿me reembolsan? | sí | **no** | 4 / 4 | — | Solicitud-Certificado | 5 | — | 7999 | 1237 (0) | 9236 | 0.0014 | 5.0 |
| B13 | Viajaba con un pasaje sujeto a espacio disponible, porque mi papá trabaja en la aerolínea, y el vuelo se demoró 8 horas, ¿me reembolsan la comida y el hotel? | no | sí | 2 / 2 | — | — | 5 | — | 8065 | 1890 (0) | 9955 | 0.0018 | 7.9 |
| B14 | En Cancún me dio un dolor de muela muy fuerte y tuve que ir al dentista de urgencia, ¿me cubre? | con límites | sí | 8 / 8 | — | Solicitud-Certificado | 5 | — | 8077 | 1777 (0) | 9854 | 0.0017 | 7.0 |
| B15 | Me lesioné haciendo buceo en Cozumel, ¿me cubren la atención médica? | con límites | **no** | 4 / 4 | — | — | 5 | — | 8140 | 1257 (0) | 9397 | 0.0014 | 5.2 |
| B16 | Alquilé un auto en Orlando y le rayé la puerta al estacionar, ¿me cubren el daño del auto? | no encontrado | sí | 0 / 0 | +1 remisiones | — | 5 | — | 8076 | 271 (0) | 8347 | 0.0009 | 2.3 |
| B17 | La aerolínea perdió la maleta que despaché en mi vuelo a Madrid, ¿el seguro me paga? | con límites | sí | 9 / 9 | +2 remisiones | — | 6 | — | 7962 | 8000 (0) | 15962 | 0.0048 | 25.1 |
| B18 | Me caí haciendo parapente en Medellín, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | +2 remisiones | — | 6 | — | 8122 | 815 (0) | 8937 | 0.0012 | 3.9 |
| B19 | Tomé unos tragos de más en una fiesta en Cancún y me caí por las escaleras, ¿me cubren la atención? | no | sí | 2 / 2 | +2 remisiones | — | 7 | — | 7997 | 1628 (0) | 9625 | 0.0016 | 7.5 |
| B20 | Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención? | con límites | sí | 4 / 4 | +2 remisiones | — | 7 | — | 7756 | 1176 (0) | 8932 | 0.0014 | 5.3 |
| B21 | Se me subió la presión en Roma y fui a que me la controlen, ¿me cubren esa consulta? | no | sí | 3 / 3 | +1 remisiones | — | 6 | — | 7971 | 788 (0) | 8759 | 0.0012 | 3.6 |
| B22 | En el aeropuerto me cobraron 80 dólares por exceso de equipaje, ¿el seguro me los devuelve? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7871 | 557 (0) | 8428 | 0.0011 | 3.0 |
| B23 | Alquilé un auto en Chile, se malogró en la carretera y pagué la grúa, ¿me lo reembolsan? | con límites | sí | 1 / 1 | — | Plan de Beneficio | 5 | — | 6794 | 751 (0) | 7545 | 0.0011 | 3.7 |
| B24 | Me internaron en Lisboa y no puedo llamar a mi familia, ¿pueden avisarles ustedes? | con límites | **no** | 2 / 2 | — | — | 5 | — | 6351 | 751 (0) | 7102 | 0.0010 | 3.7 |
| B25 | Quiero aprovechar el viaje para hacerme una cirugía estética en Colombia, ¿me la cubre el seguro? | no | sí | 1 / 1 | — | — | 6 | — | 8028 | 362 (0) | 8390 | 0.0010 | 2.5 |
| B26 | Mi maleta no apareció en cuatro días después de reclamar a la aerolínea y tuve que comprarme ropa, ¿me lo pagan? | con límites | sí | 3 / 3 | — | Plan de Beneficio | 5 | — | 7323 | 1419 (0) | 8742 | 0.0014 | 7.1 |
| B27 | Perdí mi pasaporte en Roma, ¿el seguro me paga el trámite del pasaporte nuevo? | no | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6681 | 550 (0) | 7231 | 0.0009 | 2.9 |
| B28 | Me robaron el celular en la calle en Buenos Aires, ¿me cubre? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6831 | 470 (0) | 7301 | 0.0009 | 2.8 |

- **Veredictos aceptables al primer intento: 23 de 28.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 23 de 28.
- Sin texto generado al primer intento: 0 de 28.
- Citas propuestas por el modelo: 82; aceptadas tras verificar contra el pasaje y el PDF: 82.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9503, mínimo 7102, máximo 15962.
- Tokens por consulta completa (pregunta nueva): promedio 9503, máximo 15962.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0016, máximo USD 0.0048.
- Tiempo por respuesta (sin la normalización): promedio 7.1 s, máximo 25.9 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 4 de 28.
