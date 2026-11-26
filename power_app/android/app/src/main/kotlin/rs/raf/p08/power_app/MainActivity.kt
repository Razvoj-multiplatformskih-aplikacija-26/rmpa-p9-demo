package rs.raf.p08.power_app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "rezervacije")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "opis" -> {
                        val id: Int = call.argument<Int>("id")!!
                        result.success("Rezervacija #$id")
                    }
                    else -> result.notImplemented()
                }
            }
        ReservationApi.setUp(flutterEngine.dartExecutor.binaryMessenger, GeneratedReservations)
    }
}

object GeneratedReservations : ReservationApi {
    override fun describe(id: Long): String = "Rezervacija #$id"
}
