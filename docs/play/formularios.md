# Formularios de Play Console

Respuestas listas para copiar en Play Console → **Política de la app** (Contenido de la app).
La seguridad de los datos está en [`../datos_play.md`](../datos_play.md) y la ficha en
[`../ficha_play.md`](../ficha_play.md).

## Paquete y firma

- Paquete: `com.renatogates.quecubre`, versión `1.0.0` (código 1), apunta a la API 36.
- Paquete firmado: `movil/build/app/outputs/bundle/release/app-release.aab`, generado con
  `flutter build appbundle --release`.
- Llave de subida: fuera del repositorio. `movil/android/key.properties` dice dónde está, y git
  ignora los dos archivos. Play firma lo que se instala con su propia llave (Firma de apps de
  Google Play).
- Huella SHA-1 de la llave de subida:
  `97:1D:DB:E4:4C:F8:53:41:4D:1D:11:E2:06:63:82:95:67:AD:C5:39`
- Huella SHA-1 de la llave de Play: aparece en Play Console → Prueba y lanzamiento →
  Integridad de la app → Firma de apps, después de la primera subida.

Las dos huellas tienen que estar registradas en el proyecto de Firebase (Configuración del
proyecto → tu app de Android → Agregar huella digital) y en un cliente OAuth de Android cada una. No
hace falta bajar de nuevo `google-services.json`: la app recibe del servidor el cliente que usa para
entrar. Si no se registran, «Entrar con Google» falla en las copias instaladas
desde Play.

## Acceso a la app (instrucciones para la revisión)

- **¿Hay partes de la app con acceso restringido?** Sí.
- **Instrucciones:** Sin cuenta se puede subir el PDF de una póliza y preguntar. Guardar
  pólizas, el historial en la nube y «¿Pagas doble?» piden una cuenta gratis: en «Mi cuenta» se
  puede crear con correo y contraseña o entrar con Google. Como PDF de prueba sirve cualquier
  condicionado público de seguro de viaje, por ejemplo el de Rimac que está en
  https://github.com/RenatoGates/que-me-cubre/tree/main/data/polizas.
- **Texto en inglés para «Sign in details»** (412 caracteres; el nombre de la entrada es
  «Guest mode (no account needed)»):

  > No sign-in is needed for the main features. Open the app, tap "Subir el PDF de mi póliza" and pick a Spanish insurance policy PDF. Sample: https://github.com/RenatoGates/que-me-cubre/raw/main/data/polizas/mapfre_viajes.pdf . Then type a question, e.g. "Me enfermo durante el viaje, ¿me cubre?", and tap "Preguntar". The tabs "Historial" and "Cerca de ti" and the button "Emergencia" also work without an account.

- Play pide además declarar que los datos dan acceso a toda la app, también a lo que va con
  cuenta. Para eso hace falta una cuenta de prueba, con un correo tuyo de pruebas. Su contraseña
  se escribe solo en Play, nunca en el repositorio.

## Anuncios

- **¿La app contiene anuncios?** No.

## Clasificación del contenido (cuestionario IARC)

- **Categoría:** «All Other App Types» (no es un juego).
- Violencia, sexo, lenguaje soez, drogas, apuestas: **No** en todas.
- **¿Muestra contenido que no viene en la descarga inicial, como contenido generado por IA?** Sí
  (las respuestas); sin violencia, sexo, lenguaje ofensivo ni drogas.
- **¿Los usuarios pueden interactuar o intercambiar contenido entre sí?** No.
- **¿Comparte la ubicación del usuario con otros usuarios?** No.
- **¿Permite comprar productos digitales?** Sí (consultas adicionales, con Google Play Billing).
- **¿Las compras incluyen artículos al azar?** No.
- **¿Es un navegador web o un buscador?** No. **¿Es de noticias o educativa?** No.

## Público objetivo

- **Edades:** 18 años o más. Las pólizas de seguro las contrata un adulto, y la app pide aceptar
  los términos, que exigen mayoría de edad.
- **¿Puede atraer a niños sin querer?** No.

## Otras declaraciones

| Declaración | Respuesta |
|---|---|
| Botón de emergencia | Abre el teléfono (`tel:`) con el 116, el 106 o el 105; la llamada la hace la persona. Sin permiso `CALL_PHONE` y sin enviar datos. En «Apps de salud» se marca también «Emergencias y primeros auxilios» |
| App de noticias | No |
| App de gobierno | No |
| Apps de COVID-19 | No |
| Funciones financieras | La app no ofrece servicios financieros: no vende seguros, no presta y no maneja dinero. Lee un documento que sube el usuario. Marcar «Mi app no ofrece ninguna de estas funciones» |
| Apps de salud | Sí toca temas de salud: dice qué cubre una póliza de salud o de viaje y muestra clínicas y farmacias. No es un dispositivo médico, no diagnostica y no da tratamientos. Marcar la categoría que Play ofrezca para «información y referencia de salud» o «búsqueda de centros de salud» |
| Permisos de ubicación | Solo en primer plano (`ACCESS_COARSE_LOCATION` y `ACCESS_FINE_LOCATION`), para ordenar clínicas y farmacias por distancia en «Cerca de ti». La ubicación no sale del teléfono. Sin ubicación en segundo plano |
| Micrófono | `RECORD_AUDIO`, solo mientras el usuario dicta su pregunta con el reconocedor de voz de Android |
| Borrar la cuenta (URL web) | https://renatogates.github.io/que-me-cubre/privacidad/#como-borrar-tu-cuenta-y-todos-tus-datos |
| Política de privacidad | https://renatogates.github.io/que-me-cubre/privacidad/ |

