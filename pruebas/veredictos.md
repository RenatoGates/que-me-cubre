# Veredictos: ¿salen de lo que dice cada póliza?

Generado por `pruebas/medir_veredictos.py`. Claude Haiku, primer intento. «Cubre falso» es un «Cubre»
en una pregunta cuyas citas traen un límite (el veredicto esperado y la cita que lo justifica están en
`pruebas/preguntas.json`, campo `limite_en_el_texto`, verificados contra el texto de las citas).

- **Original**: el prompt antes de exigir un límite.
- **Ajuste anterior**: «con límites» solo con una cifra; un tope cuya cifra está en otro documento contaba
  como «Cubre», y el código pasaba a «Cubre» lo que llegaba sin límite.
- **Ahora**: «con límites» cuando una cita limita lo que la persona recibe (un tope aunque la cifra esté en
  otro documento, un requisito de la cobertura que el caso puede no cumplir, un descuento); «Cubre» si
  ninguna cita lo limita. El código ya no pasa a «Cubre» un «con límites» que tenga una condición citada.

| Veredicto | Original | Ajuste anterior, corrida 1 | Ajuste anterior, corrida 2 | Ahora, corrida 1 | Ahora, corrida 2 |
|---|---:|---:|---:|---:|---:|
| Cubre | 0 | 6 | 7 | 0 | 0 |
| Cubre con límites | 7 | 0 | 0 | 7 | 7 |
| No cubre | 1 | 1 | 1 | 1 | 1 |
| No está en tu póliza | 2 | 3 | 2 | 2 | 2 |
| **«Cubre» falso** (la cita trae un límite) | 0 | 6 | 7 | 0 | 0 |
| Veredicto esperado | 10 de 10 | 3 de 10 | 3 de 10 | 10 de 10 | 10 de 10 |

- En las dos corridas de ahora, el modelo nombró el límite con su cita en todas las «con límites» de las 10
  preguntas; el código tuvo que tomarlo de una condición en 0 de esas 20 respuestas.

| # | Esperado | Antes (original · ajuste anterior ×2 · ahora, corrida 1) | Ahora, corrida 2 | Límite que muestra (corrida 2) |
|---|---|---|---|---|
| P01 | Cubre con límites | Cubre con límites · Cubre · Cubre · Cubre con límites | **Cubre con límites** | Hasta el límite establecido en las Condiciones Particulares y/o Certificado de Seguro (cita 1, p. 16) |
| P02 | Cubre con límites | Cubre con límites · Cubre · Cubre · Cubre con límites | **Cubre con límites** | Hasta el límite establecido en las Condiciones Particulares y/o Certificado de Seguro, cifra que no aparece en los pasajes revisados. (cita 1, p. 16) |
| P03 | Cubre con límites | Cubre con límites · Cubre · Cubre · Cubre con límites | **Cubre con límites** | El pago tiene un tope igual al monto declarado en el informe de pérdida, y el monto exacto lo fijan las Condiciones Particulares y/o el Certificado de Seguro. (cita 2, p. 46) |
| P04 | Cubre con límites | Cubre con límites · Cubre · Cubre · Cubre con límites | **Cubre con límites** | Solo tratamientos de urgencia de cuadros agudos que impidan continuar el viaje, sin procedimientos de larga duración. (cita 1, p. 17) |
| P05 | Cubre con límites | Cubre con límites · No está en tu póliza · Cubre · Cubre con límites | **Cubre con límites** | Hasta el límite indicado en las Condiciones Particulares y/o Certificado de Seguro. (cita 1, p. 41) |
| P06 | Cubre con límites | Cubre con límites · Cubre · Cubre · Cubre con límites | **Cubre con límites** | Hasta el límite del beneficio total y por diente fijado en las Condiciones Particulares y/o Certificado de Seguro. (cita 2, p. 21) |
| P07 | No cubre | No cubre · No cubre · No cubre · No cubre | **No cubre** | — |
| P08 | No está en tu póliza | No está en tu póliza · No está en tu póliza · No está en tu póliza · No está en tu póliza | **No está en tu póliza** | — |
| P09 | Cubre con límites o No está en tu póliza | No está en tu póliza · No está en tu póliza · No está en tu póliza · No está en tu póliza | **No está en tu póliza** | — |
| P10 | Cubre con límites | Cubre con límites · Cubre · Cubre · Cubre con límites | **Cubre con límites** | La radiografía entra en el límite de gastos médicos u hospitalarios por accidente o enfermedad, cuyo monto no se indica en los pasajes. (cita 3, p. 6) |

## Controles: coberturas sin límite

Dos preguntas cuya cobertura no tiene monto, tope ni requisito que el caso pueda no cumplir (transmisión de
mensajes urgentes), para ver que «Cubre» no desapareció. Archivo: `pruebas/preguntas_control.json`.

| # | Pregunta | Esperado | Ajuste anterior, corrida 1 | Ajuste anterior, corrida 2 | Ahora, corrida 1 | Ahora, corrida 2 |
|---|---|---|---|---|---|---|
| C01 | Me internaron de emergencia durante el viaje y no puedo llamar a mi familia, ¿la asistencia les puede avisar? | Cubre | No está en tu póliza | No está en tu póliza | No está en tu póliza | No está en tu póliza |
| C02 | Tuve un accidente en el viaje y necesito que le avisen a mi esposa en Lima, ¿Rimac puede pasarle el mensaje? | Cubre | Cubre | Cubre | Cubre con límites | Cubre |

- «Cubre» en los controles, ahora: 1 de 4.
- «Con límites» que salió de la regla del código (el modelo no nombró el límite): C02 (salidas_control_1).
