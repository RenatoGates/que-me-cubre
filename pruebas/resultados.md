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
| P01 | Me torcí el dedo en Tarapoto y fui a un centro médico, ¿me cubre los gastos? | con límites | sí | 3 / 3 | B4 - Continuación de Tratamiento en País de Residencia; +2 remisiones | — | 5 | — | 7101 | 1109 (0) | 8210 | 0.0013 | 4.7 |
| P02 | Me dijeron que me saque una radiografía al llegar a Lima porque allá no tenían la especialidad, ¿eso también me cubre? | con límites | sí | 3 / 3 | B4 - Continuación de Tratamiento en País de Residencia; +2 remisiones | — | 5 | — | 7200 | 940 (0) | 8140 | 0.0012 | 4.1 |
| P03 | La aerolínea perdió mi maleta en el vuelo, ¿qué me pagan? | con límites | sí | 4 / 4 | +2 remisiones | — | 5 | — | 8504 | 1332 (0) | 9836 | 0.0015 | 5.4 |
| P04 | Tengo diabetes desde hace años; si me descompenso durante el viaje, ¿me cubren la atención? | con límites | sí | 3 / 3 | +2 remisiones | — | 7 | — | 8531 | 2447 (0) | 10978 | 0.0021 | 10.7 |
| P05 | Me enfermé dos días antes de viajar y no pude subir al avión, ¿me devuelven lo que pagué? | con límites | sí | 3 / 3 | +2 remisiones | — | 6 | — | 8803 | 1429 (0) | 10232 | 0.0016 | 5.9 |
| P06 | Se me rompió un diente comiendo durante el viaje, ¿me cubre el dentista? | con límites | sí | 5 / 5 | +2 remisiones | — | 5 | — | 7367 | 1416 (0) | 8783 | 0.0014 | 5.7 |
| P07 | Quiero aprovechar el viaje para operarme la nariz por estética, ¿lo cubre el seguro? | no | sí | 3 / 3 | +2 remisiones | — | 5 | — | 8301 | 553 (0) | 8854 | 0.0011 | 2.8 |
| P08 | Choqué el auto que alquilé durante el viaje, ¿el seguro paga la reparación? | no encontrado | sí | 0 / 0 | +2 remisiones | — | 7 | — | 8448 | 321 (0) | 8769 | 0.0010 | 2.2 |
| P09 | Me fracturé la pierna esquiando en una pista autorizada en Bariloche, ¿Pacífico me cubre? | no encontrado | sí | 3 / 3 | +2 remisiones | — | 6 | — | 7923 | 2596 (0) | 10519 | 0.0021 | 11.8 |
| P10 | Si durante el viaje el médico me pide una radiografía, ¿Rimac la cubre? | con límites | sí | 3 / 3 | — | límite de gastos médicos u hospitalarios por accidente o enfermedad | 5 | — | 6869 | 933 (0) | 7802 | 0.0012 | 4.2 |

- **Veredictos aceptables al primer intento: 10 de 10.** Es el número que cuenta: la app no reintenta, así que es lo que vive el usuario.
- Con un reintento del script (solo para avanzar la corrida): 10 de 10.
- Sin texto generado al primer intento: 0 de 10.
- Citas propuestas por el modelo: 30; aceptadas tras verificar contra el pasaje y el PDF: 30.
- Tokens por respuesta (normalización desde la caché, una llamada): promedio 9212, mínimo 7802, máximo 10978.
- Tokens por consulta completa (pregunta nueva): promedio 9212, máximo 10978.
- De la salida, razonamiento: 0%.
- Costo por consulta completa (pregunta nueva): promedio USD 0.0014, máximo USD 0.0021.
- Tiempo por respuesta (sin la normalización): promedio 5.8 s, máximo 11.8 s.
- Respuestas que abren con «Sí» o «No» contra el veredicto (ahora se marcan; las salidas generadas antes de ese cambio las tienen recortadas): 2 de 10.
