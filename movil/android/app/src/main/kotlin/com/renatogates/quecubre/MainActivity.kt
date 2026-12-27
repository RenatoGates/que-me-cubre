package com.renatogates.quecubre

import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // El botón de emergencia: ¿este equipo tiene línea? Una tableta sin línea puede abrir tel:
        // con una app que no llega a emergencias (en Samsung, «Llamadas en otros dispositivos»).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "quecubre/telefono").setMethodCallHandler { llamada, respuesta ->
            if (llamada.method == "tieneLinea") {
                respuesta.success(packageManager.hasSystemFeature(PackageManager.FEATURE_TELEPHONY))
            } else {
                respuesta.notImplemented()
            }
        }
    }
}
