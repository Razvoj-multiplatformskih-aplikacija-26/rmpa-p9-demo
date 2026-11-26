package rs.raf.p08.power_state

import android.content.Context
import android.os.Looper
import android.os.PowerManager
import io.flutter.embedding.engine.plugins.FlutterPlugin

class PowerStatePlugin : FlutterPlugin, PowerApi {
    private lateinit var powerManager: PowerManager

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        powerManager = binding.applicationContext.getSystemService(Context.POWER_SERVICE) as PowerManager
        PowerApi.setUp(binding.binaryMessenger, this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        PowerApi.setUp(binding.binaryMessenger, null)
    }

    override fun isPowerSaveMode(): Boolean = powerManager.isPowerSaveMode

    override fun callingThread(): String {
        val main = Looper.myLooper() == Looper.getMainLooper()
        return "${Thread.currentThread().name}, main=$main"
    }
}
