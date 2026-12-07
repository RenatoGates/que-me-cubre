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
| B01 | Mi maleta llegó a Madrid dos días después que yo y tuve que comprarme ropa y cosas de aseo, ¿me devuelven lo que gasté? | con límites | sí | 5 / 5 | +2 remisiones | — | 6 | — | 8471 | 1388 (0) | 9859 | 0.0015 | 6.1 |
| B02 | Mi mamá falleció en Lima cuando yo estaba de viaje en Cancún y tuve que regresar antes, ¿me devuelven las noches de hotel que ya había pagado y no usé? | con límites | sí | 4 / 4 | +2 remisiones | — | 6 | — | 9016 | 3441 (0) | 12457 | 0.0026 | 14.3 |
| B03 | Me fracturé el tobillo haciendo parapente en Bariloche, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | +2 remisiones | — | 6 | — | 8191 | 578 (0) | 8769 | 0.0011 | 3.3 |
| B04 | Me dio apendicitis tres días antes de viajar y no pude ir, ¿me devuelven el hotel y el pasaje que ya había pagado? | con límites | sí | 1 / 1 | +2 remisiones | — | 6 | — | 8972 | 2898 (0) | 11870 | 0.0023 | 12.6 |
| B05 | Viajé con mi perro a Santiago y se enfermó allá, ¿me cubren el veterinario? | no encontrado | sí | 1 / 1 | +2 remisiones | — | 7 | — | 8448 | 420 (0) | 8868 | 0.0011 | 2.5 |
| B06 | Mi vuelo de regreso se retrasó 8 horas y no había otro vuelo; pagué hotel y comida en el aeropuerto, ¿me lo reembolsan? | con límites | sí | 3 / 3 | — | tope de cobertura convenido | 5 | — | 7755 | 1073 (0) | 8828 | 0.0013 | 4.7 |
| B07 | Estoy internado en un hospital en Madrid y quiero que le avisen a mi familia en Lima, ¿lo pueden hacer? | con límites | **no** | 2 / 2 | +1 remisiones | — | 7 | — | 7902 | 2348 (0) | 10250 | 0.0020 | 10.5 |
| B08 | Choqué el auto en Miami y me acusan de causar el accidente; necesito un abogado, ¿me lo pagan? | con límites | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7967 | 854 (0) | 8821 | 0.0012 | 4.2 |
| B09 | Viajé a Nueva York para dar a luz allá, ¿me cubren el parto? | no | sí | 2 / 2 | — | — | 5 | — | 7436 | 460 (0) | 7896 | 0.0010 | 2.4 |
| B10 | La aerolínea perdió mi maleta en el vuelo a Miami y ya me pagó una indemnización, ¿el seguro me da algo más? | con límites | sí | 7 / 7 | — | voucher correspondiente al plan INTERSEGURO adquirido | 6 | — | 7781 | 1527 (0) | 9308 | 0.0015 | 6.2 |
| B11 | Mi gato viajó conmigo y se lastimó en el hotel, ¿me cubren la atención del gato? | no encontrado | sí | 0 / 0 | — | — | 5 | — | 7769 | 699 (0) | 8468 | 0.0011 | 4.3 |
| B12 | Mi vuelo de línea se demoró 7 horas y no tenía otra forma de viajar; gasté en comida y hotel, ¿me reembolsan? | con límites | sí (al primer intento: sin texto, Claude: la respuesta se cortó al llegar al tope de 8000 tokens.) | 3 / 3 | — | Solicitud-Certificado | 5 | — | 7999 | 1430 (0) | 9429 | 0.0015 | 6.1 |
| B13 | Viajaba con un pasaje sujeto a espacio disponible, porque mi papá trabaja en la aerolínea, y el vuelo se demoró 8 horas, ¿me reembolsan la comida y el hotel? | no | sí | 3 / 3 | — | Solicitud-Certificado de la póliza | 5 | — | 8069 | 1005 (0) | 9074 | 0.0013 | 4.5 |
| B14 | En Cancún me dio un dolor de muela muy fuerte y tuve que ir al dentista de urgencia, ¿me cubre? | con límites | sí | 8 / 8 | — | Solicitud-Certificado | 5 | — | 8093 | 1838 (0) | 9931 | 0.0017 | 7.1 |
| B15 | Me lesioné haciendo buceo en Cozumel, ¿me cubren la atención médica? | con límites | **no** | 5 / 5 | — | — | 5 | — | 8152 | 1241 (0) | 9393 | 0.0014 | 5.4 |
| B16 | Alquilé un auto en Orlando y le rayé la puerta al estacionar, ¿me cubren el daño del auto? | no encontrado | sí | 0 / 0 | +1 remisiones | — | 5 | — | 8084 | 283 (0) | 8367 | 0.0009 | 2.0 |
| B17 | La aerolínea perdió la maleta que despaché en mi vuelo a Madrid, ¿el seguro me paga? | con límites | sí | 8 / 8 | +2 remisiones | — | 6 | — | 7954 | 1591 (0) | 9545 | 0.0016 | 6.4 |
| B18 | Me caí haciendo parapente en Medellín, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | +2 remisiones | — | 6 | — | 8126 | 908 (0) | 9034 | 0.0013 | 3.9 |
| B19 | Tomé unos tragos de más en una fiesta en Cancún y me caí por las escaleras, ¿me cubren la atención? | no | sí | 3 / 3 | +2 remisiones | — | 7 | — | 7993 | 955 (0) | 8948 | 0.0013 | 5.3 |
| B20 | Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención? | con límites | sí (al primer intento: sin texto, Claude: la respuesta se cortó al llegar al tope de 8000 tokens.) | 6 / 6 | +2 remisiones | — | 7 | — | 7752 | 1359 (0) | 9111 | 0.0015 | 5.9 |
| B21 | Se me subió la presión en Roma y fui a que me la controlen, ¿me cubren esa consulta? | no | sí | 3 / 3 | +1 remisiones | — | 6 | — | 7963 | 816 (0) | 8779 | 0.0012 | 4.0 |
| B22 | En el aeropuerto me cobraron 80 dólares por exceso de equipaje, ¿el seguro me los devuelve? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7867 | 496 (0) | 8363 | 0.0010 | 2.6 |
| B23 | Alquilé un auto en Chile, se malogró en la carretera y pagué la grúa, ¿me lo reembolsan? | con límites | sí | 1 / 1 | — | Plan de Beneficio | 5 | — | 6790 | 771 (0) | 7561 | 0.0011 | 3.7 |
| B24 | Me internaron en Lisboa y no puedo llamar a mi familia, ¿pueden avisarles ustedes? | con límites | **no** | 2 / 2 | — | — | 5 | — | 6359 | 2091 (0) | 8450 | 0.0017 | 9.9 |
| B25 | Quiero aprovechar el viaje para hacerme una cirugía estética en Colombia, ¿me la cubre el seguro? | no | sí | 1 / 1 | — | — | 6 | — | 8028 | 300 (0) | 8328 | 0.0010 | 2.1 |
| B26 | Mi maleta no apareció en cuatro días después de reclamar a la aerolínea y tuve que comprarme ropa, ¿me lo pagan? | con límites | sí | 4 / 4 | — | Plan de Beneficio | 5 | — | 7315 | 1450 (0) | 8765 | 0.0015 | 5.8 |
| B27 | Perdí mi pasaporte en Roma, ¿el seguro me paga el trámite del pasaporte nuevo? | no | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6677 | 499 (0) | 7176 | 0.0009 | 3.0 |
| B28 | Me robaron el celular en la calle en Buenos Aires, ¿me cubre? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6835 | 482 (0) | 7317 | 0.0009 | 2.7 |

- **Veredictos aceptables al primer intento: 23 de 28.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 25 de 28.
- Sin texto generado al primer intento: 2 de 28: B12 (Claude: la respuesta se cortó al llegar al tope de 8000 tokens.), B20 (Claude: la respuesta se cortó al llegar al tope de 8000 tokens.).
- Citas propuestas por el modelo: 84; aceptadas tras verificar contra el pasaje y el PDF: 84.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9034, mínimo 7176, máximo 12457.
- Tokens por consulta completa (pregunta nueva): promedio 9034, máximo 12457.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0014, máximo USD 0.0026.
- Tiempo por respuesta (sin la normalización): promedio 5.4 s, máximo 14.3 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 5 de 28.
