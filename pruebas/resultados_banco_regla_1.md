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
| B01 | Mi maleta llegó a Madrid dos días después que yo y tuve que comprarme ropa y cosas de aseo, ¿me devuelven lo que gasté? | con límites | sí | 6 / 6 | +2 remisiones | — | 6 | — | 8542 | 3463 (0) | 12005 | 0.0026 | 14.4 |
| B02 | Mi mamá falleció en Lima cuando yo estaba de viaje en Cancún y tuve que regresar antes, ¿me devuelven las noches de hotel que ya había pagado y no usé? | con límites | sí | 5 / 5 | +2 remisiones | — | 6 | — | 9091 | 3266 (0) | 12357 | 0.0025 | 13.1 |
| B03 | Me fracturé el tobillo haciendo parapente en Bariloche, ¿me cubren los gastos médicos? | no | sí | 1 / 1 | +2 remisiones | — | 6 | — | 8085 | 504 (0) | 8589 | 0.0011 | 2.8 |
| B04 | Me dio apendicitis tres días antes de viajar y no pude ir, ¿me devuelven el hotel y el pasaje que ya había pagado? | con límites | sí | 2 / 2 | +2 remisiones | — | 6 | — | 9035 | 3854 (0) | 12889 | 0.0028 | 15.7 |
| B05 | Viajé con mi perro a Santiago y se enfermó allá, ¿me cubren el veterinario? | no encontrado | sí | 1 / 1 | +2 remisiones | — | 7 | — | 8511 | 398 (0) | 8909 | 0.0010 | 2.4 |
| B06 | Mi vuelo de regreso se retrasó 8 horas y no había otro vuelo; pagué hotel y comida en el aeropuerto, ¿me lo reembolsan? | con límites | sí | 3 / 3 | — | tope de cobertura convenido | 5 | — | 7814 | 1066 (0) | 8880 | 0.0013 | 4.6 |
| B07 | Estoy internado en un hospital en Madrid y quiero que le avisen a mi familia en Lima, ¿lo pueden hacer? | no encontrado | **no** | 2 / 2 | +1 remisiones | — | 7 | — | 7969 | 833 (0) | 8802 | 0.0012 | 3.7 |
| B08 | Choqué el auto en Miami y me acusan de causar el accidente; necesito un abogado, ¿me lo pagan? | con límites | sí | 2 / 2 | +2 remisiones | voucher contratado | 6 | — | 8038 | 2163 (0) | 10201 | 0.0019 | 9.5 |
| B09 | Viajé a Nueva York para dar a luz allá, ¿me cubren el parto? | no | sí | 2 / 2 | — | — | 5 | — | 7507 | 448 (0) | 7955 | 0.0010 | 2.5 |
| B10 | La aerolínea perdió mi maleta en el vuelo a Miami y ya me pagó una indemnización, ¿el seguro me da algo más? | con límites | sí | 7 / 7 | — | voucher correspondiente al plan INTERSEGURO adquirido | 6 | — | 7852 | 1662 (0) | 9514 | 0.0016 | 6.6 |
| B11 | Mi gato viajó conmigo y se lastimó en el hotel, ¿me cubren la atención del gato? | no encontrado | sí | 2 / 2 | — | — | 5 | — | 7828 | 494 (0) | 8322 | 0.0010 | 2.6 |
| B12 | Mi vuelo de línea se demoró 7 horas y no tenía otra forma de viajar; gasté en comida y hotel, ¿me reembolsan? | sí | **no** | 3 / 3 | — | Solicitud-Certificado | 5 | — | 8070 | 1292 (0) | 9362 | 0.0015 | 5.3 |
| B13 | Viajaba con un pasaje sujeto a espacio disponible, porque mi papá trabaja en la aerolínea, y el vuelo se demoró 8 horas, ¿me reembolsan la comida y el hotel? | no | sí | 3 / 3 | — | Solicitud-Certificado de la póliza | 5 | — | 8136 | 1001 (0) | 9137 | 0.0013 | 3.7 |
| B14 | En Cancún me dio un dolor de muela muy fuerte y tuve que ir al dentista de urgencia, ¿me cubre? | con límites | sí | 8 / 8 | — | Solicitud-Certificado | 5 | — | 8148 | 1890 (0) | 10038 | 0.0018 | 7.2 |
| B15 | Me lesioné haciendo buceo en Cozumel, ¿me cubren la atención médica? | con límites | **no** | 7 / 7 | — | — | 5 | — | 8215 | 1757 (0) | 9972 | 0.0017 | 7.0 |
| B16 | Alquilé un auto en Orlando y le rayé la puerta al estacionar, ¿me cubren el daño del auto? | no encontrado | sí | 0 / 0 | +1 remisiones | — | 5 | — | 8143 | 274 (0) | 8417 | 0.0010 | 2.2 |
| B17 | La aerolínea perdió la maleta que despaché en mi vuelo a Madrid, ¿el seguro me paga? | con límites | sí | 6 / 6 | +2 remisiones | — | 6 | — | 8025 | 3145 (0) | 11170 | 0.0024 | 13.1 |
| B18 | Me caí haciendo parapente en Medellín, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | +2 remisiones | — | 6 | — | 8177 | 774 (0) | 8951 | 0.0012 | 3.9 |
| B19 | Tomé unos tragos de más en una fiesta en Cancún y me caí por las escaleras, ¿me cubren la atención? | no | sí | 2 / 3 | +2 remisiones | — | 7 | — | 8048 | 853 (0) | 8901 | 0.0012 | 4.0 |
| B20 | Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención? | con límites | sí | 6 / 6 | +2 remisiones | — | 7 | — | 7823 | 1441 (0) | 9264 | 0.0015 | 6.0 |
| B21 | Se me subió la presión en Roma y fui a que me la controlen, ¿me cubren esa consulta? | no | sí | 2 / 2 | +1 remisiones | ADD ON de preexistencia | 6 | — | 8030 | 2053 (0) | 10083 | 0.0018 | 9.4 |
| B22 | En el aeropuerto me cobraron 80 dólares por exceso de equipaje, ¿el seguro me los devuelve? | no | **no** | 2 / 2 | +2 remisiones | — | 6 | — | 7938 | 8000 (0) | 15938 | 0.0048 | 24.4 |
| B23 | Alquilé un auto en Chile, se malogró en la carretera y pagué la grúa, ¿me lo reembolsan? | con límites | sí | 1 / 1 | — | Plan de Beneficio | 5 | — | 6869 | 814 (0) | 7683 | 0.0011 | 4.1 |
| B24 | Me internaron en Lisboa y no puedo llamar a mi familia, ¿pueden avisarles ustedes? | con límites | **no** | 2 / 2 | — | — | 5 | — | 6410 | 1866 (0) | 8276 | 0.0016 | 8.6 |
| B25 | Quiero aprovechar el viaje para hacerme una cirugía estética en Colombia, ¿me la cubre el seguro? | no | sí | 1 / 1 | — | — | 6 | — | 8103 | 363 (0) | 8466 | 0.0010 | 2.3 |
| B26 | Mi maleta no apareció en cuatro días después de reclamar a la aerolínea y tuve que comprarme ropa, ¿me lo pagan? | con límites | sí | 3 / 3 | — | Plan de Beneficio | 5 | — | 7386 | 1258 (0) | 8644 | 0.0014 | 5.6 |
| B27 | Perdí mi pasaporte en Roma, ¿el seguro me paga el trámite del pasaporte nuevo? | no | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6740 | 520 (0) | 7260 | 0.0009 | 2.8 |
| B28 | Me robaron el celular en la calle en Buenos Aires, ¿me cubre? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6898 | 471 (0) | 7369 | 0.0009 | 2.7 |

- **Veredictos aceptables al primer intento: 23 de 28.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 23 de 28.
- Sin texto generado al primer intento: 0 de 28.
- Citas propuestas por el modelo: 86; aceptadas tras verificar contra el pasaje y el PDF: 85.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9548, mínimo 7260, máximo 15938.
- Tokens por consulta completa (pregunta nueva): promedio 9548, máximo 15938.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0016, máximo USD 0.0048.
- Tiempo por respuesta (sin la normalización): promedio 6.8 s, máximo 24.4 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 4 de 28.
