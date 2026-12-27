# Política de privacidad de ¿Qué Cubre?

Última actualización: 26/12/2026

> Sin cuenta, la app no guarda nada tuyo. Con cuenta, guarda el texto de tu póliza y tus
> últimas consultas, cifrados, y quien administra la app podría leerlos. Nunca se guarda el
> archivo PDF.

## 1. Quiénes somos y cómo contactarnos

¿Qué Cubre? es una app para entender tu póliza de seguro: preguntas en tus palabras y te
responde con la cláusula exacta de tu documento y su página. Funciona como app de Android y
como página web. La desarrolla y administra Renato Gates, que es el responsable de tus datos.

Para cualquier pregunta o solicitud sobre tus datos, escribe a
[renatogates2124@gmail.com](mailto:renatogates2124@gmail.com). También puedes abrir un tema en
el repositorio del proyecto: <https://github.com/RenatoGates/que-me-cubre/issues> (es público:
no escribas ahí datos personales).

Es una herramienta informativa. La decisión final sobre una cobertura la toma tu aseguradora.
Las condiciones de uso, incluido lo que la app no garantiza, están en los
[términos y condiciones](https://renatogates.github.io/que-me-cubre/terminos/).

## 2. Qué datos recogemos y cuáles no

### Si usas la app sin cuenta

- El PDF que subes se procesa en la memoria del servidor. No se escribe en disco ni en
  registros, y se borra de la memoria tras 60 minutos sin uso, cuando lo pides o cuando el
  servidor se reinicia.
- No se guarda tu pregunta ni la respuesta en el servidor. En la app de Android, tus últimas
  50 respuestas quedan en tu teléfono, en el almacenamiento privado de la app y sin copia de
  seguridad, para que puedas volver a leerlas en "Historial" y seguir la conversación aunque
  cierres la app. No salen del teléfono.
- Para contar cuántas consultas haces (3 al día y 10 al mes) se guarda un código derivado del
  identificador de tu dispositivo y otro de tu dirección IP, no los valores originales. El de
  la IP cambia cada día.

### Si creas una cuenta

Se guarda, hasta que lo borres:

- Tu correo.
- Si entras con correo y contraseña: tu contraseña, transformada (hash scrypt), que no se
  puede leer.
- Si entras con Google: el identificador de tu cuenta de Google. La app pide a Google solo tu
  correo, tu nombre y tu foto (alcances openid, email y profile); el nombre y la foto no se
  guardan.
- La fecha en que aceptaste esta política.
- Si ya usaste tu radiografía gratis, de qué póliza fue.
- Si compraste consultas: que la cuenta es de pago, cuántas consultas te quedan, de qué
  pólizas pediste la radiografía y, de cada compra, la fecha, cuántas consultas sumó y un
  código derivado de su comprobante. Google Play procesa el pago; la app no ve ni guarda tus
  datos de pago.
- De cada póliza que elijas guardar: su texto partido en fragmentos, los vectores que
  permiten buscar en ella y el texto de cada página. **No se guarda el archivo PDF.**
- Tus últimas 20 consultas por póliza guardada: la pregunta, la respuesta y sus citas.

En tu teléfono, no en el servidor: si en una póliza guardada tocas "Ver esta cláusula en tu
póliza", la app te pide elegir tu PDF una vez y guarda una copia en su almacenamiento privado,
para abrirlo en la página de cada cita. Comprueba que sea el mismo documento que guardaste. Esa
copia nunca se sube; se borra al borrar esa póliza, al salir de tu cuenta, al borrarla o al
desinstalar la app.

### Datos sensibles

El texto de una póliza puede traer tu nombre, tu documento de identidad y datos de tu salud,
y tus preguntas también pueden contarlos. Son datos sensibles según la Ley N.° 29733, Ley de
Protección de Datos Personales del Perú. Por eso el registro te pide aceptarlo de forma
expresa, con una casilla que no viene marcada.

### Lo que no recogemos

- La app no tiene publicidad ni mide cómo la usas: no registra pantallas, toques ni eventos.
  Lo único que se registra son los errores técnicos y las métricas del servicio descritos en la
  sección 4, sin contenido.
- Tu ubicación no pasa por el servidor de la app ni se guarda (ver OpenStreetMap en la
  sección 4).
- El botón "Emergencia" de la app de Android solo abre tu teléfono con el número puesto. No
  registra que lo tocaste, no sabe si llamaste y no envía tu ubicación a nadie.
- Tus datos de pago: los maneja Google Play.

## 3. Para qué los usamos

- **Responder tus preguntas:** buscar en tu póliza los fragmentos que tratan tu situación y
  redactar la respuesta con sus citas.
- **Guardar tus pólizas y tu historial**, si tienes cuenta, para que no tengas que subir el
  PDF cada vez y puedas volver a tus respuestas.
- **Contar cuántas consultas haces**, para aplicar los límites del plan gratuito y evitar
  abusos.
- **Procesar tus compras** y saber qué funciones tienes desbloqueadas.
- **Encontrar y corregir fallas** de la app, y medir cuánto tarda y cuánto cuesta cada
  respuesta.

No usamos tus datos para publicidad ni los vendemos.

## 4. Con quién los compartimos

Cada proveedor recibe solo lo necesario para su parte del servicio, con o sin cuenta.

- **Anthropic** (redacta las respuestas): recibe tu pregunta y los fragmentos de la póliza
  encontrados para redactar la respuesta. Si sigues una conversación, recibe también hasta 3
  preguntas anteriores de esa conversación con su veredicto y su explicación breve. Según su
  política, borra lo enviado por su API dentro de los 30 días.
- **Voyage AI** (búsqueda en tu póliza): al subir una póliza recibe su texto para calcular los
  vectores de búsqueda, y al preguntar recibe tu pregunta (y, si sigues una conversación, tus
  preguntas anteriores de esa conversación, para buscar en la póliza con todo lo que contaste).
- **Google:** si entras con Google, Google sabe que entraste a esta app. Si compras funciones
  premium, Google Play procesa el pago. Si en la app de Android preguntas hablando, el audio lo
  transcribe el reconocedor de voz de tu propio Android (normalmente el de Google), según la
  configuración de tu teléfono; la app recibe solo el texto, que ves y puedes corregir antes de
  enviarlo.
- **Firebase Crashlytics, de Google** (errores técnicos de la app de Android): si la app falla,
  recibe el tipo de error y en qué parte del código ocurrió, con datos del dispositivo (modelo,
  versión de Android, memoria libre), un identificador de instalación que genera Crashlytics y
  el inicio y fin de cada sesión de uso, para calcular cuántas sesiones terminan sin fallas.
  Nunca el texto de tu póliza, tus preguntas, las respuestas ni tu correo: la app no le envía
  registros, eventos ni datos propios. El proyecto de Firebase tiene Google Analytics
  activado, pero la app no incluye su componente, así que no le envía datos de uso. Si eso
  cambia, cambia este documento antes.
- **Neon** (base de datos): guarda los datos de las cuentas descritos en la sección 2, en una
  base Postgres. El contenido de tus pólizas y consultas llega ya cifrado.
- **Render** (servidor de la app): ejecuta el servidor por el que pasan tu PDF, tus preguntas y
  las respuestas. Los procesa en memoria; no los escribe en disco ni en sus registros.
- **Streamlit Community Cloud** (página web): si usas la versión web, ejecuta esa página, por
  la que pasan tu PDF, tus preguntas y las respuestas camino al servidor de la app.
- **Langfuse** (métricas del servicio): cuánto tarda y cuánto cuesta cada respuesta, qué
  función se usó y si hubo un error. Nunca el texto de tu póliza, tu pregunta ni la respuesta.
- **OpenStreetMap** (mapa): si usas el mapa, recibe los pedidos de las imágenes del mapa de la
  zona que miras. En la web, si concedes tu ubicación, recibe también las coordenadas de la
  consulta de centros cercanos. En la app de Android, tu ubicación se usa solo en el teléfono
  para ordenar por distancia los centros y las farmacias: la app baja del servidor la lista
  completa del país, sin enviar dónde estás.

## 5. Cuánto tiempo los guardamos

- Sin cuenta: el PDF, hasta 60 minutos sin uso en la memoria del servidor; el historial en tu
  teléfono, 30 días (o hasta que lo borres con "Borrar historial" o desinstales la app); los
  códigos para contar consultas, los del día hasta el día siguiente y los del mes hasta que
  empieza el mes siguiente.
- En el plan gratuito, la póliza guardada se borra sola a los 14 días de guardarla, con todas
  sus consultas. La app muestra la fecha junto a la póliza. Desde ese día tienes que volver a
  subir el PDF.
- En el plan de pago, las pólizas guardadas no se borran solas.
- Una cuenta en la que nadie entra durante 12 meses se borra entera.
- La base puede conservar copias de respaldo del proveedor por un tiempo limitado después de
  un borrado.

## 6. Cómo están protegidos y quién tiene la llave

- Viajan cifrados entre tu dispositivo, el servidor de la app y la base (TLS).
- El contenido de tus pólizas y de tus consultas se cifra con AES-256 antes de guardarse.
- Tu contraseña se guarda transformada (hash scrypt) y no se puede leer.

**La llave de ese cifrado está en el servidor de quien administra la app. Por lo tanto, quien
administra la app podría leer el contenido de tus pólizas y de tus consultas.** El cifrado
protege tus datos si alguien accede a la base sin la llave; no los protege de quien tiene la
llave. No lee ese contenido como parte del funcionamiento de la app, pero técnicamente puede.

## 7. Tus derechos

La Ley N.° 29733 te da derecho a:

- **Acceso:** saber qué datos tuyos se guardan. Los ves en "Mi cuenta", en "Tus pólizas
  guardadas" y en "Historial".
- **Rectificación:** corregir los que estén mal.
- **Cancelación:** pedir que se borren. Lo puedes hacer tú mismo (sección 8).
- **Oposición:** oponerte a que se usen para algo concreto.

Para ejercerlos, escribe a [renatogates2124@gmail.com](mailto:renatogates2124@gmail.com) desde
el correo de tu cuenta. Si no te responden como corresponde, puedes reclamar ante la Autoridad
Nacional de Protección de Datos Personales del Ministerio de Justicia y Derechos Humanos.

## 8. Cómo borrar tu cuenta y todos tus datos

En la app de Android:

- Tu historial en el teléfono: botón "Borrar historial", en "Historial".
- Una consulta de una póliza guardada: botón "Borrar esta consulta" junto a ella, en
  "Historial".
- Una póliza guardada, con todas sus consultas: "Borrar esta póliza", en el menú de la póliza
  dentro de "Tus pólizas guardadas", en "Tu póliza".
- Todo: "Borrar mi cuenta", en "Mi cuenta". Borra tu cuenta (tu correo y tu acceso), tus pólizas
  guardadas y todas sus consultas, tu plan premium y las consultas pagadas que te queden, tus
  sesiones, los registros de compra y los contadores; y en ese teléfono, tu historial y las
  copias de tus PDF. Es inmediato y no se puede deshacer. Los recibos de tus compras siguen en
  Google Play.

En la web, lo mismo está en "Mi cuenta".

Si ya no puedes entrar a tu cuenta, escribe al correo de la sección 1 y la borramos.

## 9. Menores de edad

¿Qué Cubre? no está pensada para menores de 18 años y no pide la edad. Si eres madre, padre o
tutor y sabes que un menor creó una cuenta, escribe al correo de la sección 1 y la borramos
con todos sus datos.

## 10. Cambios a esta política

Esta política describe lo que la app hace hoy. Si algo cambia, cambia este documento antes, y
la fecha de "Última actualización" lo indica. Cada versión anterior queda en el historial del
repositorio:
<https://github.com/RenatoGates/que-me-cubre/commits/main/docs/privacidad.md>.

---

**Responsable:** Renato Gates

**Contacto:** [renatogates2124@gmail.com](mailto:renatogates2124@gmail.com)