## Producto integrado

- **Tipo:** producto integrado de consumo (no suscripción).
- **ID:** `consultas_200`. Tiene que ser exactamente este, porque `backend/pagos.py` lo verifica.
- **Nombre:** 200 consultas.
- **Descripción:** Suma 200 consultas a tu cuenta para preguntarle a tus pólizas.
- Precio: lo decides tú en Play Console.

Para que el servidor verifique y confirme las compras:

1. Google Cloud (el mismo proyecto de Firebase): activar **Google Play Android Developer API**
   y crear una **cuenta de servicio** con una llave JSON.
2. Play Console → Usuarios y permisos → Invitar usuario: el correo de la cuenta de servicio,
   con permiso para **ver datos financieros** y **administrar pedidos y suscripciones**, solo
   para esta app.
3. Render → que-me-cubre-api → Environment: crear `QMC_PLAY_CUENTA_SERVICIO` y pegar el
   contenido del JSON. No va al repositorio, no va al chat y no va en la línea de comandos.

## Gráficos de la ficha

| Archivo | Uso en Play | Tamaño |
|---|---|---|
| `icono_512.png` | Ícono de la app | 512 × 512, PNG con transparencia |
| `grafico_destacado.png` | Gráfico de funciones | 1024 × 500 |
| `telefono_*.png` | 5 capturas de teléfono | 1269 × 2256 (9:16) |
| `tableta_*.png` | 5 capturas de tablet de 7 y de 10 pulgadas (las mismas en las dos ranuras) | 2560 × 1440 (16:9) |

Las capturas usan solo un condicionado público (Mapfre de viajes). No hay capturas de
«Cerca de ti», porque mostrarían una ubicación.

## Prueba cerrada antes de producción

En una cuenta personal creada después del 13 de noviembre de 2023, Play pide una prueba cerrada
con al menos 12 testers inscritos sin interrupción durante 14 días antes de dejar pedir acceso a
producción.

1. Prueba y lanzamiento → Prueba cerrada → crear un canal y subir `app-release.aab`.
2. Testers: una lista de correos de Gmail (mejor 14 o 15 que 12, por si alguien se sale).
3. Cada tester abre el enlace de inscripción y luego instala desde Play.
4. A los 14 días: Panel → Solicitar acceso a producción.

## Estado en Play Console y Google Cloud (26 de diciembre de 2026)

Hecho:

- Ficha de Play (es-419): descripciones, ícono, gráfico de funciones, 5 capturas de teléfono y
  5 de tablet en las ranuras de 7 y de 10 pulgadas. Guardada como borrador.
- Contenido de la app: política de privacidad, anuncios (no), ID de publicidad (no; el APK no pide
  `AD_ID`), apps gubernamentales (no), funciones financieras (ninguna), apps de salud
  («Servicios y administración de atención médica» y «Emergencias y primeros auxilios»).
- Clasificación del contenido (IARC): para todas las edades en casi todos los países (PEGI 3,
  ESRB Everyone, 3+) y 14+ en Brasil. Se declaró que muestra contenido que no viene en la
  descarga (respuestas generadas por IA) y que vende productos digitales.
- Estado de comerciante de la app (el mismo de la cuenta) y enlace a los términos.
- Configuración de la ficha: categoría Productividad, correo y web de contacto.
- Seguridad de los datos: los 9 tipos de [`datos_play.md`](../datos_play.md) con sus usos, cifrado
  en tránsito, cuentas con usuario y contraseña y con OAuth, y las URL para borrar la cuenta y
  para borrar datos sueltos. Guardada como borrador: Play no deja enviarla hasta completar
  «Público objetivo».
- Firebase: la SHA-1 de la llave de subida agregada a la app de Android.
- Google Cloud: cliente OAuth Android `android-quecubre-subida` con la SHA-1 de subida, y la
  pantalla de consentimiento publicada («In production»), sin logo para no pedir verificación.

Falta (decisiones o datos de la cuenta):

- Datos de acceso: la app tiene partes con cuenta y compras, así que Play pide una cuenta de
  prueba para revisión. Hay que crearla y anotar el correo y la contraseña en Play.
- Público objetivo (18+), después de los datos de acceso.
- Perfil de pagos, el producto `consultas_200`, la cuenta de servicio y la prueba cerrada.
- Después de la primera subida: registrar la SHA-1 de la llave de firma de Play en Firebase y en
  otro cliente OAuth Android.
