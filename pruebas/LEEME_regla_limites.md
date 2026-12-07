# Experimento: la regla de límites del prompt (B07 y B24), no adoptado

Cambio en `ai/prompts.py`: un requisito es límite solo si el caso del usuario podría no cumplirlo;
si el caso ya lo cumple de forma evidente, no es límite.

Banco congelado, 3 corridas: 23, 23, 23 (promedio 23,0). Línea de base: 23, 25, 24 (promedio 24,0,
rango 23–25). B07 y B24 siguen en «con límites» en las 3 (el modelo marca «mensajes urgentes y
justificados» como límite) y B12 pasa a «sí» en las 3. No mejora; se revirtió.
