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
| B01 | Mi maleta llegó a Madrid dos días después que yo y tuve que comprarme ropa y cosas de aseo, ¿me devuelven lo que gasté? | con límites | sí | 4 / 4 | +2 remisiones | — | 6 | — | 8407 | 2848 (0) | 11255 | 0.0023 | 12.4 |
| B02 | Mi mamá falleció en Lima cuando yo estaba de viaje en Cancún y tuve que regresar antes, ¿me devuelven las noches de hotel que ya había pagado y no usé? | con límites | sí | 6 / 6 | +2 remisiones | — | 6 | — | 9028 | 3660 (0) | 12688 | 0.0027 | 14.0 |
| B03 | Me fracturé el tobillo haciendo parapente en Bariloche, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | B4 - Continuación de Tratamiento en País de Residencia; +2 remisiones | — | 6 | — | 8021 | 862 (0) | 8883 | 0.0012 | 3.9 |
| B04 | Me dio apendicitis tres días antes de viajar y no pude ir, ¿me devuelven el hotel y el pasaje que ya había pagado? | con límites | sí | 3 / 3 | +2 remisiones | — | 6 | — | 8968 | 3229 (0) | 12197 | 0.0025 | 13.8 |
| B05 | Viajé con mi perro a Santiago y se enfermó allá, ¿me cubren el veterinario? | no encontrado | sí | 1 / 1 | +2 remisiones | — | 7 | — | 8428 | 473 (0) | 8901 | 0.0011 | 2.8 |
| B06 | Mi vuelo de regreso se retrasó 8 horas y no había otro vuelo; pagué hotel y comida en el aeropuerto, ¿me lo reembolsan? | con límites | sí | 3 / 3 | — | tope de cobertura convenido | 5 | — | 7751 | 1114 (0) | 8865 | 0.0013 | 4.7 |
| B07 | Estoy internado en un hospital en Madrid y quiero que le avisen a mi familia en Lima, ¿lo pueden hacer? | con límites | **no** | 3 / 3 | +2 remisiones | — | 6 | — | 7483 | 2322 (0) | 9805 | 0.0019 | 10.2 |
| B08 | Choqué el auto en Miami y me acusan de causar el accidente; necesito un abogado, ¿me lo pagan? | con límites | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7955 | 786 (0) | 8741 | 0.0012 | 3.6 |
| B09 | Viajé a Nueva York para dar a luz allá, ¿me cubren el parto? | no | sí | 4 / 4 | — | — | 6 | — | 7632 | 2001 (0) | 9633 | 0.0018 | 9.4 |
| B10 | La aerolínea perdió mi maleta en el vuelo a Miami y ya me pagó una indemnización, ¿el seguro me da algo más? | con límites | sí | 7 / 7 | — | voucher correspondiente al plan INTERSEGURO adquirido | 6 | — | 7781 | 1453 (0) | 9234 | 0.0015 | 6.2 |
| B11 | Mi gato viajó conmigo y se lastimó en el hotel, ¿me cubren la atención del gato? | fuera de alcance | **no** | 0 / 0 | — | — | 5 | — | 7765 | 211 (0) | 7976 | 0.0009 | 2.5 |
| B12 | Mi vuelo de línea se demoró 7 horas y no tenía otra forma de viajar; gasté en comida y hotel, ¿me reembolsan? | sí | **no** | 3 / 3 | — | Solicitud-Certificado | 5 | — | 7530 | 1371 (0) | 8901 | 0.0014 | 5.5 |
| B13 | Viajaba con un pasaje sujeto a espacio disponible, porque mi papá trabaja en la aerolínea, y el vuelo se demoró 8 horas, ¿me reembolsan la comida y el hotel? | no | sí | 2 / 2 | — | — | 5 | — | 8065 | 1478 (0) | 9543 | 0.0015 | 6.8 |
| B14 | En Cancún me dio un dolor de muela muy fuerte y tuve que ir al dentista de urgencia, ¿me cubre? | con límites | sí | 8 / 8 | — | — | 5 | — | 8085 | 1605 (0) | 9690 | 0.0016 | 6.3 |
| B15 | Me lesioné haciendo buceo en Cozumel, ¿me cubren la atención médica? | con límites | **no** | 4 / 4 | — | — | 5 | — | 8144 | 1071 (0) | 9215 | 0.0014 | 5.0 |
| B16 | Alquilé un auto en Orlando y le rayé la puerta al estacionar, ¿me cubren el daño del auto? | no encontrado | sí | 2 / 2 | +1 remisiones | — | 7 | — | 7955 | 451 (0) | 8406 | 0.0010 | 2.4 |
| B17 | La aerolínea perdió la maleta que despaché en mi vuelo a Madrid, ¿el seguro me paga? | con límites | sí | 10 / 10 | +2 remisiones | — | 6 | — | 7954 | 4065 (0) | 12019 | 0.0028 | 15.8 |
| B18 | Me caí haciendo parapente en Medellín, ¿me cubren los gastos médicos? | no | sí | 3 / 3 | +2 remisiones | — | 10 | — | 8523 | 889 (0) | 9412 | 0.0013 | 3.9 |
| B19 | Tomé unos tragos de más en una fiesta en Cancún y me caí por las escaleras, ¿me cubren la atención? | no | sí | 2 / 3 | +2 remisiones | — | 10 | — | 8232 | 697 (0) | 8929 | 0.0012 | 3.2 |
| B20 | Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención? | con límites | sí | 4 / 4 | +2 remisiones | — | 11 | — | 8190 | 1068 (0) | 9258 | 0.0014 | 4.8 |
| B21 | Se me subió la presión en Roma y fui a que me la controlen, ¿me cubren esa consulta? | no | sí | 4 / 4 | +2 remisiones | — | 10 | — | 8458 | 968 (0) | 9426 | 0.0013 | 4.3 |
| B22 | En el aeropuerto me cobraron 80 dólares por exceso de equipaje, ¿el seguro me los devuelve? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7605 | 457 (0) | 8062 | 0.0010 | 2.5 |
| B23 | Alquilé un auto en Chile, se malogró en la carretera y pagué la grúa, ¿me lo reembolsan? | con límites | sí | 1 / 1 | — | Plan de Beneficio | 5 | — | 6790 | 787 (0) | 7577 | 0.0011 | 3.7 |
| B24 | Me internaron en Lisboa y no puedo llamar a mi familia, ¿pueden avisarles ustedes? | sí | sí | 2 / 2 | — | — | 5 | — | 6335 | 1910 (0) | 8245 | 0.0016 | 8.5 |
| B25 | Quiero aprovechar el viaje para hacerme una cirugía estética en Colombia, ¿me la cubre el seguro? | no | sí | 1 / 1 | — | — | 10 | — | 8436 | 303 (0) | 8739 | 0.0010 | 2.0 |
| B26 | Mi maleta no apareció en cuatro días después de reclamar a la aerolínea y tuve que comprarme ropa, ¿me lo pagan? | con límites | sí | 3 / 3 | — | Plan de Beneficio | 5 | — | 6742 | 1242 (0) | 7984 | 0.0013 | 5.3 |
| B27 | Perdí mi pasaporte en Roma, ¿el seguro me paga el trámite del pasaporte nuevo? | no | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6677 | 511 (0) | 7188 | 0.0009 | 2.9 |
| B28 | Me robaron el celular en la calle en Buenos Aires, ¿me cubre? | no encontrado | sí | 1 / 1 | +2 remisiones | — | 5 | — | 6526 | 409 (0) | 6935 | 0.0009 | 2.5 |

- **Veredictos aceptables al primer intento: 24 de 28.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 24 de 28.
- Sin texto generado al primer intento: 0 de 28.
- Citas propuestas por el modelo: 90; aceptadas tras verificar contra el pasaje y el PDF: 89.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9204, mínimo 6935, máximo 12688.
- Tokens por consulta completa (pregunta nueva): promedio 9204, máximo 12688.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0015, máximo USD 0.0028.
- Tiempo por respuesta (sin la normalización): promedio 6.0 s, máximo 15.8 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 4 de 28.
