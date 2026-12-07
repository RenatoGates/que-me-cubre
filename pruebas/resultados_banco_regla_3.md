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
| B01 | Mi maleta llegó a Madrid dos días después que yo y tuve que comprarme ropa y cosas de aseo, ¿me devuelven lo que gasté? | con límites | sí | 7 / 7 | +2 remisiones | — | 6 | — | 8530 | 4124 (0) | 12654 | 0.0029 | 16.5 |
| B02 | Mi mamá falleció en Lima cuando yo estaba de viaje en Cancún y tuve que regresar antes, ¿me devuelven las noches de hotel que ya había pagado y no usé? | con límites | sí | 4 / 4 | +2 remisiones | — | 6 | — | 9099 | 8000 (0) | 17099 | 0.0049 | 25.2 |
| B03 | Me fracturé el tobillo haciendo parapente en Bariloche, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | +2 remisiones | — | 6 | — | 8077 | 1633 (0) | 9710 | 0.0016 | 7.4 |
| B04 | Me dio apendicitis tres días antes de viajar y no pude ir, ¿me devuelven el hotel y el pasaje que ya había pagado? | con límites | sí | 2 / 2 | +2 remisiones | — | 6 | — | 9039 | 3467 (0) | 12506 | 0.0026 | 13.9 |
| B05 | Viajé con mi perro a Santiago y se enfermó allá, ¿me cubren el veterinario? | no encontrado | sí | 1 / 1 | +2 remisiones | — | 7 | — | 8507 | 434 (0) | 8941 | 0.0011 | 3.4 |
| B06 | Mi vuelo de regreso se retrasó 8 horas y no había otro vuelo; pagué hotel y comida en el aeropuerto, ¿me lo reembolsan? | con límites | sí | 3 / 3 | — | tope de cobertura convenido | 5 | — | 7826 | 1129 (0) | 8955 | 0.0013 | 4.9 |
| B07 | Estoy internado en un hospital en Madrid y quiero que le avisen a mi familia en Lima, ¿lo pueden hacer? | con límites | **no** | 2 / 2 | +1 remisiones | — | 7 | — | 7961 | 2158 (0) | 10119 | 0.0019 | 9.8 |
| B08 | Choqué el auto en Miami y me acusan de causar el accidente; necesito un abogado, ¿me lo pagan? | con límites | sí | 2 / 2 | +2 remisiones | — | 6 | — | 8030 | 914 (0) | 8944 | 0.0013 | 4.3 |
| B09 | Viajé a Nueva York para dar a luz allá, ¿me cubren el parto? | no | sí | 2 / 2 | — | — | 5 | — | 7507 | 428 (0) | 7935 | 0.0010 | 2.4 |
| B10 | La aerolínea perdió mi maleta en el vuelo a Miami y ya me pagó una indemnización, ¿el seguro me da algo más? | con límites | sí | 5 / 5 | — | voucher correspondiente al plan INTERSEGURO adquirido | 6 | — | 7856 | 1547 (0) | 9403 | 0.0016 | 6.4 |
| B11 | Mi gato viajó conmigo y se lastimó en el hotel, ¿me cubren la atención del gato? | no encontrado | sí | 2 / 2 | — | — | 5 | — | 7832 | 410 (0) | 8242 | 0.0010 | 2.5 |
| B12 | Mi vuelo de línea se demoró 7 horas y no tenía otra forma de viajar; gasté en comida y hotel, ¿me reembolsan? | sí | **no** | 3 / 3 | — | Solicitud-Certificado | 5 | — | 8066 | 1133 (0) | 9199 | 0.0014 | 6.1 |
| B13 | Viajaba con un pasaje sujeto a espacio disponible, porque mi papá trabaja en la aerolínea, y el vuelo se demoró 8 horas, ¿me reembolsan la comida y el hotel? | no | sí | 3 / 3 | — | Solicitud-Certificado de la póliza | 5 | — | 8128 | 956 (0) | 9084 | 0.0013 | 4.3 |
| B14 | En Cancún me dio un dolor de muela muy fuerte y tuve que ir al dentista de urgencia, ¿me cubre? | con límites | sí | 8 / 8 | — | Solicitud-Certificado | 5 | — | 8156 | 1804 (0) | 9960 | 0.0017 | 6.9 |
| B15 | Me lesioné haciendo buceo en Cozumel, ¿me cubren la atención médica? | con límites | **no** | 5 / 5 | — | — | 5 | — | 8227 | 1364 (0) | 9591 | 0.0015 | 5.7 |
| B16 | Alquilé un auto en Orlando y le rayé la puerta al estacionar, ¿me cubren el daño del auto? | no encontrado | sí | 0 / 0 | +1 remisiones | — | 5 | — | 8139 | 304 (0) | 8443 | 0.0010 | 2.0 |
| B17 | La aerolínea perdió la maleta que despaché en mi vuelo a Madrid, ¿el seguro me paga? | con límites | sí | 8 / 8 | +2 remisiones | — | 6 | — | 8033 | 3849 (0) | 11882 | 0.0027 | 15.7 |
| B18 | Me caí haciendo parapente en Medellín, ¿me cubren los gastos médicos? | no | sí | 2 / 2 | +2 remisiones | — | 6 | — | 8185 | 944 (0) | 9129 | 0.0013 | 4.1 |
| B19 | Tomé unos tragos de más en una fiesta en Cancún y me caí por las escaleras, ¿me cubren la atención? | no | sí | 1 / 2 | +2 remisiones | — | 7 | — | 8056 | 8000 (0) | 16056 | 0.0048 | 24.1 |
| B20 | Tengo diabetes desde hace años y me descompensé en Miami, ¿me cubren la atención? | no encontrado | **no** | 4 / 4 | +2 remisiones | Dolencias preexistentes y dolencias crónicas | 7 | — | 7823 | 1262 (0) | 9085 | 0.0014 | 5.7 |
| B21 | Se me subió la presión en Roma y fui a que me la controlen, ¿me cubren esa consulta? | no | sí | 5 / 5 | +1 remisiones | — | 6 | — | 8026 | 1241 (0) | 9267 | 0.0014 | 5.2 |
| B22 | En el aeropuerto me cobraron 80 dólares por exceso de equipaje, ¿el seguro me los devuelve? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 6 | — | 7946 | 471 (0) | 8417 | 0.0010 | 2.5 |
| B23 | Alquilé un auto en Chile, se malogró en la carretera y pagué la grúa, ¿me lo reembolsan? | con límites | sí | 1 / 1 | — | Plan de Beneficio | 5 | — | 6853 | 795 (0) | 7648 | 0.0011 | 3.6 |
| B24 | Me internaron en Lisboa y no puedo llamar a mi familia, ¿pueden avisarles ustedes? | con límites | **no** | 3 / 3 | — | — | 5 | — | 6418 | 2975 (0) | 9393 | 0.0021 | 12.9 |
| B25 | Quiero aprovechar el viaje para hacerme una cirugía estética en Colombia, ¿me la cubre el seguro? | no | sí | 1 / 1 | — | — | 6 | — | 8095 | 350 (0) | 8445 | 0.0010 | 2.4 |
| B26 | Mi maleta no apareció en cuatro días después de reclamar a la aerolínea y tuve que comprarme ropa, ¿me lo pagan? | con límites | sí | 3 / 3 | — | Plan de Beneficio | 5 | — | 7394 | 1331 (0) | 8725 | 0.0014 | 5.0 |
| B27 | Perdí mi pasaporte en Roma, ¿el seguro me paga el trámite del pasaporte nuevo? | no | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6752 | 539 (0) | 7291 | 0.0009 | 2.8 |
| B28 | Me robaron el celular en la calle en Buenos Aires, ¿me cubre? | no encontrado | sí | 2 / 2 | +2 remisiones | — | 5 | — | 6894 | 475 (0) | 7369 | 0.0009 | 2.4 |

- **Veredictos aceptables al primer intento: 23 de 28.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 23 de 28.
- Sin texto generado al primer intento: 0 de 28.
- Citas propuestas por el modelo: 86; aceptadas tras verificar contra el pasaje y el PDF: 85.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9768, mínimo 7291, máximo 17099.
- Tokens por consulta completa (pregunta nueva): promedio 9768, máximo 17099.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0017, máximo USD 0.0049.
- Tiempo por respuesta (sin la normalización): promedio 7.4 s, máximo 25.2 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 7 de 28.
