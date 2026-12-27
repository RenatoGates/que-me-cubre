/// Textos fijos de la app. Regla de lenguaje: nunca nombres de modelos, proveedores ni APIs, y
/// nunca contadores ni palabras de consumo (saldo, créditos, tokens, consultas restantes, bolsa).
class Textos {
  static const nombre = '¿Qué Cubre?';

  /// Junto a cada respuesta, visible.
  static const descargoRespuesta =
      'Esto sale del documento que subiste. Revisa tú mismo la cláusula citada en tu póliza antes de decidir o '
      'reclamar: ese documento, no esta app, es el que vale ante tu aseguradora.';

  /// En la pantalla de inicio y en la ficha de Play.
  static const descargoInicio =
      '¿Qué Cubre? te muestra qué dice tu póliza y en qué cláusula lo dice, para que puedas leerlo y reclamar con ese '
      'texto en la mano. No es asesoría legal ni de seguros, puede equivocarse, y no reemplaza lo que diga tu aseguradora.';

  static const botonPremium = 'Desbloquear funciones premium';
  /// En la pantalla de subida: el condicionado general y las condiciones particulares o el
  /// certificado son dos documentos distintos, y los montos suelen estar en el segundo.
  static const dosDocumentos =
      'Elige juntos el condicionado general y tus condiciones particulares o certificado: cuentan como una sola póliza y con '
      'los dos te puedo decir los montos.';
  static const masDetalles = 'Mientras más detalles des, mejor te puedo responder.';
  static const ejemploPregunta = 'Escribe o dicta tu pregunta. Por ejemplo: me robaron las maletas en el aeropuerto, ¿me cubre?';
  static const funcionesPremium = [
    'Guarda varias pólizas, sin que se borren',
    'Compara tus pólizas: ¿pagas doble?',
    'La radiografía de cada póliza',
    'Más consultas para tus casos',
  ];
  static const emergencia = 'Emergencia';
  static const aQuienLlamar = '¿A quién llamas?';
  static const diDondeEstas = 'Es gratis. Di primero dónde estás.';
  static String equipoSinLlamadas(String numero) => 'Este equipo no hace llamadas. Marca $numero desde un teléfono.';
  static const sinConexion = 'No pude conectarme. Vuelve a intentar en un momento.';
  static const subidaLenta = 'Tu póliza está tardando demasiado en leerse. Si tiene muchas páginas, sube solo el '
      'condicionado y tus condiciones particulares, o vuelve a intentar en un minuto.';
  static const servidorReiniciando = 'El servicio se está reiniciando. Vuelve a intentar en un minuto.';
  static const consentimiento =
      'Acepto la política de privacidad y que se guarde el texto de mi póliza y mis consultas, que pueden incluir datos de salud.';
  static const privacidadCorta =
      'Tu PDF se procesa en memoria y no se guarda. Con cuenta, guardamos cifrados el texto de tu póliza y tus consultas, nunca '
      'el PDF; puedes borrarlos cuando quieras.';
}
